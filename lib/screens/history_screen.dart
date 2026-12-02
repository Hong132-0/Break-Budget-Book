import 'package:flutter/material.dart';

import 'package:break_budget/models/expense.dart';
import 'package:break_budget/screens/add_expense_screen.dart';
import 'package:break_budget/services/expense_service.dart';
import 'package:break_budget/widgets/expense_calendar.dart';
import 'package:break_budget/widgets/expense_tile.dart';
import 'package:break_budget/widgets/month_selector.dart';

/// 내역 탭 화면(F5). 달력에 날짜별로 쓴 돈을 보여주고, 그 아래에 지출 목록을 보여준다.
/// 카테고리로 골라 볼 수 있고, 날짜를 누르면 그날 지출만, 목록을 누르면 수정·삭제 화면으로 간다.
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

  // 달력에서 고른 날짜(일). null이면 한 달 전체.
  int? _selectedDay;

  /// 목록에서 한 줄을 누르면 그 지출의 수정 화면을 연다.
  void _openEdit(Expense expense) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AddExpenseScreen(expense: expense)),
    );
  }

  /// 달력 날짜를 누르면: 그 날짜만 보기. 같은 날짜를 다시 누르면 한 달 전체로.
  void _onDayTap(int day) {
    setState(() => _selectedDay = _selectedDay == day ? null : day);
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
          final monthItems = expenseService.monthly(
            _month,
            category: _category,
          );
          // 날짜를 골랐으면 그날 것만
          final items = _selectedDay == null
              ? monthItems
              : monthItems.where((e) => e.date.day == _selectedDay).toList();
          final total = items.fold(0, (sum, e) => sum + e.amount);

          // 달력·목록이 한 화면에서 같이 스크롤되도록 전체를 ListView 하나에 담는다.
          return ListView(
            children: [
              // 1. 달 이동: ◀ 2026년 11월 ▶ (달을 바꾸면 고른 날짜는 풀린다)
              MonthSelector(
                month: _month,
                onChanged: (month) => setState(() {
                  _month = month;
                  _selectedDay = null;
                }),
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
              const SizedBox(height: 12),

              // 3. 달력: 날짜 칸마다 그날 합계 (카테고리 필터를 따라감)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: ExpenseCalendar(
                  month: _month,
                  dailyTotals: expenseService.dailyTotals(
                    _month,
                    category: _category,
                  ),
                  selectedDay: _selectedDay,
                  onDayTap: _onDayTap,
                ),
              ),
              const Divider(height: 24),

              // 4. 건수와 합계 (날짜를 골랐으면 "12월 2일 · 3건")
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _selectedDay == null
                          ? '${items.length}건'
                          : '${_month.month}월 $_selectedDay일 · ${items.length}건',
                    ),
                    Text(
                      '합계 ${formatWon(total)}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),

              // 5. 지출 목록
              if (items.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: Text('기록한 지출이 없어요')),
                ),
              for (final expense in items) ...[
                ExpenseTile(expense: expense, onTap: () => _openEdit(expense)),
                const Divider(height: 1),
              ],
            ],
          );
        },
      ),
    );
  }
}
