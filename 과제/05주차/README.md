# 5주차 과제 — 상태 기능과 작업 컨텍스트

- 학번·이름: 2023136101 홍준화
- 과제 안내: [과제안내.md](과제안내.md)
- 프로젝트: [week05_state_lab/](week05_state_lab/) ([lib/main.dart](week05_state_lab/lib/main.dart))
- 상태: **진행 중** (코드·테스트·문서 준비 완료, 실행·캡처·프롬프트 비교 전)

## 1. 상태 기능: 이번 주 무지출 챌린지

요일을 누르면 "무지출 성공"으로 표시되고, 다시 누르면 취소됩니다. 성공 일수, 진행률, 안내 문구가 함께 바뀝니다.

## 2. 상태 계약과 흐름

| 구분 | 이름 | 누가 가짐 | 설명 |
| --- | --- | --- | --- |
| 원본 상태 | `_successDays` (요일 번호 집합) | `_ChallengeScreenState` | 저장하는 값은 이것 하나 |
| 계산값 | 성공 일수 `count` | build 안에서 계산 | `_successDays.length` |
| 계산값 | 진행률 `rate` | build 안에서 계산 | `count / 7` |
| 계산값 | 안내 문구 `message` | build 안에서 계산 | 0일이면 "아직 성공한 날이 없어요" |

```mermaid
flowchart LR
  E[요일 칩을 누름] --> T[_toggleDay: 집합에 있으면 빼고, 없으면 넣음]
  T --> S[setState]
  S --> B[build: count·rate·message 계산]
  B --> U[문구·진행 막대·칩 선택 표시]
```

## 3. 프로젝트 컨텍스트 지도

| 파일 | 화면 | 상태 | 데이터 |
| --- | --- | --- | --- |
| `lib/main.dart` | `ChallengeScreen` | `_successDays` | 요일 이름 `days` (상수) |
| `test/state_test.dart` | — | AC1~AC3 확인 | — |

## 4. 문서

- [CONTEXT_PACKET.md](CONTEXT_PACKET.md): AI에게 줄 작업 묶음
- [PROMPT_COMPARISON.md](PROMPT_COMPARISON.md): 요청 A/B 비교 (실행 전)

## 5. 인수 조건 확인

| AC | 내용 | 근거 | 판정 |
| --- | --- | --- | --- |
| AC1 | 초기값 0일·0%와 첫 화면 일치 | `test/state_test.dart` AC1, `evidence/initial.png` | (실행 후) |
| AC2 | 한 번 누르면 상태와 화면이 함께 바뀜 | AC2 테스트, `evidence/changed.png` | (실행 후) |
| AC3 | 다시 누르면 원복 | AC3 테스트, `evidence/reverted.png` | (실행 후) |
| AC4 | 계산값을 따로 저장하지 않음 | 위 상태 계약, 코드의 State 필드는 `_successDays` 하나 | 코드 확인 |
| AC5 | 컨텍스트 문서가 실제 프로젝트와 일치 | CONTEXT_PACKET의 파일·AC | (실행 후 확인) |
| AC6 | A/B를 실제 관찰로 비교 | PROMPT_COMPARISON | 미실행 |
| AC7 | 기능·문서·화면·분석이 같은 기능 | 이 문서 | (실행 후) |

- `flutter analyze`: (실행 후 원문 기입)
- commit: (커밋 후 기입, 메시지 `feat: document state and task context`)

## 6. 제출 설명

- 누가 상태를 소유하는가: `_ChallengeScreenState`가 `_successDays` 하나를 소유하고, 나머지는 모두 거기서 계산합니다.
- AI에게 어떤 자료를 왜 제공했는가: (비교 실행 후 기입)
- 실행 증거가 어느 AC를 확인하는가: 위 5절 표
- 다음 수정에 무엇을 다시 읽어야 하는가: 상태 계약 표와 `_toggleDay`, `test/state_test.dart`
