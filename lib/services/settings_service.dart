import 'package:flutter/foundation.dart';

import 'package:break_budget/models/conversion.dart';
import 'package:break_budget/models/conversion_unit.dart';
import 'package:break_budget/models/hobby.dart';

/// 사용자 설정(알바 시급, 고른 취미, 환산 단위, 게임 과금 월 한도)을 보관하는 저장소.
/// 지금은 메모리에만 있고, 나중에 Firestore users/{uid} 문서와 units 컬렉션으로 옮긴다.
/// 처음 값은 가입 설문(F2)에서 정하고, 바꾸는 화면은 설정 탭(F7 시급·단위, F9 한도)에서 만든다.
class SettingsService extends ChangeNotifier {
  int _hourlyWage = defaultHourlyWage;
  int? _gameMonthlyLimit; // null = 아직 안 정함
  List<Hobby> _hobbies = [];
  List<ConversionUnit> _units = [];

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

  /// 가입 설문에서 고른 취미 (읽기 전용)
  List<Hobby> get hobbies => List.unmodifiable(_hobbies);

  /// 환산에 쓸 단위 목록 (읽기 전용). 알바 시간은 시급으로 따로 계산하므로 여기 없다.
  List<ConversionUnit> get units => List.unmodifiable(_units);

  /// 가입 설문(F2) 결과를 한 번에 저장한다.
  /// [prices]는 설문에서 따로 물어본 가격 (운동·옷·친구 만나기).
  void saveSurvey({
    required int hourlyWage,
    required Set<Hobby> hobbies,
    Map<Hobby, int> prices = const {},
  }) {
    _hourlyWage = hourlyWage;
    // 고른 순서와 상관없이 항상 설문 칩 순서대로 저장한다.
    _hobbies = Hobby.values.where(hobbies.contains).toList();
    // 고른 취미마다 추천 단위를 만든다.
    _units = [];
    for (final hobby in _hobbies) {
      final unit = ConversionUnit.recommendedFor(hobby, price: prices[hobby]);
      if (unit != null) _units.add(unit); // 추천 단위가 없는 취미(게임)는 건너뛴다
    }
    notifyListeners();
  }
}

/// 앱 전체가 같이 쓰는 설정 저장소 하나
final settingsService = SettingsService();
