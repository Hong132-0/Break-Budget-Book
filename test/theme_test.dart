import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:break_budget/main.dart';
import 'package:break_budget/models/app_theme.dart';
import 'package:break_budget/models/expense.dart';
import 'package:break_budget/screens/settings_screen.dart';
import 'package:break_budget/services/auth_service.dart';
import 'package:break_budget/services/settings_service.dart';
import 'package:break_budget/widgets/category_style.dart';
import 'package:break_budget/widgets/receipt_card.dart';

import 'fake_auth_service.dart';

/// 화면 설정(PRD v1.2): 테마 색 8가지 선택, 화면 모드(밝게·어둡게·시스템), 어두운 화면에서의 색
void main() {
  // 테스트마다: 가짜 로그인 + 설정을 처음 상태(딥 퍼플, 밝게)로
  setUp(() {
    authService = FakeAuthService(email: 'me@test.com');
    settingsService.disconnect();
  });

  // 화면 아래에 있으면 스크롤해서 보이게 한 다음 누른다
  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).first);
    await tester.tap(find.text(text).first);
    await tester.pumpAndSettle();
  }

  test('처음 값은 딥 퍼플·밝게이고, 로그아웃(연결 끊기)하면 처음 값으로 돌아간다', () {
    expect(settingsService.themeColor, AppThemeColor.deepPurple);
    expect(settingsService.themeMode, ThemeMode.light);

    settingsService.themeColor = AppThemeColor.teal;
    settingsService.themeMode = ThemeMode.dark;
    settingsService.disconnect();

    expect(settingsService.themeColor, AppThemeColor.deepPurple);
    expect(settingsService.themeMode, ThemeMode.light);
  });

  testWidgets('설정에서 테마 색을 누르면 색 8개가 나오고, 고르면 바로 저장된다', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
    expect(find.text('딥 퍼플'), findsOneWidget); // 지금 색 이름

    await tapText(tester, '테마 색');
    for (final color in AppThemeColor.values) {
      expect(find.text(color.label), findsWidgets); // 8가지가 모두 보인다
    }
    // 빨강은 경고색이라 목록에 없다
    expect(AppThemeColor.values.any((c) => c.seed == Colors.red), isFalse);

    await tapText(tester, '블루');
    expect(settingsService.themeColor, AppThemeColor.blue);

    await tapText(tester, '닫기');
    expect(find.text('블루'), findsOneWidget); // 설정 줄에 고른 색 이름
  });

  testWidgets('화면 모드 버튼을 누르면 밝게·어둡게·시스템이 바뀐다', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));

    await tapText(tester, '어둡게');
    expect(settingsService.themeMode, ThemeMode.dark);

    await tapText(tester, '시스템');
    expect(settingsService.themeMode, ThemeMode.system);

    await tapText(tester, '밝게');
    expect(settingsService.themeMode, ThemeMode.light);
  });

  testWidgets('고른 색과 화면 모드가 앱 전체 테마에 바로 반영된다', (tester) async {
    await tester.pumpWidget(const BreakBudgetApp());

    // 지금 화면에 실제로 적용된 테마
    ThemeData currentTheme() =>
        Theme.of(tester.element(find.byType(NavigationBar)));

    // 준비: 처음에는 딥 퍼플·밝은 화면
    expect(
      currentTheme().colorScheme.primary,
      ColorScheme.fromSeed(seedColor: Colors.deepPurple).primary,
    );
    expect(currentTheme().brightness, Brightness.light);

    // 실행 1: 색을 청록으로
    settingsService.themeColor = AppThemeColor.teal;
    await tester.pumpAndSettle();
    expect(
      currentTheme().colorScheme.primary,
      ColorScheme.fromSeed(seedColor: Colors.teal).primary,
    );

    // 실행 2: 어둡게
    settingsService.themeMode = ThemeMode.dark;
    await tester.pumpAndSettle();
    expect(currentTheme().brightness, Brightness.dark);
    expect(
      currentTheme().colorScheme.primary,
      ColorScheme.fromSeed(
        seedColor: Colors.teal,
        brightness: Brightness.dark,
      ).primary,
    );
  });

  testWidgets('영수증 카드의 종이 색: 밝은 화면은 흰색, 어두운 화면은 흰색이 아니다', (tester) async {
    Future<Color> paperColor(Brightness brightness) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.deepPurple,
              brightness: brightness,
            ),
          ),
          home: const Scaffold(body: ReceiptCard(amount: 10000)),
        ),
      );
      await tester.pumpAndSettle();
      return tester.widget<PhysicalShape>(find.byType(PhysicalShape)).color;
    }

    expect(await paperColor(Brightness.light), Colors.white);
    // 어두운 화면에서는 글자가 밝은색이라, 흰 종이면 글자가 안 보인다
    expect(await paperColor(Brightness.dark), isNot(Colors.white));
  });

  test('카테고리 색은 어두운 화면용 값이 따로 있다', () {
    for (final category in ExpenseCategory.values) {
      expect(
        categoryColor(category, dark: true),
        isNot(categoryColor(category)),
      );
    }
  });
}
