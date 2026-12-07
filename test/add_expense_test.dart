import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:break_budget/models/expense.dart';
import 'package:break_budget/models/hobby.dart';
import 'package:break_budget/screens/add_expense_screen.dart';
import 'package:break_budget/services/expense_service.dart';
import 'package:break_budget/services/settings_service.dart';
import 'package:break_budget/widgets/receipt_card.dart';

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

  // 영수증 모양 환산 카드(ReceiptCard) 안에 [text]가 있는지 찾는다.
  // 카테고리 칩에도 "배달"이 있어서, 카드 안으로 범위를 좁힌다.
  Finder inReceipt(String text) =>
      find.descendant(of: find.byType(ReceiptCard), matching: find.text(text));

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
    // 영수증 줄: 이름은 왼쪽, 값은 오른쪽
    expect(inReceipt('알바'), findsOneWidget);
    expect(inReceipt('약 4시간 51분'), findsOneWidget);
    expect(inReceipt('헬스장'), findsOneWidget);
    expect(inReceipt('5일 치'), findsOneWidget);
    expect(inReceipt('배달'), findsOneWidget);
    expect(inReceipt('3.3번'), findsOneWidget);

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
    expect(inReceipt('약 4시간 51분'), findsOneWidget); // 환산 카드도 50,000원 기준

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
    expect(inReceipt('배달'), findsOneWidget); // 생활 단위는 메인 줄
    expect(inReceipt('3.3번'), findsOneWidget);
    // 게임 재화는 점선 아래 보조 줄: 이름 앞에 "게임 재화 ·"가 붙는다
    expect(inReceipt('게임 재화 · 롤 RP'), findsOneWidget);
    expect(inReceipt('6,900개'), findsOneWidget);
    // 보조 줄은 생활 단위 줄보다 아래에 있다
    expect(
      tester.getTopLeft(inReceipt('게임 재화 · 롤 RP')).dy,
      greaterThan(tester.getTopLeft(inReceipt('배달')).dy),
    );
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

    expect(inReceipt('약 1시간'), findsOneWidget); // 10,320원 = 시급 1시간
  });

  group('게임 과금 한도 경고 (F9)', () {
    // 이번 달에 이미 게임 과금 45,000원을 쓴 상태, 한도는 50,000원
    final alreadySpent = Expense(
      id: 'game-45000',
      amount: 45000,
      category: ExpenseCategory.game,
      date: DateUtils.dateOnly(DateTime.now()),
      createdAt: DateTime.now(),
    );

    setUp(() {
      settingsService.gameMonthlyLimit = 50000;
      expenseService.add(alreadySpent);
    });
    tearDown(() => expenseService.remove(alreadySpent.id));

    testWidgets('게임 과금으로 한도를 넘으면 빨간 경고, 다른 카테고리면 사라진다', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AddExpenseScreen()));

      await tester.enterText(find.byType(TextFormField).first, '10000');
      await tester.tap(find.text('게임 과금'));
      await tester.pump();
      // 45,000 + 10,000 - 50,000 = 5,000원 넘음 (5,000 ÷ 10,320 × 60 ≈ 29분)
      expect(find.text('이번 달 게임 과금 한도를 5,000원 넘어요'), findsOneWidget);
      // 환산 줄은 항목마다 따로 그린다 (단어 중간에서 줄이 바뀌지 않게)
      expect(find.text('넘는 5,000원이면'), findsOneWidget);
      expect(find.text('알바 약 29분'), findsOneWidget);

      await tester.tap(find.text('식비'));
      await tester.pump();
      expect(find.textContaining('한도를'), findsNothing);
    });

    testWidgets('한도 안이면 경고가 없고, 저장은 막지 않는다', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AddExpenseScreen()));

      await tester.enterText(find.byType(TextFormField).first, '5000');
      await tester.tap(find.text('게임 과금'));
      await tester.pump();
      expect(find.textContaining('한도를'), findsNothing); // 45,000 + 5,000 = 딱 한도

      // 넘어도 저장은 된다 (참으라고 하지 않는다)
      await tester.enterText(find.byType(TextFormField).first, '9000');
      await tester.pump();
      expect(find.text('이번 달 게임 과금 한도를 4,000원 넘어요'), findsOneWidget);
      final before = expenseService.expenses.length;
      await tapSave(tester);
      expect(expenseService.expenses.length, before + 1);
      expenseService.remove(expenseService.expenses.last.id); // 다음 테스트를 위해 정리
    });

    testWidgets('수정할 때는 원래 금액을 빼고 계산한다', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: AddExpenseScreen(expense: alreadySpent)),
      );
      // 원래 45,000원 그대로면 한도 안 (자기 자신을 두 번 더하지 않음)
      expect(find.textContaining('한도를'), findsNothing);

      await tester.enterText(find.byType(TextFormField).first, '60000');
      await tester.pump();
      expect(find.text('이번 달 게임 과금 한도를 10,000원 넘어요'), findsOneWidget);
    });
  });
}
