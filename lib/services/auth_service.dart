import 'package:firebase_auth/firebase_auth.dart';

/// 이메일 회원가입·로그인·로그아웃을 맡는 곳 (Firebase Authentication 사용).
/// 화면들은 Firebase를 직접 부르지 않고 이 파일만 부른다.
class AuthService {
  // getter라서 실제로 쓰는 순간에만 Firebase를 부른다.
  // (테스트에서는 이 클래스를 "가짜"로 바꿔 끼워서 Firebase 없이 화면을 시험한다)
  FirebaseAuth get _auth => FirebaseAuth.instance;

  /// 지금 로그인돼 있는지
  bool get isLoggedIn => _auth.currentUser != null;

  /// 로그인한 이메일 (로그아웃 상태면 null)
  String? get currentEmail => _auth.currentUser?.email;

  /// 로그인 상태가 바뀔 때마다 알려주는 흐름. 로그인하면 true, 로그아웃하면 false.
  Stream<bool> loggedInChanges() =>
      _auth.authStateChanges().map((user) => user != null);

  /// 회원가입. 성공하면 null, 실패하면 한국어 안내 문구를 돌려준다.
  /// (Firebase는 가입에 성공하면 바로 로그인 상태로 만들어 준다)
  Future<String?> signUp(String email, String password) async {
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return null;
    } on FirebaseAuthException catch (e) {
      return authErrorMessage(e.code);
    }
  }

  /// 로그인. 성공하면 null, 실패하면 한국어 안내 문구를 돌려준다.
  Future<String?> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return authErrorMessage(e.code);
    }
  }

  /// 로그아웃
  Future<void> signOut() => _auth.signOut();
}

/// 앱 전체가 같이 쓰는 로그인 담당.
/// final이 아닌 이유: 테스트에서 가짜(FakeAuthService)로 바꿔 끼우기 위해서.
AuthService authService = AuthService();

/// Firebase 오류 코드를 한국어 안내로 바꾼다.
String authErrorMessage(String code) => switch (code) {
      'invalid-email' => '이메일 형식이 올바르지 않아요',
      'email-already-in-use' => '이미 가입된 이메일이에요',
      'weak-password' => '비밀번호는 6자 이상이어야 해요',
      'invalid-credential' ||
      'user-not-found' ||
      'wrong-password' =>
        '이메일 또는 비밀번호가 맞지 않아요',
      'user-disabled' => '사용이 중지된 계정이에요',
      'too-many-requests' => '시도가 너무 많아요. 잠시 후 다시 해 주세요',
      'network-request-failed' => '인터넷 연결을 확인해 주세요',
      'operation-not-allowed' => 'Firebase에서 이메일 로그인이 꺼져 있어요',
      _ => '문제가 생겼어요. 다시 시도해 주세요 ($code)',
    };
