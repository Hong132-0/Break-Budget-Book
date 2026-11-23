import 'package:flutter/material.dart';

/// 이메일 입력 칸. 로그인·회원가입 화면이 같이 쓴다.
class EmailField extends StatelessWidget {
  const EmailField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.emailAddress, // @가 있는 키보드
      decoration: const InputDecoration(
        labelText: '이메일',
        border: OutlineInputBorder(),
      ),
      validator: (value) {
        final email = value?.trim() ?? '';
        if (email.isEmpty) return '이메일을 입력해 주세요';
        if (!email.contains('@')) return '이메일 형식이 올바르지 않아요';
        return null;
      },
    );
  }
}
