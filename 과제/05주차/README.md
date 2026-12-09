# 5주차 과제 — 상태 기능과 작업 컨텍스트

- 학번·이름: 2023136101 홍준화
- 과제 안내: [과제안내.md](과제안내.md)
- 프로젝트: [week05_state_lab/](week05_state_lab/) ([lib/main.dart](week05_state_lab/lib/main.dart))
- 상태: **부분 완료** (2026-12-09: 자동 테스트 AC1~AC3 통과, 첫 화면 캡처, 요청 A/B 실제 비교 완료. 버튼을 눌러야 하는 변경·원복 화면은 미실행)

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
- [PROMPT_COMPARISON.md](PROMPT_COMPARISON.md): 요청 A/B 비교 (2026-12-09 실행, 근거는 `evidence/prompt-A/`, `evidence/prompt-B/`)

## 5. 인수 조건 확인

| AC | 내용 | 근거 | 판정 |
| --- | --- | --- | --- |
| AC1 | 초기값 0일·0%와 첫 화면 일치 | `test/state_test.dart` AC1, [evidence/initial.png](evidence/initial.png) ("아직 성공한 날이 없어요", 0%, 요일 칩 7개 모두 선택 안 됨) | 통과 |
| AC2 | 한 번 누르면 상태와 화면이 함께 바뀜 | AC2 테스트 통과, 실행 화면은 미실행 | 테스트만 통과 |
| AC3 | 다시 누르면 원복 | AC3 테스트 통과, 실행 화면은 미실행 | 테스트만 통과 |
| AC4 | 계산값을 따로 저장하지 않음 | 위 상태 계약, 코드의 State 필드는 `_successDays` 하나 | 코드 확인 |
| AC5 | 컨텍스트 문서가 실제 프로젝트와 일치 | CONTEXT_PACKET의 파일·클래스·변수·함수 이름(`lib/main.dart`, `_ChallengeScreenState`, `_successDays`, `_toggleDay`, `count`·`rate`·`message`)을 코드와 하나씩 대조 | 통과 |
| AC6 | A/B를 실제 관찰로 비교 | PROMPT_COMPARISON: `claude -p`로 A·B를 실제로 보내고, 응답 원문·바뀐 코드·analyze·test 결과와 확인하지 못한 항목을 따로 적음 | 통과 |
| AC7 | 기능·문서·화면·분석이 같은 기능 | 이 문서: 코드·테스트·첫 화면·analyze가 모두 `week05_state_lab`의 무지출 챌린지를 가리킴 | 부분 통과 (변경·원복 화면 미실행) |

- `flutter analyze`: 코드 문제 없음, `No issues found!` (원문: [evidence/analyze.txt](evidence/analyze.txt))
  - 프로젝트 폴더에서 바로 실행하면 경로(`과제/05주차`)의 한글 때문에 분석 도구가 코드를 검사하기 전에 `FormatException`으로 종료됩니다(exit code 255). 그래서 같은 폴더에서 `dart analyze`를 실행한 결과와, 같은 파일을 한글이 없는 경로에 복사해 `flutter analyze`를 실행한 결과를 함께 남겼습니다.
- `flutter test`: 3개 모두 통과 (원문: [evidence/test.txt](evidence/test.txt))
- `flutter create`가 만든 기본 테스트 `test/widget_test.dart`(카운터 앱용, 없는 `MyApp`을 불러서 컴파일 안 됨)는 지웠습니다.
- Android 빌드: 경로의 한글 때문에 2주차와 같은 Gradle 경로 검사에 걸리므로, 빌드 전에 `android/gradle.properties`에 `android.overridePathCheck=true`를 넣었습니다. 그 뒤 `flutter build apk --debug`가 성공했고 에뮬레이터에 설치했습니다.
- commit: [b89e55e](https://github.com/Hong132-0/Break-Budget-Book/commit/b89e55e) `feat: document state and task context` (2026-12-09, 검사 결과·첫 화면·A/B 비교·Android 폴더). 앱 코드와 CONTEXT_PACKET은 [66ed451](https://github.com/Hong132-0/Break-Budget-Book/commit/66ed451)에서 추가

## 6. 제출 설명

- 누가 상태를 소유하는가: `_ChallengeScreenState`가 `_successDays` 하나를 소유하고, 나머지는 모두 거기서 계산합니다.
- AI에게 어떤 자료를 왜 제공했는가: 요청 B에 CONTEXT_PACKET(목표, 현재 코드 위치, 상태 계약 근거, 제약 3개, AC-A·AC-B, 검증 명령)을 줬습니다. "새 상태 변수를 만들지 않는다", "비어 있으면 버튼을 끈다"처럼 코드만 봐서는 알 수 없는 조건과, 끝났는지 판단할 인수 조건을 AI가 알게 하려고 했습니다. 실제로 B는 AC-A·AC-B를 이름 그대로 테스트로 만들었고, 맥락이 없는 A는 테스트 번호를 스스로 "AC4·AC5"로 지어 이 문서의 AC4·AC5와 겹쳤습니다.
- 실행 증거가 어느 AC를 확인하는가: 위 5절 표
- 다음 수정에 무엇을 다시 읽어야 하는가: 상태 계약 표와 `_toggleDay`, `test/state_test.dart`
