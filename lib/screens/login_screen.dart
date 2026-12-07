import 'package:flutter/material.dart';

import 'package:break_budget/models/app_info.dart';
import 'package:break_budget/screens/signup_screen.dart';
import 'package:break_budget/services/auth_service.dart';
import 'package:break_budget/widgets/email_field.dart';

/// 로그인 화면(F1). 이메일·비밀번호로 로그인하고, 계정이 없으면 회원가입 화면으로 간다.
/// 로그인에 성공하면 AuthGate가 알아서 하단 탭 화면으로 바꿔 준다.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _loading = false; // Firebase 응답을 기다리는 중인지
  String? _error; // Firebase가 돌려준 오류 안내 (없으면 null)

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus(); // 키보드 내리기
    setState(() {
      _loading = true;
      _error = null;
    });

    final error = await authService.signIn(
      _emailController.text.trim(),
      _passwordController.text,
    );

    // 성공하면 이 화면이 사라지므로, 화면이 남아 있을 때만 상태를 바꾼다.
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          // 키보드가 올라와도 화면이 넘치지 않게 스크롤 가능하게
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.savings, size: 64, color: theme.colorScheme.primary),
                  const SizedBox(height: 16),
                  // 앱 이름과 한 줄 소개 (models/app_info.dart)
                  Text(
                    appName,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    appSlogan,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 32),

                  EmailField(controller: _emailController),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true, // 입력한 글자를 ●로 가리기
                    decoration: const InputDecoration(
                      labelText: '비밀번호',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => (value == null || value.isEmpty)
                        ? '비밀번호를 입력해 주세요'
                        : null,
                  ),

                  // Firebase 오류 안내 (예: 비밀번호가 틀렸을 때)
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Text(
                        _error!,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                  const SizedBox(height: 24),

                  FilledButton(
                    onPressed: _loading ? null : _login, // 기다리는 중엔 못 누르게
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    child: _loading
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('로그인'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SignupScreen()),
                    ),
                    child: const Text('계정이 없나요? 회원가입'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
