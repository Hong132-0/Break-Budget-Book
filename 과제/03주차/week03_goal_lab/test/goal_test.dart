import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week03_goal_lab/main.dart';

void main() {
  testWidgets('AC1: 목표를 입력하고 추가하면 목록에 미완료로 보인다', (tester) async {
    await tester.pumpWidget(const GoalApp());
    await tester.enterText(find.byKey(const Key('goalInput')), 'Flutter 위젯 복습');
    await tester.tap(find.text('추가'));
    await tester.pump();
    expect(find.text('Flutter 위젯 복습'), findsOneWidget);
    expect(find.text('진행 중'), findsOneWidget);
    expect(find.text('완료 0 / 전체 1'), findsOneWidget);
  });

  testWidgets('AC2: 빈 값으로 추가하면 오류가 보이고 목록은 그대로다', (tester) async {
    await tester.pumpWidget(const GoalApp());
    await tester.tap(find.text('추가'));
    await tester.pump();
    expect(find.text('목표를 입력하세요'), findsOneWidget);
    expect(find.text('아직 목표가 없습니다'), findsOneWidget);
  });

  testWidgets('AC3: 목표를 누르면 완료로 바뀌고 다시 누르면 돌아온다', (tester) async {
    await tester.pumpWidget(const GoalApp());
    await tester.enterText(find.byKey(const Key('goalInput')), '과제 제출');
    await tester.tap(find.text('추가'));
    await tester.pump();
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();
    expect(find.text('완료'), findsOneWidget);
    expect(find.text('완료 1 / 전체 1'), findsOneWidget);
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();
    expect(find.text('진행 중'), findsOneWidget);
  });
}
