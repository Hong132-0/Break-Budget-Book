import 'package:break_budget/models/expense.dart';
import 'package:break_budget/models/hobby.dart';

/// 환산 단위 하나 (예: "배달 1번 15,000원").
/// Firestore의 users/{uid}/units 문서 하나와 같은 모양이다.
class ConversionUnit {
  const ConversionUnit({
    required this.name,
    required this.counter,
    required this.price,
    this.hobby,
    this.isGameCurrency = false,
  });

  /// 단위 이름 (예: "배달")
  final String name;

  /// 단위를 세는 말 (예: "번")
  final String counter;

  /// 단위 1개의 가격 (원)
  final int price;

  /// 이 단위를 추천하게 만든 취미. 사용자가 직접 추가한 단위(F7)는 null.
  final Hobby? hobby;

  /// 게임 재화 단위인지 (F8)
  final bool isGameCurrency;

  /// 화면에 보여줄 글자. 예: "배달 1번 15,000원"
  String get label => '$name 1$counter ${formatWon(price)}';

  /// [hobby]를 고른 사람에게 추천할 단위. 추천할 단위가 없으면 null.
  /// [price]는 설문에서 따로 물어본 가격 (운동·옷·친구 만나기만 쓴다).
  static ConversionUnit? recommendedFor(Hobby hobby, {int? price}) {
    final name = hobby.unitName;
    final unitPrice = hobby.fixedPrice ?? price; // 정해진 가격이 있으면 그걸, 없으면 입력한 가격
    if (name == null || unitPrice == null) return null;

    return ConversionUnit(
      name: name,
      counter: hobby.counter,
      price: unitPrice,
      hobby: hobby,
    );
  }
}
