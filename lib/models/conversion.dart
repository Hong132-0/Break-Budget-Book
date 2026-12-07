/// 가치환산 규칙(PRD "가치환산 규칙")을 계산하는 함수 모음.
/// 알바 시간은 시급으로, 나머지(배달·국밥·헬스장·옷 등)는 환산 단위(ConversionUnit)로 계산한다.
library;

import 'package:break_budget/models/conversion_unit.dart';
import 'package:break_budget/models/expense.dart';
import 'package:break_budget/models/hobby.dart';

/// 알바 시급 기본값 (2026년 최저시급). 설정(F7)에서 바꾸기 전까지 쓴다.
const int defaultHourlyWage = 10320;

/// 금액을 알바 시간으로 바꾼 글자. 예: 50,000원, 시급 10,320원 → "4시간 51분"
String workTimeText(int amount, int hourlyWage) {
  if (hourlyWage <= 0) return '-'; // 시급이 0이면 나눌 수 없다

  final totalMinutes = (amount * 60 / hourlyWage).round(); // 분 단위로 반올림
  final hours = totalMinutes ~/ 60; // 60으로 나눈 몫 = 시간
  final minutes = totalMinutes % 60; // 60으로 나눈 나머지 = 분

  if (hours == 0) return '$minutes분';
  if (minutes == 0) return '$hours시간';
  return '$hours시간 $minutes분';
}

/// 금액을 환산 단위 하나로 바꾼 글자 (F4 즉시 환산 카드). 50,000원일 때 예:
/// - 개수: 배달 1번 15,000원 → "배달 3.3번" (지출 ÷ 가격 × 개수)
///         롤 RP 10,000원에 1,380개 → "롤 RP 6,900개" (게임 재화, F8)
/// - 일:   헬스장 한 달 300,000원 → "헬스장 5일 치" (지출 ÷ 한 달 가격 × 30)
/// - 비율: 옷 한 달 100,000원 → "옷 한 달 예산의 50%" (지출 ÷ 한 달 금액 × 100)
String unitText(int amount, ConversionUnit unit) =>
    '${unit.name} ${unitValueText(amount, unit)}';

/// 위 글자에서 단위 이름을 뺀 값 부분만. 예: "3.3번", "5일 치", "한 달 예산의 50%"
/// 영수증 모양 카드처럼 이름(왼쪽)과 값(오른쪽)을 따로 놓을 때 쓴다.
String unitValueText(int amount, ConversionUnit unit) {
  if (unit.price <= 0) return '-'; // 가격이 0이면 나눌 수 없다

  return switch (unit.display) {
    UnitDisplay.count =>
      '${oneDecimalText(amount * unit.quantity, unit.price)}${unit.counter}',
    UnitDisplay.days => '${oneDecimalText(amount * 30, unit.price)}일 치',
    UnitDisplay.percent =>
      '한 달 예산의 ${oneDecimalText(amount * 100, unit.price)}%',
  };
}

/// 금액을 알바 시간 + 생활 단위들로 바꾼 한 줄 (F9 초과분 환산).
/// 게임 재화는 과금을 부추기지 않도록 넣지 않는다 → [lifeUnits]에는 생활 단위만 넘긴다.
/// 예: 12,000원, 시급 10,320원, 배달 1번 15,000원 → "알바 약 1시간 10분 · 배달 0.8번"
String conversionSummary(
  int amount,
  int hourlyWage,
  List<ConversionUnit> lifeUnits,
) => conversionItems(amount, hourlyWage, lifeUnits).join(' · ');

/// 위 한 줄을 항목별로 나눈 목록. 예: ["알바 약 1시간 10분", "배달 0.8번"]
/// 화면에서는 항목마다 따로 그려서, 줄이 바뀌더라도 항목 사이에서만 바뀌게 한다 (ConversionSummary 위젯).
List<String> conversionItems(
  int amount,
  int hourlyWage,
  List<ConversionUnit> lifeUnits,
) => [
  '알바 약 ${workTimeText(amount, hourlyWage)}',
  for (final unit in lifeUnits) unitText(amount, unit),
];

/// 나눗셈 결과를 소수점 한 자리 글자로 바꾼다 (둘째 자리에서 반올림, 끝의 .0은 뗀다).
/// 예: 50000 ÷ 15000 = 3.333… → "3.3", 50000 ÷ 10000 = 5 → "5", 큰 수는 "1,000"처럼 쉼표
String oneDecimalText(int numerator, int denominator) {
  // 0.1이 몇 개인지 센다. 예: 3.333… → 33.33… → 반올림해서 33개
  final tenths = (numerator * 10 / denominator).round();
  final whole = tenths ~/ 10; // 정수 부분 (33 → 3)
  final decimal = tenths % 10; // 소수 첫째 자리 (33 → 3)
  return decimal == 0 ? withComma(whole) : '${withComma(whole)}.$decimal';
}
