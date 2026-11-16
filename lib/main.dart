import 'package:flutter/material.dart';

import 'package:break_budget/screens/main_screen.dart';

void main() {
  runApp(const BreakBudgetApp());
}

/// 앱 전체의 시작점. 테마(색)와 첫 화면을 정한다.
class BreakBudgetApp extends StatelessWidget {
  const BreakBudgetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Break_Budget', // 앱 이름은 미정 → 정해지면 바꾸기
      debugShowCheckedModeBanner: false, // 오른쪽 위 DEBUG 띠 숨기기
      theme: ThemeData(
        // 임시 색. 중간발표 목업 색이 정해지면 seedColor만 바꾸면 된다.
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MainScreen(),
    );
  }
}
