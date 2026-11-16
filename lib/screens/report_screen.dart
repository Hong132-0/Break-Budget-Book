import 'package:flutter/material.dart';

/// 리포트 탭 화면. 카테고리별 그래프와 월간 환산 리포트(F10)가 들어갈 자리.
class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('리포트')),
      body: const Center(
        child: Text(
          '준비 중\n\n카테고리별 원그래프\n월간 환산 리포트',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
