import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:break_budget/models/conversion.dart';
import 'package:break_budget/models/conversion_unit.dart';
import 'package:break_budget/models/hobby.dart';
import 'package:break_budget/screens/survey_screen.dart';
import 'package:break_budget/services/settings_service.dart';

void main() {
  // 테스트마다 설정을 처음 상태로 되돌린다.
  setUp(() {
    settingsService.saveSurvey(hourlyWage: defaultHourlyWage, hobbies: {});
  });

  // 설문 화면은 [시작하기]를 누르면 닫히므로, 아래에 빈 화면을 하나 깔고 그 위에 띄운다.
  Future<void> openSurvey(WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const SurveyScreen()),
          ),
          child: const Text('설문 열기'),
        ),
      ),
    ));
    await tester.tap(find.text('설문 열기'));
    await tester.pumpAndSettle();
  }

  Future<void> fillField(WidgetTester tester, String label, String text) =>
      tester.enterText(find.widgetWithText(TextFormField, label), text);

  Future<void> tapStart(WidgetTester tester) async {
    await tester.ensureVisible(find.text('시작하기')); // 화면 아래에 있으면 스크롤해서 보이게
    await tester.tap(find.text('시작하기'));
    await tester.pumpAndSettle();
  }

  test('취미별 추천 단위 (PRD v0.4 표)', () {
    expect(ConversionUnit.recommendedFor(Hobby.foodie)!.label, '국밥 1그릇 10,000원');
    expect(ConversionUnit.recommendedFor(Hobby.delivery)!.label, '배달 1번 15,000원');
    expect(ConversionUnit.recommendedFor(Hobby.game), isNull);
    // 가격을 물어보는 취미는 가격이 있어야 단위가 생긴다.
    expect(ConversionUnit.recommendedFor(Hobby.exercise), isNull);
    expect(
      ConversionUnit.recommendedFor(Hobby.exercise, price: 80000)!.label,
      '헬스장 1달 80,000원',
    );
  });

  testWidgets('아무것도 안 고르고 시작하면 기본 시급만 저장되고 설문이 닫힌다', (tester) async {
    await openSurvey(tester);
    expect(find.text('· 알바 1시간 10,320원'), findsOneWidget); // 기본 시급 미리보기

    await tapStart(tester);

    expect(find.byType(SurveyScreen), findsNothing);
    expect(settingsService.hourlyWage, defaultHourlyWage);
    expect(settingsService.hobbies, isEmpty);
    expect(settingsService.units, isEmpty);
  });

  testWidgets('운동·옷·친구 만나기를 고르면 가격 칸이 나오고, 비우면 안내가 나온다', (tester) async {
    await openSurvey(tester);
    expect(find.text('헬스장 한 달 가격 (PT 포함)'), findsNothing);

    await tester.tap(find.text('운동(헬스)'));
    await tester.tap(find.text('옷'));
    await tester.tap(find.text('친구 만나기'));
    await tester.pump();
    expect(find.text('헬스장 한 달 가격 (PT 포함)'), findsOneWidget);
    expect(find.text('옷에 한 달 동안 쓰는 돈 (대략)'), findsOneWidget);
    expect(find.text('친구 만날 때 한 달 동안 쓰는 돈 (대략)'), findsOneWidget);

    await tapStart(tester);
    expect(find.text('금액을 입력해 주세요'), findsNWidgets(3));
    expect(find.byType(SurveyScreen), findsOneWidget); // 닫히지 않는다
  });

  testWidgets('시급을 비우거나 0을 넣으면 안내가 나온다', (tester) async {
    await openSurvey(tester);

    await fillField(tester, '알바 시급', '');
    await tapStart(tester);
    expect(find.text('시급을 입력해 주세요'), findsOneWidget);

    await fillField(tester, '알바 시급', '0');
    await tapStart(tester);
    expect(find.text('0원보다 큰 금액을 입력해 주세요'), findsOneWidget);
    expect(find.byType(SurveyScreen), findsOneWidget);
  });

  testWidgets('고른 취미에 맞는 추천 단위가 미리 보이고, 시작하면 저장된다', (tester) async {
    await openSurvey(tester);

    await tester.tap(find.text('배달 음식'));
    await tester.tap(find.text('게임'));
    await tester.tap(find.text('맛집'));
    await tester.tap(find.text('운동(헬스)'));
    await tester.pump();
    await fillField(tester, '헬스장 한 달 가격 (PT 포함)', '80000');
    await fillField(tester, '알바 시급', '12000');
    await tester.pump();

    // 미리보기
    expect(find.text('· 알바 1시간 12,000원'), findsOneWidget);
    expect(find.text('· 헬스장 1달 80,000원'), findsOneWidget);
    expect(find.text('· 국밥 1그릇 10,000원'), findsOneWidget);
    expect(find.text('· 배달 1번 15,000원'), findsOneWidget);
    expect(find.text('게임 재화 환율은 나중에 설정에서 넣을 수 있어요'), findsOneWidget);

    await tapStart(tester);

    expect(find.byType(SurveyScreen), findsNothing);
    expect(settingsService.hourlyWage, 12000);
    // 누른 순서와 상관없이 칩 순서대로 저장된다.
    expect(settingsService.hobbies,
        [Hobby.game, Hobby.exercise, Hobby.foodie, Hobby.delivery]);
    // 게임은 추천 단위가 없어서 3개
    expect(settingsService.units.map((u) => u.label), [
      '헬스장 1달 80,000원',
      '국밥 1그릇 10,000원',
      '배달 1번 15,000원',
    ]);
  });
}
