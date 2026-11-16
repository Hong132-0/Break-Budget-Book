import 'package:flutter/material.dart';

/// 내역 탭 화면. 지출 목록(F5 지출 내역)이 들어갈 자리.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('지출 내역')),
      body: const Center(
        child: Text(
          '준비 중\n\n카테고리 필터 · 월별 목록\n수정 · 삭제',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
