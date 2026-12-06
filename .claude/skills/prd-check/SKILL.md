---
name: prd-check
description: PRD의 요구 한 문장을 안드로이드 에뮬레이터에서 준비-실행-검증(AAA) 순서로 수동 검사하고, 단계별 화면 캡처를 근거로 남깁니다. "F9 검사해 줘", "이 기능이 화면에서 PRD대로 되는지 확인해 줘"처럼 실제 화면으로 확인해 달라는 요청에 씁니다.
---

# PRD 요구 수동 검사 (준비-실행-검증)

PRD에 적힌 요구가 실제 화면에서 그대로 되는지, 사용자가 직접 눌러 보며 확인하는 순서입니다.
2026-12-07에 F9(과금 한도 경고)를 검사하면서 실제로 한 순서를 정리했습니다.

## 입력 (검사할 때마다 받는 값. 이 파일에 고정하지 않습니다)

- 검사할 기능 ID와 PRD 문장 (예: F9 "입력 화면 경고 …")
- 화면에 넣을 값 (금액, 카테고리, 날짜 등)
- 근거 사진을 저장할 폴더 (예: `docs/evidence/week13`)

값을 받지 못했으면 지어내지 말고 사용자에게 묻습니다.

## 순서

1. **PRD 문장 찾기.** `docs/prd/CHANGELOG.md` 맨 위 버전의 PRD 파일에서 그 기능의 절을 읽고, 확인할 문장을 그대로 옮깁니다. 해당 문장이 없으면 검사하지 않고 사용자에게 알립니다.
2. **환경 준비.** 아래 "명령 모음"으로 에뮬레이터를 켜고, 시간대가 한국인지 확인하고, 최신 코드로 빌드해 설치합니다. (시간대가 다르면 지출 날짜가 하루 어긋납니다.)
3. **준비(Arrange): 시작 상태 읽기.** 화면에서 시급, 환산 단위, 게임 재화, 한도, 이번 달 합계를 읽어 적습니다. 시작 화면을 1번 근거로 캡처합니다.
4. **기대값을 먼저 계산.** 누르기 **전에** PRD "가치환산 규칙"으로 기대값을 계산해서 사용자에게 보여 줍니다.
   - 알바 시간 = 금액 ÷ 시급 × 60분 (분 단위 반올림)
   - 개수 = 금액 ÷ 가격 × 개수, 일 = 금액 ÷ 한 달 가격 × 30, 비율 = 금액 ÷ 한 달 금액 × 100
   - 소수점은 둘째 자리에서 반올림해 한 자리까지 쓰고, 끝의 .0은 뗍니다
5. **실행(Act): 사용자가 직접 누릅니다.** 한 단계에 행동 하나씩 안내하고, 사용자가 "됐어"라고 하면 그 화면을 캡처합니다. 저장 전 화면을 봐야 하면 "아직 저장은 누르지 마세요"라고 분명히 말합니다.
6. **검증(Assert): 캡처와 기대값 비교.** 캡처를 열어 항목별로 "기대 / 실제"를 비교합니다. 다르면 그 자리에서 멈추고 차이를 보고합니다. 코드를 바로 고치지 않습니다.
7. **정리.** 표(요구 ID·PRD 문장 / 준비 / 실행 / 검증(기대) / 검증(실제) / 판정 / 실행 방법)와 근거 사진, 관찰한 점, 남은 일을 문서로 씁니다.

## 지킬 것

- 기대값은 반드시 실행 전에 적습니다. 실제 화면을 보고 기대값을 맞추지 않습니다.
- 이메일이 보이는 화면(설정 탭의 계정 구역)은 근거 사진으로 쓰지 않습니다. 저장소가 공개입니다.
- 검사를 하면 계정의 데이터가 바뀝니다. 끝난 뒤의 상태를 문서에 적어 다음 검사의 시작 상태를 알 수 있게 합니다.
- 수동으로 확인한 내용을 자동 테스트로 옮길 만하면 어느 테스트가 맞는지 함께 적습니다: 계산만이면 단위 테스트, 한 화면의 누르기와 결과면 위젯 테스트, 여러 화면과 저장을 거치면 통합 테스트입니다.

## 명령 모음 (Windows, PowerShell)

```powershell
$adb = "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe"

# 에뮬레이터 켜기 (스냅샷이 깨져 로고에서 멈추는 일을 피하려고 콜드 부팅)
Start-Process "$env:LOCALAPPDATA\Android\Sdk\emulator\emulator.exe" -ArgumentList '-avd','Pixel_8','-no-snapshot-load'

# 시간대 확인, 한국이 아니면 맞추기
& $adb shell date
& $adb shell settings put global auto_time_zone 0
& $adb shell cmd alarm set-timezone Asia/Seoul

# 최신 코드로 빌드 → 설치 → 실행
flutter build apk --debug --android-project-arg=kotlin.compiler.execution.strategy=in-process
& $adb install -r build\app\outputs\flutter-apk\app-debug.apk
& $adb shell monkey -p com.example.break_budget -c android.intent.category.LAUNCHER 1

# 화면 캡처 (번호-이름.png)
cmd /c "`"$adb`" exec-out screencap -p > docs\evidence\week13\1-home-before.png"
```
