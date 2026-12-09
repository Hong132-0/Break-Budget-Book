# 2주차 과제 — 첫 Flutter 실행 증거 묶음

- 학번·이름: 2023136101 홍준화
- 과제 안내: [과제안내.md](과제안내.md)
- 프로젝트: [week2_first_app/](week2_first_app/)
- 상태: **완료** (2026-12-09 실행·캡처. 첫 실행 실패 → 원인 확인 → 재실행 성공 기록 포함)

## 1. 개발환경 체크리스트

| 명령 | 결과 | 근거 |
| --- | --- | --- |
| `git --version` | `git version 2.56.1.windows.1` | [evidence/1-env.txt](evidence/1-env.txt) |
| `flutter --version` | `Flutter 3.47.5 • channel stable`, `Dart 3.13.4` | [evidence/1-env.txt](evidence/1-env.txt) |
| `flutter doctor -v` | 7개 항목 모두 `[√]`, `No issues found!`. Android toolchain: Android SDK 37.0.0, 에뮬레이터 37.1.11.0, Android 라이선스 모두 동의됨 | [evidence/2-doctor.txt](evidence/2-doctor.txt) |
| `flutter devices` | 4개 연결. 사용한 실행 대상은 `emulator-5554` (sdk gphone16k x86 64, Android 17 API 37, AVD 이름 Pixel_8) | [evidence/3-devices.txt](evidence/3-devices.txt) |

- 증거는 캡처 대신 명령과 결과 원문을 텍스트 파일로 남겼습니다. 개인 경로(`C:\Users\…`)는 `~`로 가렸습니다.

doctor 경고 판단: 경고 없음(`No issues found!`). 에뮬레이터가 켜지는 중에 처음 실행했을 때는 `! Device emulator-5554 is offline.` 한 줄이 보였습니다([evidence/2-doctor-booting.txt](evidence/2-doctor-booting.txt)). 오늘 쓸 Android 실행 대상에 관한 줄이라, 부팅이 끝난 뒤 다시 실행해 `emulator-5554`가 연결된 것을 확인했습니다.

## 2. 첫 앱 실행

- 바꾼 문구: "안녕하세요, 홍준화입니다! / 첫 Flutter 앱 실행 성공" ([lib/main.dart](week2_first_app/lib/main.dart))
- 실행 명령: `flutter run -d emulator-5554 -P kotlin.compiler.execution.strategy=in-process` (`week2_first_app` 폴더에서)
  - `-P …in-process`는 이 PC에서 Android 빌드가 Kotlin 데몬에서 멈춘 적이 있어 붙인 옵션입니다.
- device: `emulator-5554` (sdk gphone16k x86 64, Android 17 API 37)
- 실행 시각: 2026-12-09 13:22:48 실행 시작 → 13:25:24 앱이 화면 맨 앞에 뜬 것 확인 → 13:25:52 캡처
- 화면: [evidence/4-app.png](evidence/4-app.png) — 제목 "2주차 첫 Flutter 앱", 가운데 "안녕하세요, 홍준화입니다! / 첫 Flutter 앱 실행 성공"
- 첫 시도는 실패했습니다 (13:19:44, [evidence/5-run-1-fail.txt](evidence/5-run-1-fail.txt)): Gradle이 `Your project path contains non-ASCII characters`로 빌드를 막았습니다. 오류 안내대로 `android/gradle.properties`에 `android.overridePathCheck=true`를 넣고 같은 명령으로 다시 실행해 성공했습니다 ([evidence/5-run-2-success.txt](evidence/5-run-2-success.txt)).
- `flutter test`: 1개 통과 ([evidence/test.txt](evidence/test.txt)), `flutter analyze`: 코드 문제 없음 ([evidence/analyze.txt](evidence/analyze.txt), 경로의 한글 때문에 폴더에서 바로 실행하면 분석 도구가 종료되어 우회한 과정 포함)

## 3. GitHub 저장소와 commit

- 저장소: https://github.com/Hong132-0/Break-Budget-Book
- commit: [b367fc1](https://github.com/Hong132-0/Break-Budget-Book/commit/b367fc1) `chore: verify first Flutter run` (2026-12-09, 위 실행 기록·화면과 같은 코드). 앱 코드 자체는 [66ed451](https://github.com/Hong132-0/Break-Budget-Book/commit/66ed451)에서 추가

## 4. 학습기록

| 항목 | 작성 내용 |
| --- | --- |
| 목표 | Android 에뮬레이터에서 문구를 바꾼 Flutter 앱을 실행한다. |
| 관찰 | doctor는 `No issues found!`였지만 첫 `flutter run`이 Gradle 단계에서 `Your project path contains non-ASCII characters` 오류로 76초 만에 실패했습니다. `flutter analyze`도 이 폴더에서는 `FormatException`으로 바로 종료됐습니다. |
| 원인 | 프로젝트가 `과제/02주차`처럼 한글이 들어간 경로에 있어서, Android 빌드 도구(Gradle)가 경로 검사에서 빌드를 막았습니다. 코드나 SDK 설치 문제는 아니었습니다. |
| 행동 | 오류 안내대로 `android/gradle.properties`에 `android.overridePathCheck=true`를 넣고 같은 `flutter run -d emulator-5554` 명령으로 다시 실행했습니다. analyze는 `dart analyze`와, 한글 없는 경로로 복사한 파일로 다시 확인했습니다. |
| 결과 | 두 번째 실행에서 빌드(109.8초)·설치가 끝나고 바꾼 문구가 에뮬레이터에 보였습니다. 설치 중 `aapt`가 한글 경로의 APK를 못 여는 경고가 나왔지만 Flutter가 원본 AndroidManifest로 대신 처리했습니다. |
| 다음 | 3주차 전에 한글 경로에서 다른 빌드 문제(예: 릴리스 빌드, 실제 폰 설치)가 생기는지 확인하겠습니다. |
