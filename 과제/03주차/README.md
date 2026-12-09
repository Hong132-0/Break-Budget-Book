# 3주차 과제 — 작은 기능 요구사항 컨텍스트

- 학번·이름: 2023136101 홍준화
- 과제 안내: [과제안내.md](과제안내.md)
- 프로젝트: [week03_goal_lab/](week03_goal_lab/) (`_addGoal`, `_toggleGoal`은 [lib/main.dart](week03_goal_lab/lib/main.dart))
- 상태: **부분 완료** (2026-12-09: 자동 테스트 AC1~AC3 통과, Android 빌드·설치 성공. 버튼을 눌러야 하는 실행 화면 캡처는 미실행)
- 참고: 수업 실습 파일(`03주차_실습.md`)이 없어 과제 안내의 명세만 보고 구현했습니다.

## 1. 사용자 목표와 스토리

- 기능 이름: StudyGoal 추가·완료 전환
- 대상 사용자: 시험·과제 기간에 할 공부를 잊지 않고 챙기고 싶은 대학생
- 문제: 해야 할 공부가 머릿속에만 있으면 무엇을 끝냈고 무엇이 남았는지 헷갈린다.
- 사용자 스토리: **사용자로서** 공부 목표를 적고 끝낸 것을 표시하기를 **원한다. 그래서** 남은 공부가 몇 개인지 한눈에 알 수 있다.

## 2. 기능 범위와 제약

| 항목 | 내용 |
| --- | --- |
| 포함 범위 | 목표 입력, 목표 추가, 완료로 표시, 완료 취소, 완료 수/전체 수 표시 |
| 제외 범위 | 목표 삭제, 목표 수정, 마감일, 저장(앱을 끄면 사라짐), 알림 |
| 입력 | 목표 제목(글자), 목표 줄 누르기 |
| 출력 | 목표 목록, 각 목표의 "진행 중/완료"와 체크 표시, "완료 n / 전체 m" |
| 예외 | 빈 값이나 공백만 입력하면 추가하지 않고 오류 표시 |
| UI 제약 | 오류는 입력칸 아래 빨간 글씨, 완료 목표는 취소선 + "완료" 글자로 색 말고도 구분, 체크박스는 줄 전체를 눌러도 동작 |

## 3. 수용조건과 완료 증거

| AC | Given / When / Then | 테스트 | 실행 화면 |
| --- | --- | --- | --- |
| AC1 정상 | Given 목록이 비어 있을 때 / When "Flutter 위젯 복습"을 입력하고 추가를 누르면 / Then 목록에 "진행 중"으로 보이고 "완료 0 / 전체 1" | `test/goal_test.dart` AC1 | 미실행 |
| AC2 빈 값 | Given 입력칸이 비어 있을 때 / When 추가를 누르면 / Then "목표를 입력하세요"가 보이고 목록은 비어 있다 | `test/goal_test.dart` AC2 | 미실행 |
| AC3 상태 변경 | Given 미완료 목표가 하나 있을 때 / When 그 목표를 누르면 / Then "완료"로 바뀌고 "완료 1 / 전체 1", 다시 누르면 "진행 중" | `test/goal_test.dart` AC3 | 미실행 |

판정: AC1~AC3 자동 테스트는 **통과**했습니다. 에뮬레이터에서 직접 눌러 보는 실행 화면은 **미실행**입니다 (앱 설치·실행까지만 확인).

## 4. 구현과 Git 기록

- 저장소: https://github.com/Hong132-0/Break-Budget-Book
- commit: [df2eefb](https://github.com/Hong132-0/Break-Budget-Book/commit/df2eefb) `feat: implement StudyGoal 추가·완료 전환 acceptance criteria` (2026-12-09, 검사 결과·Android 폴더). 앱 코드 자체는 [66ed451](https://github.com/Hong132-0/Break-Budget-Book/commit/66ed451)에서 추가
- `flutter test`: AC1~AC3 테스트 3개 모두 통과 (원문: [evidence/test.txt](evidence/test.txt))
- `flutter analyze`: 코드 문제 없음, `No issues found!` (원문: [evidence/analyze.txt](evidence/analyze.txt))
  - 프로젝트 폴더에서 바로 실행하면 경로(`과제/03주차`)의 한글 때문에 분석 도구가 코드를 검사하기 전에 `FormatException`으로 종료됩니다(exit code 255). 그래서 같은 폴더에서 `dart analyze`를 실행한 결과와, 같은 파일을 한글이 없는 경로에 복사해 `flutter analyze`를 실행한 결과를 함께 남겼습니다.
- Android 빌드: 2주차에서 같은 이유(경로의 한글)로 Gradle이 빌드를 막아서, 이 프로젝트도 빌드 전에 `android/gradle.properties`에 `android.overridePathCheck=true`를 넣었습니다 (2주차 기록 참고). 그 뒤 `flutter build apk --debug`가 성공했고 에뮬레이터에 설치했습니다.
- `flutter create`가 만든 기본 테스트 `test/widget_test.dart`(카운터 앱용, 없는 `MyApp`을 불러서 컴파일 안 됨)는 지웠습니다.
