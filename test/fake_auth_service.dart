import 'dart:async';

import 'package:break_budget/services/auth_service.dart';

/// 테스트용 가짜 로그인 담당. 진짜 Firebase에 연결하지 않고 로그인·로그아웃을 흉내 낸다.
class FakeAuthService extends AuthService {
  FakeAuthService({this.email});

  /// 로그인한 이메일. null이면 로그아웃 상태.
  String? email;

  /// 값을 넣어 두면 로그인·가입이 이 안내 문구로 실패한다.
  String? error;

  final _changes = StreamController<bool>.broadcast();

  @override
  bool get isLoggedIn => email != null;

  @override
  String? get currentEmail => email;

  @override
  Stream<bool> loggedInChanges() => _changes.stream;

  @override
  Future<String?> signIn(String email, String password) async {
    if (error != null) return error;
    this.email = email;
    _changes.add(true);
    return null;
  }

  @override
  Future<String?> signUp(String email, String password) =>
      signIn(email, password);

  @override
  Future<void> signOut() async {
    email = null;
    _changes.add(false);
  }
}
