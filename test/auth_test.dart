import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:break_budget/main.dart';
import 'package:break_budget/screens/survey_screen.dart';
import 'package:break_budget/services/auth_service.dart';

import 'fake_auth_service.dart';

void main() {
  late FakeAuthService fake;

  // 테스트마다 로그아웃 상태의 가짜 로그인 담당으로 바꿔 끼운다.
  setUp(() {
    fake = FakeAuthService();
    authService = fake;
  });

  Future<void> fillField(WidgetTester tester, String label, String text) =>
      tester.enterText(find.widgetWithText(TextFormField, label), text);

  test('Firebase 오류 코드를 한국어 안내로 바꾼다', () {
    expect(authErrorMessage('email-already-in-use'), '이미 가입된 이메일이에요');
    expect(authErrorMessage('invalid-credential'), '이메일 또는 비밀번호가 맞지 않아요');
    expect(authErrorMessage('뭔지-모름'), '문제가 생겼어요. 다시 시도해 주세요 (뭔지-모름)');
  });

  testWidgets('로그아웃 상태면 로그인 화면이 나오고, 빈칸이면 안내가 나온다', (tester) async {
    await tester.pumpWidget(const BreakBudgetApp());

    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('체감 영수증'), findsOneWidget); // 로그인 화면에 앱 이름이 보인다
    await tester.tap(find.widgetWithText(FilledButton, '로그인'));
    await tester.pump();

    expect(find.text('이메일을 입력해 주세요'), findsOneWidget);
    expect(find.text('비밀번호를 입력해 주세요'), findsOneWidget);
  });

  testWidgets('로그인하면 하단 탭 화면으로 바뀐다', (tester) async {
    await tester.pumpWidget(const BreakBudgetApp());

    await fillField(tester, '이메일', 'me@test.com');
    await fillField(tester, '비밀번호', '123456');
    await tester.tap(find.widgetWithText(FilledButton, '로그인'));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('로그인에 실패하면 오류 안내가 나온다', (tester) async {
    fake.error = '이메일 또는 비밀번호가 맞지 않아요';
    await tester.pumpWidget(const BreakBudgetApp());

    await fillField(tester, '이메일', 'me@test.com');
    await fillField(tester, '비밀번호', 'wrong!');
    await tester.tap(find.widgetWithText(FilledButton, '로그인'));
    await tester.pumpAndSettle();

    expect(find.text('이메일 또는 비밀번호가 맞지 않아요'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('회원가입: 비밀번호 확인이 다르면 안내, 맞으면 가입 → 설문 → 하단 탭 화면', (tester) async {
    await tester.pumpWidget(const BreakBudgetApp());
    await tester.tap(find.text('계정이 없나요? 회원가입'));
    await tester.pumpAndSettle();

    await fillField(tester, '이메일', 'new@test.com');
    await fillField(tester, '비밀번호 (6자 이상)', '123456');
    await fillField(tester, '비밀번호 확인', '654321');
    await tester.tap(find.text('가입하기'));
    await tester.pump();
    expect(find.text('비밀번호가 서로 달라요'), findsOneWidget);

    await fillField(tester, '비밀번호 확인', '123456');
    await tester.tap(find.text('가입하기'));
    await tester.pumpAndSettle();

    expect(fake.email, 'new@test.com');

    // 가입하면 설문(F2)이 먼저 나오고, [시작하기]를 누르면 하단 탭 화면
    expect(find.byType(SurveyScreen), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    await tester.ensureVisible(find.text('시작하기'));
    await tester.tap(find.text('시작하기'));
    await tester.pumpAndSettle();

    expect(find.byType(SurveyScreen), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('설정 탭에서 로그인한 이메일이 보이고, 로그아웃하면 로그인 화면으로', (tester) async {
    fake.email = 'me@test.com';
    await tester.pumpWidget(const BreakBudgetApp());

    await tester.tap(find.byIcon(Icons.settings_outlined)); // 하단 "설정" 탭
    await tester.pumpAndSettle();
    expect(find.text('me@test.com'), findsOneWidget);

    await tester.ensureVisible(find.text('로그아웃')); // 계정 구역이 맨 아래라 스크롤해서 보이게
    await tester.tap(find.text('로그아웃'));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.widgetWithText(FilledButton, '로그인'), findsOneWidget);
  });
}
