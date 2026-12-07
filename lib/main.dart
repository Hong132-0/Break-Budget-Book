import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:break_budget/firebase_options.dart';
import 'package:break_budget/models/app_info.dart';
import 'package:break_budget/screens/auth_gate.dart';
import 'package:break_budget/services/cloud_sync.dart';
import 'package:break_budget/services/settings_service.dart';

// async: Firebase 준비가 끝날 때까지 기다렸다가(await) 앱을 띄운다.
Future<void> main() async {
  // Firebase처럼 안드로이드 기능을 쓰는 패키지를 runApp 전에 부르려면 먼저 필요한 줄
  WidgetsFlutterBinding.ensureInitialized();
  // firebase_options.dart(flutterfire가 만든 파일)의 정보로 break-budget 프로젝트에 연결
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // 로그인하면 지출·설정을 Firestore에 저장하도록 연결 (cloud_sync.dart)
  startCloudSync();
  runApp(const BreakBudgetApp());
}

/// 앱 전체의 시작점. 테마(색·밝기)와 첫 화면을 정한다.
class BreakBudgetApp extends StatelessWidget {
  const BreakBudgetApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 설정(테마 색, 화면 모드)이 바뀌면 앱 전체를 새 테마로 다시 그린다.
    return ListenableBuilder(
      listenable: settingsService,
      builder: (context, _) {
        // 사용자가 고른 색 (기본은 딥 퍼플). 이 색 하나에서 버튼·카드 등의 색이 자동으로 만들어진다.
        final seed = settingsService.themeColor.seed;

        return MaterialApp(
          title: appName, // 앱 이름 (models/app_info.dart)
          debugShowCheckedModeBanner: false, // 오른쪽 위 DEBUG 띠 숨기기
          // 밝은 화면용 테마
          theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: seed)),
          // 어두운 화면용 테마 (같은 색에서 어두운 버전을 만든다)
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: seed,
              brightness: Brightness.dark,
            ),
          ),
          // 밝게 / 어둡게 / 시스템 설정 따르기 중 무엇을 쓸지
          themeMode: settingsService.themeMode,
          // 앱 언어를 한국어로 고정 → 달력(날짜 고르기) 같은 기본 화면도 한국어로 나온다.
          locale: const Locale('ko', 'KR'),
          supportedLocales: const [Locale('ko', 'KR')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          // 첫 화면: 로그인했으면 하단 탭 화면, 안 했으면 로그인 화면 (auth_gate.dart)
          home: const AuthGate(),
        );
      },
    );
  }
}
