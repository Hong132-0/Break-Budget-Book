import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:break_budget/firebase_options.dart';
import 'package:break_budget/models/app_info.dart';
import 'package:break_budget/screens/auth_gate.dart';
import 'package:break_budget/services/cloud_sync.dart';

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

/// 앱 전체의 시작점. 테마(색)와 첫 화면을 정한다.
class BreakBudgetApp extends StatelessWidget {
  const BreakBudgetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appName, // 앱 이름 (models/app_info.dart)
      debugShowCheckedModeBanner: false, // 오른쪽 위 DEBUG 띠 숨기기
      theme: ThemeData(
        // 임시 색. 중간발표 목업 색이 정해지면 seedColor만 바꾸면 된다.
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      // 앱 언어를 한국어로 고정 → 달력(날짜 고르기) 같은 기본 화면도 한국어로 나온다.
      locale: const Locale('ko', 'KR'),
      supportedLocales: const [Locale('ko', 'KR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      // 첫 화면: 로그인했으면 하단 탭 화면, 안 했으면 로그인 화면 (auth_gate.dart)
      home: const AuthGate(),
    );
  }
}
