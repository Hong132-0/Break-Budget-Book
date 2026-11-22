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
    // 이 목록을 보고 있는 화면(나중에 홈·내역)에 "목록이 바뀌었어"라고 알린다.
    notifyListeners();
  }
}

/// 앱 전체가 같이 쓰는 지출 저장소 하나
final expenseService = ExpenseService();
