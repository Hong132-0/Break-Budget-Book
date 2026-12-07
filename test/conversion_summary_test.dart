import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:break_budget/models/hobby.dart';
import 'package:break_budget/services/settings_service.dart';
import 'package:break_budget/widgets/conversion_summary.dart';

/// 초과분 환산 줄(ConversionSummary)이 좁은 화면에서도 단어 중간이 아니라 항목 사이에서만 줄바꿈되는지 확인한다.
/// (13주차 수동 검사에서 "친구 만 / 나기"로 끊기던 문제)
void main() {
  testWidgets('좁은 폭에서도 항목은 한 줄로 유지되고, 줄은 항목 사이에서만 바뀐다', (tester) async {
    // 준비: 시급 10,320원, 헬스장 1달 30,000원, 친구 만나기 1달 30,000원 (13주차 검사 때와 같은 단위)
    settingsService.disconnect();
    settingsService.saveSurvey(
      hourlyWage: 10320,
      hobbies: {Hobby.exercise, Hobby.friends},
      prices: {Hobby.exercise: 30000, Hobby.friends: 30000},
    );

    // 실행: 폭 320짜리 좁은 칸에 5,000원의 환산 줄을 그린다
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 320,
              child: ConversionSummary(prefix: '넘는 5,000원이면', amount: 5000),
            ),
          ),
        ),
      ),
    );

    // 검증 1: 조각마다 글자가 그대로 있다
    final prefix = find.text('넘는 5,000원이면');
    final work = find.text('알바 약 29분');
    final gym = find.text('· 헬스장 5일 치');
    final friends = find.text('· 친구 만나기 한 달 예산의 16.7%');
    for (final item in [prefix, work, gym, friends]) {
      expect(item, findsOneWidget);
    }

    // 검증 2: 모든 조각의 높이가 한 줄 높이와 같다 = 조각 안에서는 줄이 바뀌지 않았다
    final oneLine = tester.getSize(prefix).height;
    for (final item in [work, gym, friends]) {
      expect(tester.getSize(item).height, oneLine);
    }

    // 검증 3: 폭이 모자라서 마지막 항목은 통째로 아래 줄로 내려갔다
    expect(
      tester.getTopLeft(friends).dy,
      greaterThan(tester.getTopLeft(prefix).dy),
    );
  });
}
