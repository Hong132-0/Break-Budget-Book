import 'package:cloud_firestore/cloud_firestore.dart';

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
    required this.id,
    required this.amount,
    required this.category,
    required this.date,
    required this.createdAt,
    this.memo = '',
  });

  /// 지출마다 다른 고유 번호. 수정·삭제할 때 "어떤 지출인지" 찾는 데 쓴다.
  final String id;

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

  /// 쉼표를 찍은 금액 글자. 예: 12000 → "12,000원"
  String get amountText => formatWon(amount);

  /// Firestore에 저장할 모양으로 바꾼다. (id는 문서 이름으로 쓰므로 안에 넣지 않는다)
  Map<String, dynamic> toMap() => {
        'amount': amount,
        'category': category.name, // 예: ExpenseCategory.food → "food"
        'date': Timestamp.fromDate(date), // Timestamp: Firestore의 날짜·시각 형식
        'memo': memo,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  /// Firestore 문서(이름 [id], 내용 [map])를 Expense로 바꾼다.
  factory Expense.fromMap(String id, Map<String, dynamic> map) => Expense(
        id: id,
        amount: map['amount'] as int,
        category: ExpenseCategory.values.byName(map['category'] as String),
        date: (map['date'] as Timestamp).toDate(),
        memo: map['memo'] as String? ?? '',
        createdAt: (map['createdAt'] as Timestamp).toDate(),
      );
}

/// 숫자에 세 자리마다 쉼표를 찍고 "원"을 붙인다. 예: 1234567 → "1,234,567원"
String formatWon(int amount) => '${withComma(amount)}원';

/// 숫자에 세 자리마다 쉼표를 찍는다. 예: 1234567 → "1,234,567"
String withComma(int number) => number.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );
