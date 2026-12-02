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

  // 금액 단위 버튼([백만]~[원]) 중 [label]을 누른다
  Future<void> tapUnit(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(
        of: find.byWidgetPredicate((w) => w is SegmentedButton),
        matching: find.text(label),
      ),
    );
    await tester.pump();
  }

  // [저장] 버튼을 누른다 (화면 아래에 있으면 먼저 스크롤해서 보이게)
  Future<void> tapSave(WidgetTester tester) async {
    await tester.ensureVisible(find.text('저장'));
    await tester.tap(find.text('저장'));
    await tester.pump();
  }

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

    await tapSave(tester);

    expect(find.text('금액을 입력해 주세요'), findsOneWidget);
    expect(find.text('카테고리를 골라 주세요'), findsOneWidget);
  });

  testWidgets('금액과 카테고리를 넣고 저장하면 메모리에 저장되고 칸이 비워진다', (tester) async {
    final before = expenseService.expenses.length;
    await tester.pumpWidget(const MaterialApp(home: AddExpenseScreen()));

    await tester.enterText(find.byType(TextFormField).first, '12000');
    await tester.tap(find.text('식비'));
    await tester.pump();
    await tapSave(tester);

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

  testWidgets('단위 버튼: 5 + [만] = 50,000원, 단위를 바꾸면 금액도 바뀐다', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AddExpenseScreen()));
    expect(find.text('원'), findsNWidgets(2)); // 칸 오른쪽 "원" + [원] 버튼 → 처음엔 [원]

    await tester.enterText(find.byType(TextFormField).first, '5');
    await tapUnit(tester, '만');
    expect(find.text('만원'), findsOneWidget); // 칸 오른쪽이 "만원"으로
    expect(find.text('= 50,000원'), findsOneWidget);
    expect(find.text('알바 약 4시간 51분'), findsOneWidget); // 환산 카드도 50,000원 기준

    await tapUnit(tester, '천');
    expect(find.text('= 5,000원'), findsOneWidget);

    // [만]으로 바꿔서 저장하면 50,000원으로 저장되고, 단위는 다시 [원]
    await tapUnit(tester, '만');
    await tester.tap(find.text('식비'));
    await tapSave(tester);
    expect(expenseService.expenses.last.amount, 50000);
    expect(find.text('식비 50,000원 저장했어요'), findsOneWidget);
    expect(find.text('만원'), findsNothing);
  });

  testWidgets('소수점: 5.5 + [만] = 55,000원, 점은 한 번만, 1원 아래로 떨어지면 안내', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AddExpenseScreen()));
    final amountField = find.byType(TextFormField).first;

    await tester.enterText(amountField, '5.5.5'); // 두 번째 점부터는 무시된다
    await tester.pump();
    expect(find.text('5.5'), findsOneWidget);

    await tapUnit(tester, '만');
    expect(find.text('= 55,000원'), findsOneWidget);
    await tester.tap(find.text('식비'));
    await tapSave(tester);
    expect(expenseService.expenses.last.amount, 55000);

    // 12.5 + [원] = 12.5원 → 1원 단위가 아니라서 저장하지 않는다
    final before = expenseService.expenses.length;
    await tester.enterText(amountField, '12.5');
    await tester.tap(find.text('식비'));
    await tapSave(tester);
    expect(find.text('1원 단위까지만 입력할 수 있어요'), findsOneWidget);
    expect(expenseService.expenses.length, before);
  });

  testWidgets('실제 금액이 10억 원 이상이면 안내가 나오고 저장되지 않는다', (tester) async {
    final before = expenseService.expenses.length;
    await tester.pumpWidget(const MaterialApp(home: AddExpenseScreen()));

    await tester.enterText(find.byType(TextFormField).first, '1000');
    await tapUnit(tester, '백만'); // 1,000 × 백만 = 10억
    await tester.tap(find.text('식비'));
    await tapSave(tester);

    expect(find.text('금액이 너무 커요'), findsOneWidget);
    expect(expenseService.expenses.length, before);
  });

  testWidgets('게임 재화가 있으면 환산 카드 맨 아래에 보조 줄로 나온다 (F8)', (tester) async {
    settingsService.saveSurvey(hourlyWage: 10320, hobbies: {Hobby.delivery});
    settingsService.addUnit(
      name: '롤 RP',
      counter: '개',
      price: 10000,
      quantity: 1380,
      isGameCurrency: true,
    );
    await tester.pumpWidget(const MaterialApp(home: AddExpenseScreen()));

    await tester.enterText(find.byType(TextFormField).first, '50000');
    await tester.pump();
    expect(find.text('· 배달 3.3번'), findsOneWidget); // 생활 단위는 메인 줄
    expect(find.text('게임 재화로는 롤 RP 6,900개'), findsOneWidget); // 게임 재화는 보조 줄
    expect(find.text('· 롤 RP 6,900개'), findsNothing); // 메인 줄에는 안 나온다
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
