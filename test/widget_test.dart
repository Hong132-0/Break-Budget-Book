import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:break_budget/main.dart';
import 'package:break_budget/services/auth_service.dart';

import 'fake_auth_service.dart';

void main() {
  testWidgets('하단 탭 5개가 보이고, 탭을 누르면 화면이 바뀐다', (WidgetTester tester) async {
    // 진짜 Firebase 대신 "로그인된 상태"인 가짜를 끼운다.
    authService = FakeAuthService(email: 'test@test.com');
    await tester.pumpWidget(const BreakBudgetApp());

    // 하단 탭이 5개인지 확인
    expect(find.byType(NavigationDestination), findsNWidgets(5));

    // 처음에는 0번(홈) 화면이 보인다
    expect(tester.widget<IndexedStack>(find.byType(IndexedStack)).index, 0);

    // 리포트 탭을 누르면 3번(리포트) 화면으로 바뀐다
    await tester.tap(find.byIcon(Icons.pie_chart_outline));
    await tester.pumpAndSettle();
    expect(tester.widget<IndexedStack>(find.byType(IndexedStack)).index, 3);
  });
}
