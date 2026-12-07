import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'package:break_budget/models/expense.dart';

/// 지출 목록을 보관하는 저장소.
/// 로그인하면 Firestore의 users/{uid}/expenses와 연결돼서, 저장한 지출이 앱을 꺼도 남는다.
/// 연결 전(로그아웃 상태, 테스트)에는 메모리에만 저장한다.
class ExpenseService extends ChangeNotifier {
  final List<Expense> _expenses = [];

  // Firestore의 지출 목록 위치. null이면 연결 안 됨 → 메모리에만 저장.
  CollectionReference<Map<String, dynamic>>? _collection;
  // Firestore 구독(바뀔 때마다 알려 달라는 신청). 끊을 때 쓴다.
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;

  // 연결한 뒤 Firestore에서 첫 목록이 도착하기 전이면 true.
  bool _loading = false;

  /// 불러오는 중인지. true인 동안 화면은 "0원" 대신 로딩 표시를 보여준다 (main_screen.dart).
  bool get isLoading => _loading;

  /// 테스트에서 "불러오는 중" 상태를 흉내 낼 때만 쓴다.
  @visibleForTesting
  set loadingForTest(bool value) {
    _loading = value;
    notifyListeners();
  }

  /// 저장된 지출 목록. 밖에서 함부로 바꾸지 못하게 읽기 전용으로 준다.
  List<Expense> get expenses => List.unmodifiable(_expenses);

  /// 로그인한 사람의 문서 [userDoc] 아래 expenses와 연결한다.
  /// Firestore 목록이 바뀔 때마다(내가 저장했을 때 포함) 메모리 목록을 통째로 새로 채운다.
  void connect(DocumentReference<Map<String, dynamic>> userDoc) {
    disconnect(); // 혹시 이전 연결이 남아 있으면 먼저 끊기
    final collection = userDoc.collection('expenses');
    _collection = collection;
    _loading = true; // 첫 목록이 도착할 때까지 "불러오는 중"
    notifyListeners();
    _subscription = collection.snapshots().listen(
      (snapshot) {
        _expenses
          ..clear()
          ..addAll(
            snapshot.docs.map((doc) => Expense.fromMap(doc.id, doc.data())),
          );
        _loading = false; // 도착했으니 로딩 끝
        notifyListeners();
      },
      onError: (Object e) {
        debugPrint('지출 불러오기 실패: $e');
        _loading = false; // 실패해도 로딩 표시가 계속 돌지는 않게
        notifyListeners();
      },
    );
  }

  /// 연결을 끊고 메모리 목록을 비운다 (로그아웃할 때).
  void disconnect() {
    _subscription?.cancel();
    _subscription = null;
    _collection = null;
    _loading = false;
    _expenses.clear();
    notifyListeners();
  }

  /// 지출 한 건 추가
  void add(Expense expense) {
    _expenses.add(expense);
    // 이 목록을 보고 있는 화면(내역, 홈)에 "목록이 바뀌었어"라고 알린다.
    notifyListeners();
    // ?. : 연결돼 있을 때만 Firestore에도 저장한다 (id를 문서 이름으로 씀)
    _collection?.doc(expense.id).set(expense.toMap()).catchError(_logError);
  }

  /// 같은 id를 가진 지출을 새 내용으로 바꾼다.
  void update(Expense expense) {
    final index = _expenses.indexWhere((e) => e.id == expense.id);
    if (index == -1) return; // 못 찾으면 아무것도 안 함
    _expenses[index] = expense;
    notifyListeners();
    _collection?.doc(expense.id).set(expense.toMap()).catchError(_logError);
  }

  /// id로 지출 한 건 삭제
  void remove(String id) {
    _expenses.removeWhere((e) => e.id == id);
    notifyListeners();
    _collection?.doc(id).delete().catchError(_logError);
  }

  /// Firestore 저장이 실패하면(예: 보안 규칙에 막힘) 디버그 창에 이유를 적는다.
  void _logError(Object e) => debugPrint('지출 저장 실패: $e');

  /// [month]가 속한 달의 지출만 골라서 최근 날짜 순으로 준다.
  /// [category]를 주면 그 카테고리만, 안 주면(null) 전체.
  List<Expense> monthly(DateTime month, {ExpenseCategory? category}) {
    final result = _expenses
        .where(
          (e) =>
              e.date.year == month.year &&
              e.date.month == month.month &&
              (category == null || e.category == category),
        )
        .toList();
    result.sort(_newestFirst);
    return result;
  }

  /// [month]가 속한 달의 날짜별 합계 (F5 내역 달력). {날짜(일): 합계}, 쓴 돈이 없는 날은 빠진다.
  /// [category]를 주면 그 카테고리만 더한다. 예: {2: 42000, 15: 8500}
  Map<int, int> dailyTotals(DateTime month, {ExpenseCategory? category}) {
    final totals = <int, int>{};
    for (final e in monthly(month, category: category)) {
      totals[e.date.day] = (totals[e.date.day] ?? 0) + e.amount;
    }
    return totals;
  }

  /// [month]가 속한 달의 카테고리별 합계 (F10 리포트). 쓴 돈이 없는 카테고리는 빠진다.
  /// 예: {식비: 120000, 게임 과금: 90000}
  Map<ExpenseCategory, int> categoryTotals(DateTime month) {
    final totals = <ExpenseCategory, int>{};
    for (final e in monthly(month)) {
      totals[e.category] = (totals[e.category] ?? 0) + e.amount;
    }
    return totals;
  }

  /// 달에 상관없이 가장 최근 지출 [count]건 (홈 "최근 지출"용)
  List<Expense> recent(int count) {
    final result = [..._expenses]..sort(_newestFirst);
    return result.take(count).toList();
  }

  /// 정렬 규칙: 날짜가 최근인 것이 위로. 날짜가 같으면 나중에 입력한 것이 위로.
  static int _newestFirst(Expense a, Expense b) {
    final byDate = b.date.compareTo(a.date);
    return byDate != 0 ? byDate : b.createdAt.compareTo(a.createdAt);
  }
}

/// 앱 전체가 같이 쓰는 지출 저장소 하나
final expenseService = ExpenseService();
