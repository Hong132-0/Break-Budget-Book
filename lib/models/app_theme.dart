import 'package:flutter/material.dart';

/// 설정에서 고를 수 있는 테마 색 8가지 (PRD v1.2 "화면 설정").
/// 색 하나(seed)만 정하면 버튼·카드·글자 색은 Flutter가 어울리게 만들어 준다.
/// 빨강은 한도 초과 경고에 쓰는 색이라 목록에 넣지 않는다.
enum AppThemeColor {
  deepPurple('딥 퍼플', Colors.deepPurple), // 기본값
  indigo('인디고', Colors.indigo),
  blue('블루', Colors.blue),
  teal('청록', Colors.teal),
  green('그린', Colors.green),
  orange('오렌지', Colors.orange),
  pink('핑크', Colors.pink),
  brown('브라운', Colors.brown);

  const AppThemeColor(this.label, this.seed);

  /// 선택 창에 보여줄 이름
  final String label;

  /// 테마를 만드는 바탕 색
  final Color seed;
}

/// 화면 모드(밝게·어둡게·시스템 설정 따르기)의 한국어 이름.
/// ThemeMode는 Flutter에 들어 있는 값이다.
String themeModeLabel(ThemeMode mode) => switch (mode) {
  ThemeMode.light => '밝게',
  ThemeMode.dark => '어둡게',
  ThemeMode.system => '시스템',
};
