import 'package:flutter/foundation.dart';

import 'package:break_budget/models/conversion.dart';

/// 사용자 설정(알바 시급, 게임 과금 월 한도)을 보관하는 저장소.
/// 지금은 메모리에만 있고, 11주차에 Firestore users/{uid} 문서로 옮긴다.
/// 값을 바꾸는 화면은 설정 탭(F7 시급, F9 한도)에서 만든다.
class SettingsService extends ChangeNotifier {
  int _hourlyWage = defaultHourlyWage;
  int? _gameMonthlyLimit; // null = 아직 안 정함

  /// 알바 시급 (원)
  int get hourlyWage => _hourlyWage;
  set hourlyWage(int value) {
    _hourlyWage = value;
    notifyListeners(); // 홈처럼 이 값을 쓰는 화면에 "바뀌었어" 알리기
  }

  /// 게임 과금 월 한도 (원). null이면 아직 안 정한 것.
  int? get gameMonthlyLimit => _gameMonthlyLimit;
  set gameMonthlyLimit(int? value) {
    _gameMonthlyLimit = value;
    notifyListeners();
  }
}

/// 앱 전체가 같이 쓰는 설정 저장소 하나
final settingsService = SettingsService();
