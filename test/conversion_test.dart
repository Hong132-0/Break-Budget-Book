import 'package:flutter_test/flutter_test.dart';

import 'package:break_budget/models/conversion.dart';
import 'package:break_budget/models/conversion_unit.dart';
import 'package:break_budget/models/hobby.dart';

/// 가치환산 규칙(PRD v0.6) 계산 확인. 대부분 PRD의 "50,000원일 때" 예시를 쓴다.
void main() {
  // 설문에서 [hobby]를 골랐을 때 만들어지는 추천 단위
  ConversionUnit unitFor(Hobby hobby, [int? price]) =>
      ConversionUnit.recommendedFor(hobby, price: price)!;

  test('개수 단위: 소수점 한 자리, 끝의 .0은 뗀다', () {
    expect(unitText(50000, unitFor(Hobby.delivery)), '배달 3.3번');
    expect(unitText(50000, unitFor(Hobby.foodie)), '국밥 5그릇');
  });

  test('헬스장은 항상 일로 보여준다 (30일 기준)', () {
    expect(unitText(50000, unitFor(Hobby.exercise, 300000)), '헬스장 5일 치');
    expect(unitText(50000, unitFor(Hobby.exercise, 50000)), '헬스장 30일 치');
    expect(unitText(1000, unitFor(Hobby.exercise, 300000)), '헬스장 0.1일 치');
  });

  test('옷·친구 만나기는 한 달 예산 대비 비율로 보여준다', () {
    expect(unitText(50000, unitFor(Hobby.clothes, 100000)), '옷 한 달 예산의 50%');
    expect(unitText(500, unitFor(Hobby.clothes, 100000)), '옷 한 달 예산의 0.5%');
    expect(
      unitText(150000, unitFor(Hobby.friends, 100000)),
      '친구 만나기 한 달 예산의 150%',
    );
  });

  test('소수점 둘째 자리에서 반올림하고, 큰 수에는 쉼표를 찍는다', () {
    expect(oneDecimalText(500, 15000), '0'); // 0.033… → 0
    expect(oneDecimalText(1000, 15000), '0.1'); // 0.066… → 0.1
    expect(oneDecimalText(1250, 10000), '0.1'); // 0.125 → 0.1
    expect(oneDecimalText(1500, 10000), '0.2'); // 0.15 → 0.2
    expect(oneDecimalText(10000000, 10000), '1,000');
  });

  test('취미와 연결 안 된 단위(F7에서 직접 추가)는 개수로 보여준다', () {
    const coffee = ConversionUnit(
      id: 'coffee',
      name: '커피',
      counter: '잔',
      price: 4500,
    );
    expect(unitText(10000, coffee), '커피 2.2잔');
  });

  test('게임 재화는 묶음 환율로 계산한다 (F8: 10,000원 = 1,380개)', () {
    const rp = ConversionUnit(
      id: 'rp',
      name: '롤 RP',
      counter: '개',
      price: 10000,
      quantity: 1380,
      isGameCurrency: true,
    );
    expect(unitText(50000, rp), '롤 RP 6,900개'); // 50,000 ÷ 10,000 × 1,380
    expect(unitText(12000, rp), '롤 RP 1,656개');
    expect(unitText(1000, rp), '롤 RP 138개');
  });

  test('초과분 한 줄 요약: 알바 시간 + 생활 단위 (F9)', () {
    expect(
      conversionSummary(12000, 10320, [unitFor(Hobby.delivery)]),
      '알바 약 1시간 10분 · 배달 0.8번',
    );
    expect(conversionSummary(12000, 10320, []), '알바 약 1시간 10분');
  });
}
