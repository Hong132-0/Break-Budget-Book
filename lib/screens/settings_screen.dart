import 'package:flutter/material.dart';

import 'package:break_budget/services/auth_service.dart';

/// 설정 탭 화면. 지금은 로그인 계정과 로그아웃(F1)만 있다.
/// 시급 수정·환산 단위 설정(F7), 게임 재화(F8), 과금 한도(F9)가 들어갈 자리.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('설정')),
      body: ListView(
        children: [
          // 1. 계정
          ListTile(
            leading: const Icon(Icons.account_circle),
            title: const Text('로그인 계정'),
            subtitle: Text(authService.currentEmail ?? '-'),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('로그아웃'),
            // 로그아웃하면 AuthGate가 알아서 로그인 화면으로 바꿔 준다.
            onTap: () => authService.signOut(),
          ),
          const Divider(),

          // 2. 앞으로 만들 설정
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              '준비 중\n\n시급 수정\n환산 단위 추가 · 삭제\n게임 과금 한도',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
