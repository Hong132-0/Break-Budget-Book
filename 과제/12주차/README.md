# 12주차 과제

- 학번·이름: 2023136101 홍준화
- 과제 안내: [과제안내.md](과제안내.md)

## 1. 중간발표에서 받은 의견과 PRD 반영

- 받은 의견: 앱이 좋았으나 기능이 좀 더 추가되었으면 좋겠다.
- 반영: **내역 달력**과 **리포트** 기능을 추가했습니다.
  - 리포트(F10): PRD [9df8acf](https://github.com/Hong132-0/Break-Budget-Book/commit/9df8acf) v0.11 → 구현 [22c4de9](https://github.com/Hong132-0/Break-Budget-Book/commit/22c4de9) (12-03)
  - 내역 달력: PRD [de3de4f](https://github.com/Hong132-0/Break-Budget-Book/commit/de3de4f) v0.12 → 구현 [030e7fb](https://github.com/Hong132-0/Break-Budget-Book/commit/030e7fb) (12-03)

## 2. 구현한 사용자 행동 (2026-12-02 ~ 12-03)

PRD 버전을 올린 뒤 그 버전대로 기능을 구현하고, 둘을 같은 시각에 커밋했습니다.

| 기능 | PRD 커밋 | 기능 커밋 |
| --- | --- | --- |
| F2 가입 설문 | [ed3e13e](https://github.com/Hong132-0/Break-Budget-Book/commit/ed3e13e) v0.4 | [c38c8c4](https://github.com/Hong132-0/Break-Budget-Book/commit/c38c8c4) |
| Firestore 저장 (지출·설정·환산 단위) | [42affe7](https://github.com/Hong132-0/Break-Budget-Book/commit/42affe7) v0.5 | [4600692](https://github.com/Hong132-0/Break-Budget-Book/commit/4600692) |
| F4 즉시 환산 카드 | [3b8f4d8](https://github.com/Hong132-0/Break-Budget-Book/commit/3b8f4d8) v0.6 | [8faa55e](https://github.com/Hong132-0/Break-Budget-Book/commit/8faa55e) |
| 금액 단위 버튼·소수점 입력 | [3839366](https://github.com/Hong132-0/Break-Budget-Book/commit/3839366) v0.7 | [33a8a7f](https://github.com/Hong132-0/Break-Budget-Book/commit/33a8a7f) |
| F7 환산 단위 설정 | [f1cb7c8](https://github.com/Hong132-0/Break-Budget-Book/commit/f1cb7c8) v0.8 | [c8b2cbe](https://github.com/Hong132-0/Break-Budget-Book/commit/c8b2cbe) |
| F8 게임 재화 환산 | [2b5afd1](https://github.com/Hong132-0/Break-Budget-Book/commit/2b5afd1) v0.9 | [5dffe30](https://github.com/Hong132-0/Break-Budget-Book/commit/5dffe30) |
| F9 과금 한도 경고 | [569e0d8](https://github.com/Hong132-0/Break-Budget-Book/commit/569e0d8) v0.10 | [5fd65e9](https://github.com/Hong132-0/Break-Budget-Book/commit/5fd65e9) |
| F10 리포트 | [9df8acf](https://github.com/Hong132-0/Break-Budget-Book/commit/9df8acf) v0.11 | [22c4de9](https://github.com/Hong132-0/Break-Budget-Book/commit/22c4de9) |
| 내역 달력 | [de3de4f](https://github.com/Hong132-0/Break-Budget-Book/commit/de3de4f) v0.12 | [030e7fb](https://github.com/Hong132-0/Break-Budget-Book/commit/030e7fb) |

## 3. 프로젝트 정책과 스킬

- **정책:** [CLAUDE.md](../../CLAUDE.md)가 AI 작업 규칙입니다. 이번 주에 실제로 적용된 규칙은 다음과 같습니다.
  - PRD를 버전별 파일로 나누고 이전 버전은 고치지 않는다 → v0.4~v0.12가 각각 새 파일로 남았습니다 ([docs/prd/](../../docs/prd/)).
  - CHANGELOG에 최신순으로 변경 요약 → [CHANGELOG.md](../../docs/prd/CHANGELOG.md)
  - 기능 하나씩 작업하고 커밋 → 위 표처럼 기능마다 PRD 커밋과 기능 커밋이 한 쌍입니다.
  - 커밋 메시지 접두사(`docs:` / `feat:`) → 모든 커밋이 따랐습니다.
- **스킬:** 이번 주에는 스킬을 쓰지 않았습니다. PRD 요구를 화면에서 검사하는 [prd-check 스킬](../../.claude/skills/prd-check/SKILL.md)은 13주차(12-07)에 만들었습니다.

## 4. 구현 현황 문서

[docs/구현현황.md](../../docs/구현현황.md) (12-07 작성): 기능별 내용과 커밋한 날. 요구사항 ID·상태·확인 근거·남은 일 칸을 더 채우는 것은 남은 일입니다.

## 5. 확인과 미실행

- 친구 설문(가정 1·2): 미실행
- 이번 주 기능(F2, F4, F7~F10)은 에뮬레이터에서 직접 눌러 확인했고, 캡처는 남기지 않았습니다. F9는 13주차에 캡처를 남기며 수동 검사했습니다 → [13주차](../13주차/README.md)
- `flutter test`: 12-07 기준 56개 모두 통과
