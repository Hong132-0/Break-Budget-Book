# 4주차 과제 — 위젯을 조합한 모바일 화면

- 학번·이름: 2023136101 홍준화
- 과제 안내: [과제안내.md](과제안내.md)
- 프로젝트: [week04_widget_lab/](week04_widget_lab/) ([lib/main.dart](week04_widget_lab/lib/main.dart))
- 상태: **진행 중** (코드·테스트 준비 완료, 실행·캡처 전)

## 1. 화면: 오늘 지출

카테고리 옆 + 버튼을 누르면 "오늘 쓴 돈"이 늘고, 초기화를 누르면 0원이 됩니다.

## 2. 위젯 선택표

| 만들 기능 | 위젯 범주 | 선택한 위젯 | 선택 이유 | 코드 위치 |
| --- | --- | --- | --- | --- |
| 화면 큰 틀과 제목 | 구조 | `Scaffold`, `AppBar` | 제목 줄과 본문 영역을 표준 모양으로 나눔 | `SpendScreen.build` |
| 오늘 쓴 돈 표시 | 보여 주기 | `Text`, `Icon`, `Container` | 금액은 글자로, 지갑 아이콘으로 의미 보강, 배경 상자로 강조 | 위쪽 요약 카드 |
| 아이콘과 금액을 가로로 | 배치 | `Row` | 아이콘 옆에 글자를 나란히 | 요약 카드 안 |
| 위·아래 순서로 쌓기 | 배치 | `Column` | 요약 → 목록 → 초기화 버튼 순서 | `body` |
| 카테고리 목록 | 배치 | `ListView`, `ListTile` | 항목이 늘어나도 스크롤, 아이콘·제목·설명·버튼 자리가 정해져 있음 | `ListView` |
| 금액 더하기 | 동작 | `IconButton` | 줄마다 작은 + 버튼, `tooltip`으로 이름 제공 | `ListTile.trailing` |
| 초기화 | 동작 | `OutlinedButton.icon` | 덜 자주 쓰는 동작이라 테두리 버튼 | 아래 버튼 |

## 3. 결정 근거표

| 위젯 | 공식 문서 위치 | 문서에서 확인한 내용 | 이 화면에 적용한 이유 |
| --- | --- | --- | --- |
| Scaffold | https://api.flutter.dev/flutter/material/Scaffold-class.html | appBar, body 등 Material 화면의 기본 구조를 제공 | 화면 틀을 직접 만들지 않으려고 |
| ListView | https://api.flutter.dev/flutter/widgets/ListView-class.html | 스크롤되는 목록, children으로 고정 목록을 만들 수 있음 | 카테고리 4개를 고정 목록으로 |
| ListTile | https://api.flutter.dev/flutter/material/ListTile-class.html | leading, title, subtitle, trailing 자리를 가진 한 줄 | 아이콘·이름·설명·버튼 배치를 한 번에 |
| IconButton | https://api.flutter.dev/flutter/material/IconButton-class.html | 아이콘 버튼, tooltip 제공 권장 | 화면 읽기와 테스트에서 버튼 이름으로 찾기 |
| Row / Column | https://docs.flutter.dev/ui/layout | 가로·세로 배치의 기본 위젯 | 요약 카드와 전체 세로 배치 |

- 직접 확인한 내용: (실행 후 기입 — 예: 목록이 화면보다 길어지면 스크롤되는지)

## 4. AC 실행 화면

| AC | 내용 | 테스트 | 화면 |
| --- | --- | --- | --- |
| AC1 | 처음 화면에 0원과 카테고리 4개 | `test/widget_test.dart` AC1 | `evidence/ac1.png` |
| AC2 | 식비 + 누르면 8,000원 | `test/widget_test.dart` AC2 | `evidence/ac2.png` |
| AC3 | 배달 + 후 초기화 → 0원 | `test/widget_test.dart` AC3 | `evidence/ac3.png` |

## 5. flutter analyze와 commit

- `flutter analyze`: (실행 후 원문 기입)
- commit: (커밋 후 기입)
