# PROMPT_COMPARISON — 같은 기능, 요청 A/B

상태: **실행함** (2026-12-09, 두 요청 모두 실제로 보내고 결과를 확인했습니다)

## 공통 조건

- 같은 AI 도구와 모델, 같은 시작 코드(이 커밋의 `lib/main.dart`)
- 기능: "모두 지우기" 버튼 추가
- 실행 방법: `week05_state_lab`의 `lib/`, `test/`, `pubspec.yaml`을 임시 폴더 두 곳(A, B)에 똑같이 복사하고, 각 폴더에서 `claude -p "<요청>"`을 실행했습니다.
  - 과제 문서(README, CONTEXT_PACKET)는 복사하지 않았습니다. A가 맥락 문서를 스스로 찾아 읽지 못하게 하기 위해서입니다.
  - AI에게는 파일 수정만 허용하고(`--permission-mode acceptEdits`) 명령 실행은 허용하지 않았습니다.
  - 두 응답의 코드는 이 저장소에 적용하지 않았습니다. `flutter analyze`와 `flutter test`는 제가 임시 폴더에서 직접 실행했습니다.

## 요청

| | 요청 내용 | 보낸 원문 |
| --- | --- | --- |
| A (맥락 없음) | "무지출 챌린지 화면에 모두 지우기 버튼 추가해줘" | [prompt-A/prompt.txt](evidence/prompt-A/prompt.txt) |
| B (CONTEXT_PACKET 제공) | [CONTEXT_PACKET.md](CONTEXT_PACKET.md) 전체 + "이 조건대로 구현해줘" | [prompt-B/prompt.txt](evidence/prompt-B/prompt.txt) |

## 관찰 기준

| 기준 | A | B |
| --- | --- | --- |
| 새 상태 변수를 만들었는가 | 아니오. `_clearAll()`에서 `_successDays.clear()`만 실행 | 아니오. `_clearAll()`에서 `_successDays.clear()`만 실행 |
| 비어 있을 때 버튼 비활성화 | 예. `onPressed: count == 0 ? null : _clearAll` (계산값 `count`로 판단) | 예. `onPressed: _successDays.isEmpty ? null : _clearAll` (원본 상태로 판단) |
| 패키지 추가 여부 | 없음 (`pubspec.yaml` 그대로) | 없음 (`pubspec.yaml` 그대로) |
| `flutter analyze` 결과 | `No issues found!` | `No issues found!` |
| 테스트를 추가했는가 | 예, 2개. 이름을 스스로 "AC4", "AC5"로 붙임 (월·수·금 3일 표시 후 지우기, 처음엔 꺼져 있다가 하나 고르면 켜짐). 기존 3개 포함 5개 통과 | 예, 2개. CONTEXT_PACKET의 "AC-A", "AC-B"를 이름과 조건 그대로 옮김 (두 요일 표시 후 지우기, 처음엔 꺼져 있음). 기존 3개 포함 5개 통과 |
| AI가 스스로 analyze·test를 돌렸는가 | 아니오. 명령 실행 권한이 없어 못 돌렸다고 응답에 밝힘 | 아니오. 같은 이유. 응답 끝에 제약별 "지킴 / 실행 못 함" 표로 정리 |

근거 파일

| | 응답 원문 | 바꾼 코드 | analyze·test 결과 |
| --- | --- | --- | --- |
| A | [response.md](evidence/prompt-A/response.md) | [changes.diff](evidence/prompt-A/changes.diff) | [check.txt](evidence/prompt-A/check.txt) |
| B | [response.md](evidence/prompt-B/response.md) | [changes.diff](evidence/prompt-B/changes.diff) | [check.txt](evidence/prompt-B/check.txt) |

- 사용한 도구·모델: Claude Code 2.1.337의 `claude -p`(한 번 묻고 끝나는 모드), 모델 `claude-opus-5-5` 지정 (Claude Code가 보조 작업에 `claude-haiku-5-5`도 함께 씀). A·B 모두 같은 설정
- 실행 날짜: 2026-12-09 13:18 (A 49초·11턴, B 54초·13턴, 두 요청을 동시에 실행)
- 결론과 선택한 응답: **B를 선택합니다.**
  - 이번 기능은 작고, 시작 코드의 `lib/main.dart`에 상태 계약 주석이 이미 있어서 맥락이 없는 A도 새 상태 변수 없이 비활성화까지 구현했습니다. 코드만 보면 두 응답의 차이는 작습니다.
  - 차이는 문서와의 연결에서 났습니다. A는 테스트 이름을 "AC4·AC5"로 스스로 지었는데, 이 번호는 이 과제 README의 AC4(계산값 중복 저장 금지)·AC5(맥락 일치)와 겹칩니다. B는 CONTEXT_PACKET의 AC-A·AC-B를 그대로 테스트로 옮겨서, 문서의 인수 조건과 테스트가 같은 이름으로 이어집니다.
  - B는 제약(새 상태 변수, 패키지, 비활성화)마다 지켰는지와 실행하지 못한 검증을 나눠서 보고했습니다.
- 확인하지 못한 항목
  - 두 AI 모두 `flutter analyze`·`flutter test`를 스스로 실행하지 못했습니다. 위 표의 analyze·test 결과는 제가 임시 폴더에서 실행한 것입니다.
  - 두 응답의 버튼을 에뮬레이터 화면에서는 보지 않았습니다 (저장소에 적용하지 않았기 때문).
  - 각 요청을 한 번씩만 보냈습니다. 다시 보내면 결과가 달라질 수 있습니다.
  - B를 실행한 임시 폴더에는 README가 없어서, CONTEXT_PACKET의 근거 "README 2절"을 AI가 직접 읽지 못했습니다 (B는 대신 `lib/main.dart`의 상태 계약 주석을 근거로 썼다고 응답했습니다).
