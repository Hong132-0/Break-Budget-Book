import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week04_widget_lab/main.dart';

void main() {
  testWidgets('AC1: 처음 화면에 0원과 카테고리 4개가 보인다', (tester) async {
    await tester.pumpWidget(const WidgetLabApp());
    expect(find.text('0원'), findsOneWidget);
    expect(find.byType(ListTile), findsNWidgets(4));
  });

  testWidgets('AC2: 식비 추가를 누르면 8,000원이 된다', (tester) async {
    await tester.pumpWidget(const WidgetLabApp());
    await tester.tap(find.byTooltip('식비 추가'));
    await tester.pump();
    expect(find.text('8,000원'), findsOneWidget);
  });

  testWidgets('AC3: 초기화를 누르면 다시 0원이 된다', (tester) async {
    await tester.pumpWidget(const WidgetLabApp());
    await tester.tap(find.byTooltip('배달 추가'));
    await tester.pump();
    expect(find.text('20,000원'), findsOneWidget);
    await tester.tap(find.text('초기화'));
    await tester.pump();
    expect(find.text('0원'), findsOneWidget);
  });
}
