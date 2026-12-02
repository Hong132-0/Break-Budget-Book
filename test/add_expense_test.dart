import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:break_budget/models/expense.dart';
import 'package:break_budget/models/hobby.dart';
import 'package:break_budget/screens/add_expense_screen.dart';
import 'package:break_budget/services/expense_service.dart';
import 'package:break_budget/services/settings_service.dart';

void main() {
  // 테스트마다 설정(시급·단위)을 처음 상태로 되돌린다.
  setUp(() => settingsService.disconnect());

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

  testWidgets('금액을 치면 "이 돈이면…" 카드가 나오고, 비우면 사라진다 (F4)', (tester) async {
    settingsService.saveSurvey(
      hourlyWage: 10320,
      hobbies: {Hobby.delivery, Hobby.exercise},
      prices: {Hobby.exercise: 300000},
    );
    await tester.pumpWidget(const MaterialApp(home: AddExpenseScreen()));
    expect(find.text('이 돈이면…'), findsNothing); // 처음엔 금액이 비어서 숨김

    await tester.enterText(find.byType(TextFormField).first, '50000');
    await tester.pump();
    expect(find.text('이 돈이면…'), findsOneWidget);
    expect(find.text('알바 약 4시간 51분'), findsOneWidget);
    expect(find.text('· 헬스장 5일 치'), findsOneWidget);
    expect(find.text('· 배달 3.3번'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, '');
    await tester.pump();
    expect(find.text('이 돈이면…'), findsNothing);
  });

  testWidgets('수정 화면에서는 원래 금액으로 환산 카드가 바로 보인다', (tester) async {
    final old = Expense(
      id: 'old',
      amount: 10320,
      category: ExpenseCategory.food,
      date: DateTime(2026, 12, 2),
      createdAt: DateTime(2026, 12, 2),
    );
    await tester.pumpWidget(MaterialApp(home: AddExpenseScreen(expense: old)));

    expect(find.text('알바 약 1시간'), findsOneWidget); // 10,320원 = 시급 1시간
  });
}
