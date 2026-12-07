import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:break_budget/models/expense.dart';
import 'package:break_budget/screens/report_screen.dart';
import 'package:break_budget/services/expense_service.dart';
import 'package:break_budget/services/settings_service.dart';

/// 리포트 탭(F10): 카테고리별 합계·비율·알바 시간, 원그래프, 월간 환산, 빈 달
void main() {
  final today = DateUtils.dateOnly(DateTime.now());
  final thisMonth = today.month;

  Expense make(String id, int amount, ExpenseCategory category) => Expense(
    id: id,
    amount: amount,
    category: category,
    date: today,
    createdAt: DateTime.now(),
  );

  // 테스트마다: 지출을 비우고, 이번 달에 식비 12만·게임 과금 9만(4만+5만)·배달 6만·교통 3만 = 30만원
  setUp(() {
    for (final e in expenseService.expenses) {
      expenseService.remove(e.id);
    }
    settingsService.disconnect(); // 시급 10,320원, 단위 없음
    expenseService.add(make('food', 120000, ExpenseCategory.food));
    expenseService.add(make('game1', 40000, ExpenseCategory.game));
    expenseService.add(make('game2', 50000, ExpenseCategory.game));
    expenseService.add(make('delivery', 60000, ExpenseCategory.delivery));
    expenseService.add(make('bus', 30000, ExpenseCategory.transport));
  });

  test('카테고리별 합계: 같은 카테고리는 더하고, 안 쓴 카테고리는 빠진다', () {
    final totals = expenseService.categoryTotals(today);
    expect(totals, {
      ExpenseCategory.food: 120000,
      ExpenseCategory.game: 90000,
      ExpenseCategory.delivery: 60000,
      ExpenseCategory.transport: 30000,
    });
    expect(totals.containsKey(ExpenseCategory.clothes), isFalse);
  });

  testWidgets('원그래프, 가운데 총액, 많이 쓴 순 목록(금액·비율·알바 시간), 월간 환산이 보인다', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ReportScreen()));

    expect(find.byType(PieChart), findsOneWidget);
    expect(find.text('$thisMonth월에 쓴 돈'), findsOneWidget);
    expect(find.text('300,000원'), findsOneWidget); // 가운데 총액

    // 목록: 금액·비율·알바 시간 (120,000 ÷ 10,320 × 60 ≈ 698분 = 11시간 38분)
    expect(find.text('120,000원'), findsOneWidget);
    expect(find.text('40%'), findsOneWidget);
    expect(find.text('알바 약 11시간 38분'), findsOneWidget);
    expect(find.text('90,000원'), findsOneWidget); // 게임 과금 4만 + 5만
    expect(find.text('30%'), findsOneWidget);
    expect(find.text('옷'), findsNothing); // 0원인 카테고리는 안 나온다

    // 많이 쓴 순서: 식비 → 게임 과금 → 배달 → 교통 (위에서 아래로)
    double top(String label) => tester.getTopLeft(find.text(label)).dy;
    expect(top('식비'), lessThan(top('게임 과금')));
    expect(top('게임 과금'), lessThan(top('배달')));
    expect(top('배달'), lessThan(top('교통')));

    // 월간 환산 (300,000 ÷ 10,320 × 60 ≈ 1,744분 = 29시간 4분)
    expect(find.text('$thisMonth월에 쓴 돈이면…'), findsOneWidget);
    expect(find.text('약 29시간 4분'), findsOneWidget); // 영수증 카드의 알바 줄 값
  });

  testWidgets('지출이 없는 달로 가면 안내가 나오고, 다시 이번 달로 오면 리포트', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ReportScreen()));

    await tester.tap(find.byTooltip('이전 달'));
    await tester.pump();
    expect(find.text('이 달에 기록한 지출이 없어요'), findsOneWidget);
    expect(find.byType(PieChart), findsNothing);

    await tester.tap(find.byTooltip('다음 달'));
    await tester.pump();
    expect(find.byType(PieChart), findsOneWidget);
  });

  testWidgets('지출을 추가하면 리포트에 바로 반영된다', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ReportScreen()));

    expenseService.add(make('clothes', 100000, ExpenseCategory.clothes));
    await tester.pump();
    expect(find.text('400,000원'), findsOneWidget); // 총액 30만 → 40만
    expect(find.text('옷'), findsOneWidget);
    expect(find.text('25%'), findsOneWidget); // 10만 ÷ 40만
  });
}
