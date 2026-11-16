import 'package:flutter/material.dart';

/// 설정 탭 화면. 시급 수정과 환산 단위 설정(F7)이 들어갈 자리.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('설정')),
      body: const Center(
        child: Text(
          '준비 중\n\n시급 수정\n환산 단위 추가 · 삭제',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
