import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:break_budget/models/app_theme.dart';
import 'package:break_budget/models/conversion.dart';
import 'package:break_budget/models/conversion_unit.dart';
import 'package:break_budget/models/hobby.dart';

/// 사용자 설정(알바 시급, 고른 취미, 환산 단위, 게임 과금 월 한도, 테마 색·화면 모드)을 보관하는 저장소.
/// 로그인하면 Firestore의 users/{uid} 문서와 그 아래 units와 연결돼서, 앱을 꺼도 남는다.
/// 연결 전(로그아웃 상태, 테스트)에는 메모리에만 저장한다.
/// 처음 값은 가입 설문(F2)에서 정하고, 바꾸는 화면은 설정 탭(F7 시급·단위, F9 한도)에서 만든다.
class SettingsService extends ChangeNotifier {
  int _hourlyWage = defaultHourlyWage;
  int? _gameMonthlyLimit; // null = 아직 안 정함
  List<Hobby> _hobbies = [];
  List<ConversionUnit> _units = [];
  AppThemeColor _themeColor = AppThemeColor.deepPurple; // 기본 테마 색
  ThemeMode _themeMode = ThemeMode.light; // 기본 화면 모드: 밝게

  // Firestore 연결 정보. _userDoc이 null이면 연결 안 됨 → 메모리에만 저장.
  DocumentReference<Map<String, dynamic>>? _userDoc;
  String _email = '';
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _userSubscription;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _unitsSubscription;

  // 연결한 뒤 Firestore에서 첫 값이 도착했는지 (설정 문서, 단위 목록 따로)
  bool _userLoaded = false;
  bool _unitsLoaded = false;

  /// 불러오는 중인지: 연결은 했는데 설정 문서나 단위 목록이 아직 안 온 상태.
  /// 연결 전(로그아웃, 테스트)에는 항상 false.
  bool get isLoading => _userDoc != null && !(_userLoaded && _unitsLoaded);

  /// 알바 시급 (원)
  int get hourlyWage => _hourlyWage;
  set hourlyWage(int value) {
    _hourlyWage = value;
    notifyListeners(); // 홈처럼 이 값을 쓰는 화면에 "바뀌었어" 알리기
    _saveToUserDoc({'hourlyWage': value});
  }

  /// 게임 과금 월 한도 (원). null이면 아직 안 정한 것.
  int? get gameMonthlyLimit => _gameMonthlyLimit;
  set gameMonthlyLimit(int? value) {
    _gameMonthlyLimit = value;
    notifyListeners();
    _saveToUserDoc({'gameMonthlyLimit': value});
  }

  /// 테마 색 (설정 > 화면). 바꾸면 앱 전체 색이 바로 바뀐다 (main.dart가 듣고 있다).
  AppThemeColor get themeColor => _themeColor;
  set themeColor(AppThemeColor value) {
    _themeColor = value;
    notifyListeners();
    _saveToUserDoc({'themeColor': value.name}); // 예: "deepPurple"
  }

  /// 화면 모드: 밝게 / 어둡게 / 시스템 설정 따르기
  ThemeMode get themeMode => _themeMode;
  set themeMode(ThemeMode value) {
    _themeMode = value;
    notifyListeners();
    _saveToUserDoc({'themeMode': value.name}); // 예: "dark"
  }

  /// 가입 설문에서 고른 취미 (읽기 전용)
  List<Hobby> get hobbies => List.unmodifiable(_hobbies);

  /// 환산에 쓸 단위 전체 (읽기 전용). 알바 시간은 시급으로 따로 계산하므로 여기 없다.
  List<ConversionUnit> get units => List.unmodifiable(_units);

  /// 생활 단위만 (배달·국밥·헬스장·직접 추가한 단위 등). 즉시 환산 카드의 메인.
  List<ConversionUnit> get lifeUnits =>
      _units.where((u) => !u.isGameCurrency).toList();

  /// 게임 재화만 (F8). 즉시 환산 카드의 보조.
  List<ConversionUnit> get gameCurrencies =>
      _units.where((u) => u.isGameCurrency).toList();

  /// 로그인한 사람의 문서 [userDoc]와 연결한다. [email]은 설문 저장 때 문서에 같이 적는다.
  /// Firestore 내용이 바뀔 때마다 메모리 값을 새로 채운다.
  void connect(
    DocumentReference<Map<String, dynamic>> userDoc, {
    required String email,
  }) {
    disconnect(); // 혹시 이전 연결이 남아 있으면 먼저 끊기
    _userDoc = userDoc;
    _email = email;
    _userLoaded = false; // 둘 다 도착할 때까지 "불러오는 중"
    _unitsLoaded = false;
    notifyListeners();

    // 1) users/{uid} 문서: 시급, 한도, 취미, 테마
    _userSubscription = userDoc.snapshots().listen(
      (snapshot) {
        // 문서가 아직 없으면(설문 전) 빈 내용 → 모두 기본값
        final data = snapshot.data() ?? {};
        _hourlyWage = data['hourlyWage'] as int? ?? defaultHourlyWage;
        _gameMonthlyLimit = data['gameMonthlyLimit'] as int?;
        // asNameMap(): {"deepPurple": AppThemeColor.deepPurple, …} — 이름으로 값을 찾는다
        _themeColor =
            AppThemeColor.values.asNameMap()[data['themeColor']] ??
            AppThemeColor.deepPurple;
        _themeMode =
            ThemeMode.values.asNameMap()[data['themeMode']] ?? ThemeMode.light;
        final names = data['hobbies'] as List<dynamic>? ?? [];
        _hobbies = [
          for (final name in names) Hobby.values.byName(name as String),
        ];
        _userLoaded = true;
        notifyListeners();
      },
      onError: (Object e) {
        debugPrint('설정 불러오기 실패: $e');
        _userLoaded = true; // 실패해도 로딩 표시가 계속 돌지는 않게
        notifyListeners();
      },
    );

    // 2) users/{uid}/units: 환산 단위 목록
    _unitsSubscription = userDoc
        .collection('units')
        .snapshots()
        .listen(
          (snapshot) {
            _units = [
              for (final doc in snapshot.docs)
                ConversionUnit.fromMap(doc.id, doc.data()),
            ];
            _units.sort(_unitOrder);
            _unitsLoaded = true;
            notifyListeners();
          },
          onError: (Object e) {
            debugPrint('환산 단위 불러오기 실패: $e');
            _unitsLoaded = true;
            notifyListeners();
          },
        );
  }

  /// 연결을 끊고 모든 값을 처음 상태로 되돌린다 (로그아웃할 때).
  void disconnect() {
    _userSubscription?.cancel();
    _unitsSubscription?.cancel();
    _userSubscription = null;
    _unitsSubscription = null;
    _userDoc = null;
    _email = '';
    _hourlyWage = defaultHourlyWage;
    _gameMonthlyLimit = null;
    _themeColor = AppThemeColor.deepPurple; // 로그인 화면은 항상 기본 색·밝은 화면
    _themeMode = ThemeMode.light;
    _hobbies = [];
    _units = [];
    notifyListeners();
  }

  /// 가입 설문(F2) 결과를 한 번에 저장한다.
  /// [prices]는 설문에서 따로 물어본 가격 (운동·옷·친구 만나기).
  void saveSurvey({
    required int hourlyWage,
    required Set<Hobby> hobbies,
    Map<Hobby, int> prices = const {},
  }) {
    _hourlyWage = hourlyWage;
    // 고른 순서와 상관없이 항상 설문 칩 순서대로 저장한다.
    _hobbies = Hobby.values.where(hobbies.contains).toList();
    // 고른 취미마다 추천 단위를 만든다.
    _units = [];
    for (final hobby in _hobbies) {
      final unit = ConversionUnit.recommendedFor(hobby, price: prices[hobby]);
      if (unit != null) _units.add(unit); // 추천 단위가 없는 취미(게임)는 건너뛴다
    }
    notifyListeners();

    // 연결돼 있으면 Firestore에도 저장. batch: 여러 개를 "한 번에 다 되거나, 다 안 되거나"로 묶어 저장.
    final userDoc = _userDoc;
    if (userDoc == null) return;
    final batch = userDoc.firestore.batch();
    batch.set(
      userDoc,
      {
        'email': _email,
        'hourlyWage': _hourlyWage,
        'hobbies': [for (final hobby in _hobbies) hobby.name],
        'createdAt': FieldValue.serverTimestamp(), // 가입일 = 서버가 받은 시각
      },
      SetOptions(merge: true), // merge: 문서에 다른 칸(한도 등)이 있으면 지우지 않고 남긴다
    );
    for (final unit in _units) {
      batch.set(
        userDoc.collection('units').doc(unit.id),
        unit.toMap(),
      ); // 문서 이름 = 단위 id
    }
    batch.commit().catchError(_logError);
  }

  /// 단위를 하나 추가한다. 직접 추가한 단위는 취미와 연결되지 않아 개수로 보여준다.
  /// - 생활 단위(F7): 커피 / 잔 / 4,500원
  /// - 게임 재화(F8): 롤 RP / 개 / 10,000원 / 1,380개 / isGameCurrency: true
  void addUnit({
    required String name,
    required String counter,
    required int price,
    int quantity = 1,
    bool isGameCurrency = false,
  }) {
    final unit = ConversionUnit(
      // id = 추가한 시각. 시각 순서 = 이름 순서라서, 추가한 순서대로 줄 세울 수 있다.
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name,
      counter: counter,
      price: price,
      quantity: quantity,
      isGameCurrency: isGameCurrency,
    );
    _units = [..._units, unit]; // 맨 뒤에 붙인다
    notifyListeners();
    _unitsCollection?.doc(unit.id).set(unit.toMap()).catchError(_logError);
  }

  /// id가 [id]인 단위의 가격(과 개수)만 바꾼다 (F7 가격 수정, F8 환율 수정).
  void updateUnitPrice(String id, int price, {int? quantity}) {
    final index = _units.indexWhere((u) => u.id == id);
    if (index == -1) return; // 못 찾으면 아무것도 안 함
    final updated = _units[index].withPrice(price, newQuantity: quantity);
    _units = [..._units]..[index] = updated;
    notifyListeners();
    _unitsCollection?.doc(id).set(updated.toMap()).catchError(_logError);
  }

  /// id가 [id]인 단위를 삭제한다 (F7).
  void removeUnit(String id) {
    _units = _units.where((u) => u.id != id).toList();
    notifyListeners();
    _unitsCollection?.doc(id).delete().catchError(_logError);
  }

  /// Firestore의 단위 목록 위치. 연결 안 됐으면 null → 메모리에만 저장.
  CollectionReference<Map<String, dynamic>>? get _unitsCollection =>
      _userDoc?.collection('units');

  /// 단위 줄 세우기 규칙 (Firestore는 순서를 기억하지 않아서 직접 정한다):
  /// 설문 단위가 설문 칩 순서대로 먼저, 직접 추가한 단위(취미 없음)는 맨 뒤에 추가한 순서대로.
  static int _unitOrder(ConversionUnit a, ConversionUnit b) {
    final byHobby = (a.hobby?.index ?? 99).compareTo(b.hobby?.index ?? 99);
    return byHobby != 0 ? byHobby : a.id.compareTo(b.id);
  }

  /// users/{uid} 문서의 일부 칸만 바꿔 저장한다 (연결돼 있을 때만).
  void _saveToUserDoc(Map<String, dynamic> fields) {
    _userDoc?.set(fields, SetOptions(merge: true)).catchError(_logError);
  }

  /// Firestore 저장이 실패하면(예: 보안 규칙에 막힘) 디버그 창에 이유를 적는다.
  void _logError(Object e) => debugPrint('설정 저장 실패: $e');
}

/// 앱 전체가 같이 쓰는 설정 저장소 하나
final settingsService = SettingsService();
