# 작업 자료 묶음 — 첫 구현 작업: 하단 탭 5개와 화면 뼈대

> 10주차(2026-11-16)에 Claude Code에게 첫 작업을 맡길 때 실제로 준 자료입니다.

## 작업 하나

하단 탭 5개(홈, 내역, +, 리포트, 설정)와 각 화면의 빈 뼈대를 `lib/screens/`에 파일별로 만든다. 결과 커밋: [dfaa412 feat: 하단 탭 5개와 화면 뼈대 추가](https://github.com/Hong132-0/Break-Budget-Book/commit/dfaa412) (2026-11-16).

## 자료표

| 자료 | 위치 | 왜 줬는가 |
| --- | --- | --- |
| 요구사항 | [docs/prd/PRD_v0.2.md](../../docs/prd/PRD_v0.2.md) | 기능 F1~F10, 화면 구성, 환산 규칙의 기준 |
| 작업 규칙 | [CLAUDE.md](../../CLAUDE.md) | 폴더 구조, 색, 한 번에 화면 하나, analyze 확인, push 전 확인 |
| 첫 프롬프트 | 아래 | 이번 작업의 범위와 순서 |
| 화면 목업 | [중간발표 장표](../11주차/중간발표/) | 화면 모양 참고 |

## 첫 프롬프트에서 정한 것

- 한국어로 짧게 설명, 새 파일마다 역할 한 줄
- 한 번에 화면 하나, 큰 변경은 계획을 먼저 보여주고 확인
- `main.dart` 하나에 몰지 않고 screens / models / widgets / services로 나눔
- 고친 뒤 `flutter analyze`, `flutter run`은 내가 따로 켜고 핫 리로드
- Firebase는 11주차부터, 그 전에는 메모리에서만
- git: `.gitignore` 확인 → 첫 커밋, 기능 하나마다 커밋 제안, push는 내 확인 후

## 제약

- Antigravity IDE 환경 (교수님 조건). 그 안의 터미널에서 Claude Code 사용
- Windows, Flutter SDK `~/flutter`, Android 에뮬레이터
