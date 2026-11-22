import 'package:flutter/foundation.dart';

import 'package:break_budget/models/expense.dart';

/// 지출 목록을 보관하는 저장소.
/// 지금은 메모리에만 저장한다(앱을 끄면 사라짐). 11주차에 이 파일 안만 Firestore로 바꾼다.
class ExpenseService extends ChangeNotifier {
  final List<Expense> _expenses = [];

  /// 저장된 지출 목록. 밖에서 함부로 바꾸지 못하게 읽기 전용으로 준다.
  List<Expense> get expenses => List.unmodifiable(_expenses);

  /// 지출 한 건 추가
  void add(Expense expense) {
    _expenses.add(expense);
    // 이 목록을 보고 있는 화면(내역, 나중에 홈)에 "목록이 바뀌었어"라고 알린다.
    notifyListeners();
  }

  /// 같은 id를 가진 지출을 새 내용으로 바꾼다.
  void update(Expense expense) {
    final index = _expenses.indexWhere((e) => e.id == expense.id);
    if (index == -1) return; // 못 찾으면 아무것도 안 함
    _expenses[index] = expense;
    notifyListeners();
  }

  /// id로 지출 한 건 삭제
  void remove(String id) {
    _expenses.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  /// [month]가 속한 달의 지출만 골라서 최근 날짜 순으로 준다.
  /// [category]를 주면 그 카테고리만, 안 주면(null) 전체.
  List<Expense> monthly(DateTime month, {ExpenseCategory? category}) {
    final result = _expenses
        .where((e) =>
            e.date.year == month.year &&
            e.date.month == month.month &&
            (category == null || e.category == category))
        .toList();
    result.sort(_newestFirst);
    return result;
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
