import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:break_budget/models/hobby.dart';
import 'package:break_budget/screens/settings_screen.dart';
import 'package:break_budget/services/auth_service.dart';
import 'package:break_budget/services/settings_service.dart';

import 'fake_auth_service.dart';

/// 설정 탭(F7): 시급 수정, 단위 추가·가격 수정·삭제
void main() {
  // 테스트마다: 가짜 로그인 + 설문에서 운동(헬스장 300,000원)·배달을 고른 상태로 시작
  setUp(() {
    authService = FakeAuthService(email: 'me@test.com');
    settingsService.disconnect();
    settingsService.saveSurvey(
      hourlyWage: 10320,
      hobbies: {Hobby.exercise, Hobby.delivery},
      prices: {Hobby.exercise: 300000},
    );
  });

  Future<void> openSettings(WidgetTester tester) =>
      tester.pumpWidget(const MaterialApp(home: SettingsScreen()));

  // 화면 아래에 있으면 스크롤해서 보이게 한 다음 누른다
  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  // 떠 있는 창(AlertDialog) 안의 [label] 칸에 글자를 넣는다
  Future<void> fillDialog(WidgetTester tester, String label, String text) =>
      tester.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(TextFormField, label),
        ),
        text,
      );

  testWidgets('시급을 누르면 수정 창이 뜨고, 저장하면 바뀐다', (tester) async {
    await openSettings(tester);
    expect(find.text('10,320원'), findsOneWidget);

    await tapText(tester, '시급');
    await fillDialog(tester, '알바 시급', '12000');
    await tapText(tester, '저장');

    expect(settingsService.hourlyWage, 12000);
    expect(find.text('12,000원'), findsOneWidget);
  });

  testWidgets('단위 추가: 빈칸이면 안내, 다 넣으면 맨 뒤에 추가된다', (tester) async {
    await openSettings(tester);

    await tapText(tester, '단위 추가');
    await tapText(tester, '저장');
    expect(find.text('이름을 입력해 주세요'), findsOneWidget);
    expect(find.text('세는 말을 입력해 주세요'), findsOneWidget);
    expect(find.text('가격을 입력해 주세요'), findsOneWidget);

    await fillDialog(tester, '이름', '커피');
    await fillDialog(tester, '세는 말', '잔');
    await fillDialog(tester, '가격 (1개당)', '4500');
    await tapText(tester, '저장');

    expect(find.text('커피 1잔 4,500원'), findsOneWidget);
    expect(find.text('직접 추가'), findsOneWidget);
    final added = settingsService.units.last;
    expect(added.name, '커피');
    expect(added.hobby, isNull); // 직접 추가한 단위는 취미와 연결 안 됨 → 개수로 보여줌
  });

  testWidgets('단위를 누르면 가격만 수정되고, 보여주는 방식(일)은 그대로', (tester) async {
    await openSettings(tester);

    await tapText(tester, '헬스장 1달 300,000원');
    await fillDialog(tester, '헬스장 1달 가격', '200000');
    await tapText(tester, '저장');

    expect(find.text('헬스장 1달 200,000원'), findsOneWidget);
    final gym = settingsService.units.firstWhere((u) => u.id == 'exercise');
    expect(gym.price, 200000);
    expect(gym.hobby, Hobby.exercise); // 취미 연결이 남아 있어서 계속 "N일 치"로 보인다
  });

  testWidgets('휴지통을 누르면 한 번 더 묻고, 삭제를 누르면 지워진다', (tester) async {
    await openSettings(tester);

    // "배달 1번 15,000원" 줄의 휴지통
    final deliveryTrash = find.descendant(
      of: find.widgetWithText(ListTile, '배달 1번 15,000원'),
      matching: find.byIcon(Icons.delete_outline),
    );
    await tester.ensureVisible(deliveryTrash);
    await tester.tap(deliveryTrash);
    await tester.pumpAndSettle();
    expect(find.text('이 단위를 삭제할까요?'), findsOneWidget);

    // 취소하면 그대로
    await tapText(tester, '취소');
    expect(settingsService.units.length, 2);

    // 다시 눌러서 삭제
    await tester.tap(deliveryTrash);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, '삭제'));
    await tester.pumpAndSettle();

    expect(find.text('배달 1번 15,000원'), findsNothing);
    expect(settingsService.units.map((u) => u.name), ['헬스장']);
  });

  testWidgets('게임 재화: 추가하면 게임 구역에만 나오고, 누르면 환율 수정, 휴지통으로 삭제 (F8)', (
    tester,
  ) async {
    await openSettings(tester);

    // 추가: 빈칸이면 안내
    await tapText(tester, '게임 재화 추가');
    await tapText(tester, '저장');
    expect(find.text('이름을 입력해 주세요'), findsOneWidget);
    expect(find.text('금액을 입력해 주세요'), findsOneWidget);
    expect(find.text('개수를 입력해 주세요'), findsOneWidget);

    await fillDialog(tester, '이름', '롤 RP');
    await fillDialog(tester, '금액', '10000');
    await fillDialog(tester, '받는 개수', '1380');
    await tapText(tester, '저장');

    expect(find.text('롤 RP 1,380개 10,000원'), findsOneWidget);
    expect(settingsService.gameCurrencies.single.quantity, 1380);
    // 생활 단위(환산 단위 구역)는 그대로 2개
    expect(settingsService.lifeUnits.map((u) => u.name), ['헬스장', '배달']);

    // 누르면 환율 수정 (이름 칸은 없음)
    await tapText(tester, '롤 RP 1,380개 10,000원');
    expect(find.text('롤 RP 환율 수정'), findsOneWidget);
    await fillDialog(tester, '금액', '33000');
    await fillDialog(tester, '받는 개수', '4600');
    await tapText(tester, '저장');
    expect(find.text('롤 RP 4,600개 33,000원'), findsOneWidget);

    // 휴지통 → "이 게임 재화를 삭제할까요?" → 삭제
    final trash = find.descendant(
      of: find.widgetWithText(ListTile, '롤 RP 4,600개 33,000원'),
      matching: find.byIcon(Icons.delete_outline),
    );
    await tester.ensureVisible(trash);
    await tester.tap(trash);
    await tester.pumpAndSettle();
    expect(find.text('이 게임 재화를 삭제할까요?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, '삭제'));
    await tester.pumpAndSettle();
    expect(settingsService.gameCurrencies, isEmpty);
  });

  testWidgets('게임 과금 한도: 처음엔 정하지 않음, 저장하면 월 한도, [한도 없애기]로 다시 없음 (F9)', (
    tester,
  ) async {
    settingsService.gameMonthlyLimit = null;
    await openSettings(tester);
    expect(find.text('정하지 않음'), findsOneWidget);

    await tapText(tester, '게임 과금 한도');
    expect(find.text('한도 없애기'), findsNothing); // 아직 안 정했으면 "없애기" 버튼 없음
    await fillDialog(tester, '한 달 한도', '50000');
    await tapText(tester, '저장');
    expect(settingsService.gameMonthlyLimit, 50000);
    expect(find.text('월 50,000원'), findsOneWidget);

    await tapText(tester, '게임 과금 한도');
    await tapText(tester, '한도 없애기');
    expect(settingsService.gameMonthlyLimit, isNull);
    expect(find.text('정하지 않음'), findsOneWidget);
  });
}
