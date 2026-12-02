/// 가입 설문(F2)에서 고르는 "좋아하는 것" 6가지와, 각각에 추천하는 환산 단위 정보.
/// PRD v0.4 "가입 설문 (F2)" 표를 그대로 옮긴 것이다.
enum Hobby {
  // 게임: 추천 단위 없음 (게임 재화 환율은 F8에서 사용자가 입력)
  game('게임'),
  // 운동: 설문에서 헬스장 한 달 가격을 따로 물어본다. 환산은 일로 ("헬스장 5일 치")
  exercise(
    '운동(헬스)',
    unitName: '헬스장',
    counter: '달',
    priceQuestion: '헬스장 한 달 가격 (PT 포함)',
    display: UnitDisplay.days,
  ),
  // 맛집·배달: 가격이 정해져 있어서 따로 묻지 않는다
  foodie('맛집', unitName: '국밥', counter: '그릇', fixedPrice: 10000),
  delivery('배달 음식', unitName: '배달', counter: '번', fixedPrice: 15000),
  // 옷·친구 만나기: 한 달에 대략 얼마 쓰는지 따로 물어본다. 환산은 비율로 ("한 달 예산의 50%")
  clothes(
    '옷',
    unitName: '옷',
    counter: '달',
    priceQuestion: '옷에 한 달 동안 쓰는 돈 (대략)',
    display: UnitDisplay.percent,
  ),
  friends(
    '친구 만나기',
    unitName: '친구 만나기',
    counter: '달',
    priceQuestion: '친구 만날 때 한 달 동안 쓰는 돈 (대략)',
    display: UnitDisplay.percent,
  );

  const Hobby(
    this.label, {
    this.unitName,
    this.counter = '',
    this.fixedPrice,
    this.priceQuestion,
    this.display = UnitDisplay.count,
  });

  /// 설문 칩에 보여줄 이름
  final String label;

  /// 추천 단위 이름 (예: "배달"). 추천 단위가 없으면 null.
  final String? unitName;

  /// 단위를 세는 말 (예: "번" → "배달 1번")
  final String counter;

  /// 정해진 단위 가격(원). 설문에서 가격을 물어보는 취미는 null.
  final int? fixedPrice;

  /// 설문에서 가격을 따로 물어볼 때의 질문. 안 물어보면 null.
  final String? priceQuestion;

  /// 즉시 환산 카드(F4)에서 환산값을 보여주는 방식
  final UnitDisplay display;
}

/// 환산값을 보여주는 방식 (PRD "가치환산 규칙")
enum UnitDisplay {
  /// 개수: "배달 3.3번", "국밥 5그릇"
  count,

  /// 일(30일 기준): "헬스장 5일 치"
  days,

  /// 한 달 금액 대비 비율: "옷 한 달 예산의 50%"
  percent,
}
