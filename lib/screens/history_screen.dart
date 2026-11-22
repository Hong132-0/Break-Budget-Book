import 'package:flutter/material.dart';

import 'package:break_budget/models/expense.dart';
import 'package:break_budget/screens/add_expense_screen.dart';
import 'package:break_budget/services/expense_service.dart';
import 'package:break_budget/widgets/expense_tile.dart';

/// 내역 탭 화면(F5). 달별 지출 목록을 카테고리로 골라 보고, 누르면 수정·삭제 화면으로 간다.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  // 보고 있는 달 (그 달의 1일). 처음에는 이번 달.
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  // 고른 카테고리. null이면 "전체".
  ExpenseCategory? _category;

  /// 지금 보는 달이 이번 달인지 (이번 달이면 다음 달로 못 넘어가게)
  bool get _isThisMonth {
    final now = DateTime.now();
    return _month.year == now.year && _month.month == now.month;
  }

  /// delta = -1이면 이전 달, +1이면 다음 달로 이동
  void _moveMonth(int delta) {
    setState(() => _month = DateTime(_month.year, _month.month + delta));
  }

  /// 목록에서 한 줄을 누르면 그 지출의 수정 화면을 연다.
  void _openEdit(Expense expense) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AddExpenseScreen(expense: expense)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('내역')),
      // ListenableBuilder: 저장소(expenseService)가 바뀔 때마다 아래를 다시 그린다.
      // 그래서 입력 탭에서 저장하면 내역 탭에도 바로 보인다.
      body: ListenableBuilder(
        listenable: expenseService,
        builder: (context, _) {
          final items = expenseService.monthly(_month, category: _category);
          final total = items.fold(0, (sum, e) => sum + e.amount);

          return Column(
            children: [
              // 1. 달 이동: ◀ 2026년 11월 ▶
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: () => _moveMonth(-1),
                    icon: const Icon(Icons.chevron_left),
                    tooltip: '이전 달',
                  ),
                  Text(
                    '${_month.year}년 ${_month.month}월',
                    style: theme.textTheme.titleMedium,
                  ),
                  IconButton(
                    // 이번 달이면 버튼을 꺼 둔다(null = 비활성)
                    onPressed: _isThisMonth ? null : () => _moveMonth(1),
                    icon: const Icon(Icons.chevron_right),
                    tooltip: '다음 달',
                  ),
                ],
              ),

              // 2. 카테고리 필터 (옆으로 밀어서 보기)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('전체'),
                      selected: _category == null,
                      onSelected: (_) => setState(() => _category = null),
                    ),
                    for (final category in ExpenseCategory.values)
                      ChoiceChip(
                        label: Text(category.label),
                        selected: _category == category,
                        onSelected: (_) => setState(() => _category = category),
                      ),
                  ],
                ),
              ),

              // 3. 건수와 합계
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${items.length}건'),
                    Text(
                      '합계 ${formatWon(total)}',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),

              // 4. 지출 목록 (남은 공간을 모두 차지)
              Expanded(
                child: items.isEmpty
                    ? const Center(child: Text('기록한 지출이 없어요'))
                    : ListView.separated(
                        itemCount: items.length,
                        itemBuilder: (context, index) => ExpenseTile(
                          expense: items[index],
                          onTap: () => _openEdit(items[index]),
                        ),
                        separatorBuilder: (context, index) =>
                            const Divider(height: 1),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
