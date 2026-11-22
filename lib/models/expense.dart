/// 지출 카테고리 6가지 (PRD F3).
enum ExpenseCategory {
  food('식비'),
  delivery('배달'),
  clothes('옷'),
  game('게임 과금'),
  transport('교통'),
  hobby('취미');

  const ExpenseCategory(this.label);

  /// 화면에 보여줄 한국어 이름
  final String label;
}

/// 지출 한 건의 데이터. Firestore의 users/{uid}/expenses 문서 하나와 같은 모양이다.
class Expense {
  const Expense({
    required this.amount,
    required this.category,
    required this.date,
    required this.createdAt,
    this.memo = '',
  });

  /// 금액 (원)
  final int amount;

  /// 카테고리
  final ExpenseCategory category;

  /// 돈을 쓴 날
  final DateTime date;

  /// 메모 (안 쓰면 빈 글자)
  final String memo;

  /// 앱에 입력한 시각
  final DateTime createdAt;

  /// 세 자리마다 쉼표를 찍은 금액 글자. 예: 12000 → "12,000원"
  String get amountText {
    final withComma = amount.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );
    return '$withComma원';
  }
}
