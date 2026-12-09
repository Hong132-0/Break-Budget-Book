import 'package:flutter/material.dart';

void main() => runApp(const FirstApp());

/// 2주차 첫 앱: 내가 바꾼 문구를 화면 가운데에 보여준다.
class FirstApp extends StatelessWidget {
  const FirstApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'week2_first_app',
      theme: ThemeData(colorSchemeSeed: Colors.deepPurple),
      home: Scaffold(
        appBar: AppBar(title: const Text('2주차 첫 Flutter 앱')),
        body: const Center(
          child: Text(
            '안녕하세요, 홍준화입니다!\n첫 Flutter 앱 실행 성공',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 22),
          ),
        ),
      ),
    );
  }
}
