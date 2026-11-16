import 'package:flutter/material.dart';

/// 입력(+) 탭 화면. 지출 입력(F3)과 즉시 환산 카드(F4)가 들어갈 자리.
class AddExpenseScreen extends StatelessWidget {
  const AddExpenseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('지출 입력')),
      body: const Center(
        child: Text(
          '준비 중\n\n금액 · 카테고리 · 날짜 · 메모 입력\n즉시 환산 카드',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
