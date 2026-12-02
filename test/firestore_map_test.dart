import 'package:flutter_test/flutter_test.dart';

import 'package:break_budget/models/conversion.dart';
import 'package:break_budget/models/conversion_unit.dart';
import 'package:break_budget/models/expense.dart';
import 'package:break_budget/models/hobby.dart';
import 'package:break_budget/services/expense_service.dart';
import 'package:break_budget/services/settings_service.dart';

/// Firestore 저장 모양(Map)으로 바꿨다가 되돌려도 내용이 그대로인지 확인한다.
/// 진짜 Firestore에는 연결하지 않는다.
void main() {
  test('지출: Firestore 모양으로 바꿨다 되돌려도 같다', () {
    final expense = Expense(
      id: 'abc',
      amount: 12000,
      category: ExpenseCategory.delivery,
      date: DateTime(2026, 12, 2),
      memo: '치킨',
      createdAt: DateTime(2026, 12, 2, 19, 30),
    );

    final map = expense.toMap();
    expect(map['category'], 'delivery'); // 카테고리는 영어 이름 글자로 저장

    final back = Expense.fromMap('abc', map);
    expect(back.id, 'abc');
    expect(back.amount, 12000);
    expect(back.category, ExpenseCategory.delivery);
    expect(back.date, DateTime(2026, 12, 2));
    expect(back.memo, '치킨');
    expect(back.createdAt, DateTime(2026, 12, 2, 19, 30));
  });

  test('환산 단위: Firestore 모양으로 바꿨다 되돌려도 같다', () {
    final unit = ConversionUnit.recommendedFor(Hobby.exercise, price: 80000)!;

    final map = unit.toMap();
    expect(map, {
      'name': '헬스장',
      'counter': '달',
      'price': 80000,
      'quantity': 1, // 생활 단위는 1개 가격
      'hobby': 'exercise',
      'isGameCurrency': false,
    });

    expect(unit.id, 'exercise'); // 설문 단위의 id = 취미 이름 (문서 이름으로 쓰고, 안에는 안 넣음)

    final back = ConversionUnit.fromMap('exercise', map);
    expect(back.id, 'exercise');
    expect(back.label, '헬스장 1달 80,000원');
    expect(back.hobby, Hobby.exercise);

    // 취미와 연결 안 된 단위(F7에서 직접 추가)는 hobby가 null
    final custom = ConversionUnit.fromMap('1764000000000000', {
      'name': '커피',
      'counter': '잔',
      'price': 4500,
      'hobby': null,
    });
    expect(custom.id, '1764000000000000');
    expect(custom.hobby, isNull);
    expect(custom.isGameCurrency, isFalse);
    expect(custom.quantity, 1); // F8 전에 저장돼서 quantity 칸이 없으면 1

    // 게임 재화(F8): 10,000원에 1,380개
    const rp = ConversionUnit(
      id: 'rp',
      name: '롤 RP',
      counter: '개',
      price: 10000,
      quantity: 1380,
      isGameCurrency: true,
    );
    final rpBack = ConversionUnit.fromMap('rp', rp.toMap());
    expect(rpBack.quantity, 1380);
    expect(rpBack.isGameCurrency, isTrue);
    expect(rpBack.label, '롤 RP 1,380개 10,000원');
  });

  test('로그아웃(연결 끊기)하면 지출과 설정이 처음 상태로 돌아간다', () {
    expenseService.add(
      Expense(
        id: 'x',
        amount: 5000,
        category: ExpenseCategory.food,
        date: DateTime(2026, 12, 2),
        createdAt: DateTime(2026, 12, 2),
      ),
    );
    settingsService.saveSurvey(
      hourlyWage: 12000,
      hobbies: {Hobby.delivery},
      prices: {},
    );
    settingsService.gameMonthlyLimit = 50000;

    expenseService.disconnect();
    settingsService.disconnect();

    expect(expenseService.expenses, isEmpty);
    expect(settingsService.hourlyWage, defaultHourlyWage);
    expect(settingsService.gameMonthlyLimit, isNull);
    expect(settingsService.hobbies, isEmpty);
    expect(settingsService.units, isEmpty);
  });
}
