# CONTEXT_PACKET — 무지출 챌린지에 "모두 지우기" 버튼 추가

## 목표

이번 주 무지출 표시를 한 번에 모두 취소하는 "모두 지우기" 버튼을 추가한다.

## 현재 코드

- `lib/main.dart`의 `_ChallengeScreenState`
- 원본 상태: `final Set<int> _successDays` 하나
- 이벤트 처리: `_toggleDay(int day)`
- 계산값: build 안의 `count`, `rate`, `message`

## 근거

- 상태 계약: 원본 상태는 `_successDays` 하나이고 계산값은 저장하지 않는다 (README 2절).

## 제약

- 새 상태 변수를 만들지 않는다. `_successDays`만 비운다.
- 외부 패키지를 추가하지 않는다.
- 이미 비어 있으면 버튼을 누를 수 없게 한다.

## 인수 조건

- AC-A: 두 요일을 성공으로 표시한 뒤 "모두 지우기"를 누르면 "아직 성공한 날이 없어요", 0%가 보인다.
- AC-B: 아무것도 표시하지 않았을 때는 버튼이 비활성화되어 있다.

## 검증

- `flutter analyze` 경고·오류 0
- `flutter test` 기존 AC1~AC3와 새 AC-A·AC-B 통과
