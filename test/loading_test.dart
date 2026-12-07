import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:break_budget/main.dart';
import 'package:break_budget/services/auth_service.dart';
import 'package:break_budget/services/expense_service.dart';
import 'package:break_budget/services/settings_service.dart';

import 'fake_auth_service.dart';

/// 로딩 표시(PRD v1.3): 로그인 직후 데이터를 받아 오는 동안 "0원" 대신 로딩 표시를 보여준다.
void main() {
  setUp(() {
    authService = FakeAuthService(email: 'me@test.com');
    settingsService.disconnect();
  });
  // 테스트가 끝나면 로딩 상태를 꺼 둔다 (다른 테스트에 남지 않게)
  tearDown(() => expenseService.loadingForTest = false);

  test('Firestore에 연결하기 전(로그아웃·테스트)에는 불러오는 중이 아니다', () {
    expect(expenseService.isLoading, isFalse);
    expect(settingsService.isLoading, isFalse);
  });

  testWidgets('불러오는 동안 로딩 표시가 화면을 덮고, 끝나면 사라진다', (tester) async {
    // 준비: 로그인된 상태로 앱을 띄운다 (홈 화면)
    await tester.pumpWidget(const BreakBudgetApp());
    expect(find.text('불러오는 중…'), findsNothing);
    expect(find.text('최근 지출').hitTestable(), findsOneWidget);

    // 실행 1: 불러오는 중 상태가 된다
    expenseService.loadingForTest = true;
    await tester.pump(); // 로딩 동그라미는 계속 돌아서 pumpAndSettle은 쓰지 않는다

    // 검증 1: 로딩 표시가 보이고, 홈 화면은 덮여서 보이지도 눌리지도 않는다
    expect(find.text('불러오는 중…'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('최근 지출').hitTestable(), findsNothing);
    // 하단 탭은 그대로 보인다
    expect(find.byType(NavigationBar), findsOneWidget);

    // 실행 2: 데이터가 도착해서 로딩이 끝난다
    expenseService.loadingForTest = false;
    await tester.pump();

    // 검증 2: 로딩 표시가 사라지고 홈 화면이 다시 보인다
    expect(find.text('불러오는 중…'), findsNothing);
    expect(find.text('최근 지출').hitTestable(), findsOneWidget);
  });
}
