import 'package:flutter/material.dart';

import 'package:break_budget/screens/login_screen.dart';
import 'package:break_budget/screens/main_screen.dart';
import 'package:break_budget/services/auth_service.dart';

/// 앱의 첫 화면을 정하는 "문지기". 로그인했으면 하단 탭 화면, 안 했으면 로그인 화면을 보여준다.
/// 로그인·로그아웃할 때마다 자동으로 화면이 바뀐다.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  // 로그인 상태 흐름은 한 번만 만들어 두고 계속 듣는다.
  late final Stream<bool> _loggedInChanges = authService.loggedInChanges();

  @override
  Widget build(BuildContext context) {
    // StreamBuilder: 흐름(Stream)에 새 값이 올 때마다 builder를 다시 실행한다.
    return StreamBuilder<bool>(
      stream: _loggedInChanges,
      initialData: authService.isLoggedIn, // 첫 값이 오기 전에도 깜빡임 없이 바로 보여주기
      builder: (context, snapshot) {
        final loggedIn = snapshot.data ?? false;
        return loggedIn ? const MainScreen() : const LoginScreen();
      },
    );
  }
}
