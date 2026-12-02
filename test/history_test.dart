import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:break_budget/models/expense.dart';
import 'package:break_budget/screens/history_screen.dart';
import 'package:break_budget/services/expense_service.dart';

void main() {
  final today = DateUtils.dateOnly(DateTime.now());

  // 테스트마다 저장소를 비우고, 이번 달 지출 2건을 넣어 둔다.
  setUp(() {
    for (final e in expenseService.expenses) {
      expenseService.remove(e.id);
    }
    expenseService.add(
      Expense(
        id: 'lunch',
        amount: 12000,
        category: ExpenseCategory.food,
        date: today,
        memo: '점심',
        createdAt: DateTime.now(),
      ),
    );
    expenseService.add(
      Expense(
        id: 'skin',
        amount: 30000,
        category: ExpenseCategory.game,
        date: today,
        memo: '롤 스킨',
        createdAt: DateTime.now(),
      ),
    );
  });

  testWidgets('이번 달 지출과 합계가 보이고, 카테고리로 거를 수 있다', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HistoryScreen()));

    expect(find.text('점심'), findsOneWidget);
    expect(find.text('롤 스킨'), findsOneWidget);
    expect(find.text('합계 42,000원'), findsOneWidget);

    // "게임 과금" 칩을 누르면 게임 과금만 남는다.
    await tester.tap(find.text('게임 과금'));
    await tester.pump();
    expect(find.text('점심'), findsNothing);
    expect(find.text('롤 스킨'), findsOneWidget);
    expect(find.text('합계 30,000원'), findsOneWidget);
  });

  testWidgets('지출을 눌러 금액을 수정할 수 있다', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HistoryScreen()));

    await tester.tap(find.text('점심'));
    await tester.pumpAndSettle();
    expect(find.text('지출 수정'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, '15000');
    await tester.ensureVisible(find.text('수정 완료')); // 화면 아래에 있으면 스크롤해서 보이게
    await tester.tap(find.text('수정 완료'));
    await tester.pumpAndSettle();

    // 저장소 값이 바뀌고, 내역 화면으로 돌아와 새 금액이 보인다.
    final lunch = expenseService.expenses.firstWhere((e) => e.id == 'lunch');
    expect(lunch.amount, 15000);
    expect(find.text('15,000원'), findsOneWidget);
  });

  testWidgets('수정 화면에서 지출을 삭제할 수 있다', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HistoryScreen()));

    await tester.tap(find.text('점심'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('삭제'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('삭제')); // 확인 창의 "삭제" 버튼
    await tester.pumpAndSettle();

    expect(expenseService.expenses.length, 1);
    expect(find.text('점심'), findsNothing);
    expect(find.text('롤 스킨'), findsOneWidget);
  });

  // ---- 내역 달력 (PRD v0.12) ----
  // setUp에서 오늘 날짜로 점심(식비) 12,000원 + 롤 스킨(게임 과금) 30,000원 = 42,000원

  test('날짜별 합계: 같은 날은 더하고, 카테고리를 주면 그것만', () {
    expect(expenseService.dailyTotals(today), {today.day: 42000});
    expect(expenseService.dailyTotals(today, category: ExpenseCategory.game), {
      today.day: 30000,
    });
  });

  testWidgets('달력: 오늘 칸에 그날 합계(원 없이), 카테고리를 고르면 그것만', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HistoryScreen()));

    final todayCell = find.byKey(Key('day-${today.day}'));
    expect(
      find.descendant(of: todayCell, matching: find.text('42,000')),
      findsOneWidget,
    );

    await tester.tap(find.text('게임 과금'));
    await tester.pump();
    expect(
      find.descendant(of: todayCell, matching: find.text('30,000')),
      findsOneWidget,
    );
    expect(find.text('42,000'), findsNothing);
  });

  testWidgets('날짜를 누르면 그날 지출만, 다시 누르면 한 달 전체', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HistoryScreen()));
    final todayCell = find.byKey(Key('day-${today.day}'));
    expect(find.text('2건'), findsOneWidget);

    await tester.tap(todayCell);
    await tester.pump();
    expect(find.text('${today.month}월 ${today.day}일 · 2건'), findsOneWidget);
    expect(find.text('합계 42,000원'), findsOneWidget);

    await tester.tap(todayCell); // 같은 날짜 다시 → 전체
    await tester.pump();
    expect(find.text('2건'), findsOneWidget);
  });

  testWidgets('지출이 없는 날을 누르면 그날은 비어 있다고 나온다', (tester) async {
    // 오늘이 1일이면 2일, 아니면 1일 (둘 다 이번 달이고 지출이 없는 날)
    final otherDay = today.day == 1 ? 2 : 1;
    await tester.pumpWidget(const MaterialApp(home: HistoryScreen()));

    await tester.tap(find.byKey(Key('day-$otherDay')));
    await tester.pump();
    expect(find.text('${today.month}월 $otherDay일 · 0건'), findsOneWidget);
    expect(find.text('기록한 지출이 없어요'), findsOneWidget);
  });
}
