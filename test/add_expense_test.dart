import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:break_budget/models/expense.dart';
import 'package:break_budget/screens/add_expense_screen.dart';
import 'package:break_budget/services/expense_service.dart';

void main() {
  test('amountText는 세 자리마다 쉼표를 찍는다', () {
    Expense make(int amount) => Expense(
          id: 'test',
          amount: amount,
          category: ExpenseCategory.food,
          date: DateTime(2026, 11, 23),
          createdAt: DateTime(2026, 11, 23),
        );

    expect(make(500).amountText, '500원');
    expect(make(12000).amountText, '12,000원');
    expect(make(1234567).amountText, '1,234,567원');
  });

  testWidgets('금액·카테고리 없이 저장하면 안내 문구가 나온다', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AddExpenseScreen()));

    await tester.tap(find.text('저장'));
    await tester.pump();

    expect(find.text('금액을 입력해 주세요'), findsOneWidget);
    expect(find.text('카테고리를 골라 주세요'), findsOneWidget);
  });

  testWidgets('금액과 카테고리를 넣고 저장하면 메모리에 저장되고 칸이 비워진다', (tester) async {
    final before = expenseService.expenses.length;
    await tester.pumpWidget(const MaterialApp(home: AddExpenseScreen()));

    await tester.enterText(find.byType(TextFormField).first, '12000');
    await tester.tap(find.text('식비'));
    await tester.pump();
    await tester.tap(find.text('저장'));
    await tester.pump();

    // 저장소에 1건이 늘었는지
    expect(expenseService.expenses.length, before + 1);
    expect(expenseService.expenses.last.amount, 12000);
    expect(expenseService.expenses.last.category, ExpenseCategory.food);

    // 안내 문구가 뜨고, 금액 칸이 비워졌는지
    expect(find.text('식비 12,000원 저장했어요'), findsOneWidget);
    expect(find.text('12000'), findsNothing);
  });
}
