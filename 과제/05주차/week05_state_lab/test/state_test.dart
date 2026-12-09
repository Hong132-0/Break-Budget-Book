import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week05_state_lab/main.dart';

String textOf(WidgetTester t, String key) =>
    (t.widget(find.byKey(Key(key))) as Text).data!;

void main() {
  testWidgets('AC1: 초기값과 첫 화면이 일치한다 (0일, 0%)', (tester) async {
    await tester.pumpWidget(const StateLabApp());
    expect(textOf(tester, 'message'), '아직 성공한 날이 없어요');
    expect(textOf(tester, 'rate'), '0%');
  });

  testWidgets('AC2: 요일을 한 번 누르면 상태와 화면이 함께 바뀐다', (tester) async {
    await tester.pumpWidget(const StateLabApp());
    await tester.tap(find.text('월'));
    await tester.pump();
    expect(textOf(tester, 'message'), '이번 주 1일 무지출 성공!');
    expect(textOf(tester, 'rate'), '14%');
  });

  testWidgets('AC3: 다시 누르면 값과 화면이 함께 원복된다', (tester) async {
    await tester.pumpWidget(const StateLabApp());
    await tester.tap(find.text('월'));
    await tester.pump();
    await tester.tap(find.text('월'));
    await tester.pump();
    expect(textOf(tester, 'message'), '아직 성공한 날이 없어요');
    expect(textOf(tester, 'rate'), '0%');
  });
}
