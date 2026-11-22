import 'package:flutter/material.dart';

import 'package:break_budget/models/expense.dart';

/// 지출 한 건을 한 줄로 보여주는 위젯. 내역 화면에서 쓰고, 나중에 홈 "최근 지출"에서도 쓴다.
class ExpenseTile extends StatelessWidget {
  const ExpenseTile({super.key, required this.expense, this.onTap});

  final Expense expense;

  /// 줄을 눌렀을 때 할 일 (없으면 눌러도 반응 없음)
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final hasMemo = expense.memo.isNotEmpty;
    final dateText = '${expense.date.month}월 ${expense.date.day}일';

    return ListTile(
      leading: CircleAvatar(child: Icon(_iconOf(expense.category))),
      // 메모가 있으면 메모를 제목으로, 없으면 카테고리 이름을 제목으로
      title: Text(hasMemo ? expense.memo : expense.category.label),
      subtitle: Text(hasMemo ? '$dateText · ${expense.category.label}' : dateText),
      trailing: Text(
        expense.amountText,
        style: Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(fontWeight: FontWeight.bold),
      ),
      onTap: onTap,
    );
  }
}

/// 카테고리별 아이콘
IconData _iconOf(ExpenseCategory category) => switch (category) {
      ExpenseCategory.food => Icons.restaurant,
      ExpenseCategory.delivery => Icons.delivery_dining,
      ExpenseCategory.clothes => Icons.checkroom,
      ExpenseCategory.game => Icons.sports_esports,
      ExpenseCategory.transport => Icons.directions_bus,
      ExpenseCategory.hobby => Icons.interests,
    };
