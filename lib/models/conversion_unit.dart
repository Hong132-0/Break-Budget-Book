import 'package:break_budget/models/expense.dart';
import 'package:break_budget/models/hobby.dart';

/// 환산 단위 하나 (예: "배달 1번 15,000원", 게임 재화 "롤 RP 1,380개 10,000원").
/// Firestore의 users/{uid}/units 문서 하나와 같은 모양이다.
class ConversionUnit {
  const ConversionUnit({
    required this.id,
    required this.name,
    required this.counter,
    required this.price,
    this.quantity = 1,
    this.hobby,
    this.isGameCurrency = false,
  });

  /// 단위마다 다른 이름표 = Firestore 문서 이름. 가격 수정·삭제할 때 "어떤 단위인지" 찾는 데 쓴다.
  /// 설문에서 추천된 단위는 취미 이름(예: "delivery"), 직접 추가한 단위는 추가한 시각.
  final String id;

  /// 단위 이름 (예: "배달")
  final String name;

  /// 단위를 세는 말 (예: "번")
  final String counter;

  /// [quantity]개의 가격 (원). 생활 단위는 1개의 가격이다.
  final int price;

  /// [price]원에 몇 개인지. 생활 단위는 1, 게임 재화는 묶음 개수 (F8).
  /// 예: 롤 RP 10,000원에 1,380개 → price 10000, quantity 1380
  final int quantity;

  /// 이 단위를 추천하게 만든 취미. 사용자가 직접 추가한 단위(F7)는 null.
  final Hobby? hobby;

  /// 게임 재화 단위인지 (F8)
  final bool isGameCurrency;

  /// 화면에 보여줄 글자. 예: "배달 1번 15,000원", "롤 RP 1,380개 10,000원"
  String get label =>
      '$name ${withComma(quantity)}$counter ${formatWon(price)}';

  /// 환산값을 보여주는 방식. 취미와 연결 안 된 단위(F7에서 직접 추가)는 개수로.
  UnitDisplay get display => hobby?.display ?? UnitDisplay.count;

  /// 가격(과 개수)만 바꾼 새 단위 (F7 가격 수정, F8 환율 수정).
  /// 이름·세는 말·취미 연결은 그대로. [newQuantity]를 안 주면 개수도 그대로.
  ConversionUnit withPrice(int newPrice, {int? newQuantity}) => ConversionUnit(
    id: id,
    name: name,
    counter: counter,
    price: newPrice,
    quantity: newQuantity ?? quantity,
    hobby: hobby,
    isGameCurrency: isGameCurrency,
  );

  /// Firestore에 저장할 모양으로 바꾼다. (id는 문서 이름으로 쓰므로 안에 넣지 않는다)
  Map<String, dynamic> toMap() => {
    'name': name,
    'counter': counter,
    'price': price,
    'quantity': quantity,
    'hobby': hobby?.name, // 예: Hobby.delivery → "delivery", 없으면 null
    'isGameCurrency': isGameCurrency,
  };

  /// Firestore 문서(이름 [id], 내용 [map])를 ConversionUnit으로 바꾼다.
  factory ConversionUnit.fromMap(String id, Map<String, dynamic> map) {
    final hobbyName = map['hobby'] as String?;
    return ConversionUnit(
      id: id,
      name: map['name'] as String,
      counter: map['counter'] as String? ?? '',
      price: map['price'] as int,
      quantity: map['quantity'] as int? ?? 1, // F8 전에 저장된 단위는 칸이 없으니 1
      hobby: hobbyName == null ? null : Hobby.values.byName(hobbyName),
      isGameCurrency: map['isGameCurrency'] as bool? ?? false,
    );
  }

  /// [hobby]를 고른 사람에게 추천할 단위. 추천할 단위가 없으면 null.
  /// [price]는 설문에서 따로 물어본 가격 (운동·옷·친구 만나기만 쓴다).
  static ConversionUnit? recommendedFor(Hobby hobby, {int? price}) {
    final name = hobby.unitName;
    final unitPrice = hobby.fixedPrice ?? price; // 정해진 가격이 있으면 그걸, 없으면 입력한 가격
    if (name == null || unitPrice == null) return null;

    return ConversionUnit(
      id: hobby.name, // 취미마다 추천 단위는 하나라서 취미 이름을 id로 쓴다
      name: name,
      counter: hobby.counter,
      price: unitPrice,
      hobby: hobby,
    );
  }
}
