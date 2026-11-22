/// 가치환산 규칙(PRD "가치환산 규칙")을 계산하는 함수 모음.
/// 지금은 알바 시간만 있고, F4 즉시 환산 카드에서 배달·국밥 같은 단위가 늘어난다.
library;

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
