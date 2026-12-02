import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:break_budget/services/expense_service.dart';
import 'package:break_budget/services/settings_service.dart';

/// 로그인 상태에 맞춰 Firestore 저장을 켜고 끈다. main()에서 한 번만 부른다.
/// - 로그인하면: 그 사람의 users/{uid}와 지출·설정 저장소를 연결
/// - 로그아웃하면: 연결을 끊고 화면의 데이터를 비움 (다음 사람에게 안 보이게)
/// 테스트에서는 이 함수를 부르지 않으므로, 테스트 중에는 메모리에만 저장된다.
void startCloudSync() {
  // authStateChanges: 로그인·로그아웃할 때마다(그리고 앱을 켤 때 한 번) 알려 준다.
  FirebaseAuth.instance.authStateChanges().listen((user) {
    if (user == null) {
      expenseService.disconnect();
      settingsService.disconnect();
      return;
    }
    final userDoc =
        FirebaseFirestore.instance.collection('users').doc(user.uid);
    expenseService.connect(userDoc);
    settingsService.connect(userDoc, email: user.email ?? '');
  });
}
