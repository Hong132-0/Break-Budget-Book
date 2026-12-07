import 'package:flutter/material.dart';

import 'package:break_budget/models/expense.dart';

/// 카테고리별 아이콘과 색을 한곳에 모아 둔 파일.
/// 내역·홈 목록의 아이콘(ExpenseTile)과 리포트(F10) 원그래프 색이 같이 쓴다.

/// 카테고리별 아이콘
IconData categoryIcon(ExpenseCategory category) => switch (category) {
  ExpenseCategory.food => Icons.restaurant,
  ExpenseCategory.delivery => Icons.delivery_dining,
  ExpenseCategory.clothes => Icons.checkroom,
  ExpenseCategory.game => Icons.sports_esports,
  ExpenseCategory.transport => Icons.directions_bus,
  ExpenseCategory.hobby => Icons.interests,
};

/// 카테고리별 그래프 색 (F10 원그래프 조각, 목록의 색 점).
/// - 금액 순위가 바뀌어도 같은 카테고리는 항상 같은 색이다.
/// - 이 6색과 순서는 색약(적록·청황)인 사람도 옆 색과 구분되는지 검사 도구로 확인한 조합이다.
/// - 화면이 어두우면([dark]가 true) 같은 색을 어두운 바탕에 맞춘 값으로 쓴다 (이것도 검사함).
/// - 노랑·분홍·청록은 흰 배경에서 글씨로 쓰기엔 연해서, 색 점으로만 쓰고 글씨는 기본 글자색으로 쓴다.
/// 색을 바꿀 때는 다시 검사할 것.
Color categoryColor(ExpenseCategory category, {bool dark = false}) =>
    switch (category) {
      // 파랑
      ExpenseCategory.food =>
        dark ? const Color(0xFF3987E5) : const Color(0xFF2A78D6),
      // 주황
      ExpenseCategory.delivery =>
        dark ? const Color(0xFFD95926) : const Color(0xFFEB6834),
      // 청록
      ExpenseCategory.clothes =>
        dark ? const Color(0xFF199E70) : const Color(0xFF1BAF7A),
      // 노랑
      ExpenseCategory.game =>
        dark ? const Color(0xFFC98500) : const Color(0xFFEDA100),
      // 분홍
      ExpenseCategory.transport =>
        dark ? const Color(0xFFD55181) : const Color(0xFFE87BA4),
      // 초록
      ExpenseCategory.hobby =>
        dark ? const Color(0xFF0CA30C) : const Color(0xFF008300),
    };
