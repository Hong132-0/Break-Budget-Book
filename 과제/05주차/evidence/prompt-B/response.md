"모두 지우기" 버튼과 AC-A·AC-B 테스트를 추가했습니다. 다만 **`flutter analyze`와 `flutter test`는 아직 못 돌렸습니다.** 이 세션에서는 flutter 명령에 승인이 필요해서 실행되지 않았어요. 그래서 조건을 지켰는지는 코드를 직접 읽어서만 확인했습니다.

## 바꾼 내용

**`lib/main.dart`**
- `_clearAll()` 함수를 추가했습니다. `setState` 안에서 `_successDays.clear()` 한 줄만 실행합니다. 새 상태 변수는 만들지 않았고, 성공 일수·진행률·안내 문구는 지금처럼 화면을 다시 그릴 때 계산됩니다.
- 요일 칩 아래에 "모두 지우기" 버튼(`OutlinedButton`, 테스트용 이름표 `Key('clearAll')`)을 넣었습니다.
- `onPressed: _successDays.isEmpty ? null : _clearAll` 로 했습니다. 고른 요일이 없으면 `null`이 들어가 버튼을 누를 수 없습니다. 따로 상태를 저장하지 않고 원본에서 바로 판단합니다.

**`test/state_test.dart`**
- **AC-A**: 월·화를 누르고 "2일 성공"이 뜨는지 먼저 봅니다. 그다음 "모두 지우기"를 누르면 "아직 성공한 날이 없어요"와 0%가 보이는지 확인합니다.
- **AC-B**: 처음 화면에서 버튼이 비활성화(`enabled == false`)되어 있는지 확인합니다.
- 기존 AC1~AC3은 건드리지 않았습니다.

## 조건 확인

| 조건 | 결과 |
|---|---|
| 새 상태 변수 없음, `_successDays`만 비움 | 지킴 |
| 외부 패키지 추가 없음 | 지킴 (`pubspec.yaml` 그대로) |
| 비어 있으면 버튼 비활성화 | 지킴 (`onPressed: null`) |
| `flutter analyze` 0건 | **실행 못 함** |
| `flutter test` 5개 통과 | **실행 못 함** |

## 확인 부탁드려요
프로젝트 폴더에서 아래 두 줄을 실행해 주세요. 오류가 나면 내용을 붙여 주시면 바로 고치겠습니다.
```
flutter analyze
flutter test
```

참고로 CONTEXT_PACKET에 나온 README는 이 저장소에 없습니다. 같은 상태 계약이 `lib/main.dart:20-24` 주석에 적혀 있어서 그걸 따랐습니다. 커밋은 하지 않았습니다.
