import 'package:flutter/material.dart';

/// 홈 탭 화면. 이번 달 요약(F6 홈 요약)이 들어갈 자리.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('홈')),
      body: const Center(
        child: Text(
          '준비 중\n\n이번 달 총액 · 알바 환산\n게임 과금 한도 · 최근 지출 3건',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
