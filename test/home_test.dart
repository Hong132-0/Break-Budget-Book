import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:break_budget/models/conversion.dart';
import 'package:break_budget/models/expense.dart';
import 'package:break_budget/screens/home_screen.dart';
import 'package:break_budget/services/expense_service.dart';
import 'package:break_budget/services/settings_service.dart';
import 'package:break_budget/widgets/expense_tile.dart';

void main() {
  final today = DateUtils.dateOnly(DateTime.now());

  // 이번 달 지출 한 건 만들기 (n이 클수록 나중에 입력한 것)
  Expense make(String memo, int amount, ExpenseCategory category, int n) =>
      Expense(
        id: memo,
        amount: amount,
        category: category,
        date: today,
        memo: memo,
        createdAt: DateTime(2026).add(Duration(seconds: n)),
      );

  // 테스트마다 저장소·설정을 처음 상태로 되돌리고, 지출 2건을 넣어 둔다.
  setUp(() {
    for (final e in expenseService.expenses) {
      expenseService.remove(e.id);
    }
    settingsService.hourlyWage = defaultHourlyWage;
    settingsService.gameMonthlyLimit = null;
    expenseService.add(make('점심', 12000, ExpenseCategory.food, 1));
    expenseService.add(make('롤 스킨', 30000, ExpenseCategory.game, 2));
  });

  test('workTimeText는 금액을 알바 시간·분으로 바꾼다 (PRD 예시)', () {
    expect(workTimeText(50000, 10320), '4시간 51분');
    expect(workTimeText(10320, 10320), '1시간');
    expect(workTimeText(5000, 10320), '29분');
    expect(workTimeText(0, 10320), '0분');
  });

  testWidgets('이번 달 총액·알바 환산·최근 지출이 보인다', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));

    expect(find.text('42,000원'), findsOneWidget);
    expect(find.text('알바 약 4시간 4분'), findsOneWidget); // 42,000 ÷ 10,320
    expect(find.text('점심'), findsOneWidget);
    expect(find.text('롤 스킨'), findsOneWidget);
  });

  testWidgets('게임 과금 한도를 안 정했으면 안내 문구가 보인다', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));

    expect(find.text('이번 달 30,000원'), findsOneWidget);
    expect(find.text('한도를 아직 정하지 않았어요'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('한도를 정하면 막대와 남은 금액, 넘으면 넘은 금액이 보인다', (tester) async {
    settingsService.gameMonthlyLimit = 50000;
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));

    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.text('30,000원 / 50,000원'), findsOneWidget);
    expect(find.text('20,000원 남았어요'), findsOneWidget);

    settingsService.gameMonthlyLimit = 20000;
    await tester.pump();
    expect(find.text('10,000원 넘었어요'), findsOneWidget);
    // F9: 넘은 10,000원을 알바 시간으로 (10,000 ÷ 10,320 × 60 ≈ 58분)
    expect(find.text('넘은 돈이면'), findsOneWidget);
    expect(find.text('알바 약 58분'), findsOneWidget);
  });

  testWidgets('최근 지출은 최신 3건까지만 보인다', (tester) async {
    expenseService.add(make('버스', 1500, ExpenseCategory.transport, 3));
    expenseService.add(make('치킨', 20000, ExpenseCategory.delivery, 4));
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));

    expect(find.byType(ExpenseTile), findsNWidgets(3));
    expect(find.text('점심'), findsNothing); // 가장 먼저 입력한 것은 빠진다
  });
}
