import 'package:flutter/material.dart';

import 'package:break_budget/models/expense.dart';

/// 한 달 달력 (F5 내역). 날짜 칸마다 그날 쓴 돈을 적고, 칸을 누르면 그 날짜를 알려 준다.
/// 패키지 없이 "7칸짜리 줄"을 여러 개 쌓아서 만든다. 일요일부터 시작.
class ExpenseCalendar extends StatelessWidget {
  const ExpenseCalendar({
    super.key,
    required this.month,
    required this.dailyTotals,
    required this.onDayTap,
    this.selectedDay,
  });

  /// 보여줄 달 (그 달의 1일)
  final DateTime month;

  /// {날짜(일): 그날 합계}. 없는 날은 칸을 비워 둔다.
  final Map<int, int> dailyTotals;

  /// 고른 날짜(일). null이면 안 고름.
  final int? selectedDay;

  /// 날짜 칸을 누르면 그 날짜(일)를 알려 준다
  final ValueChanged<int> onDayTap;

  static const _weekdays = ['일', '월', '화', '수', '목', '금', '토'];

  @override
  Widget build(BuildContext context) {
    // 이 달이 며칠까지 있는지 (28~31)
    final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);
    // 1일이 무슨 요일인지 → 첫 줄 앞에 빈칸을 몇 개 둘지.
    // Dart의 weekday는 월요일 1 … 일요일 7이라서, 7로 나눈 나머지로 일요일을 0으로 만든다.
    final blanks = DateTime(month.year, month.month, 1).weekday % 7;
    final weeks = ((blanks + daysInMonth) / 7).ceil(); // 몇 줄(주)이 필요한지

    return Column(
      children: [
        // 요일 줄: 일 월 화 수 목 금 토
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Center(
                  child: Text(
                    _weekdays[i],
                    style: Theme.of(context).textTheme.labelMedium
                        ?.copyWith(color: _weekdayColor(context, i)),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),

        // 날짜 줄들: 칸 번호(0부터)에서 빈칸 수를 빼면 날짜가 된다
        for (var week = 0; week < weeks; week++)
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: _cellFor(context, week * 7 + i - blanks + 1, i),
                ),
            ],
          ),
      ],
    );
  }

  /// [day]일 칸 (1~말일이 아니면 빈칸). [weekday]는 0=일요일 … 6=토요일.
  Widget _cellFor(BuildContext context, int day, int weekday) {
    final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);
    if (day < 1 || day > daysInMonth) return const SizedBox(height: 56);

    return _DayCell(
      key: Key('day-$day'), // 테스트에서 날짜 칸을 찾을 때 쓰는 이름표
      day: day,
      amount: dailyTotals[day] ?? 0,
      isToday: DateUtils.isSameDay(
        DateTime(month.year, month.month, day),
        DateTime.now(),
      ),
      isSelected: day == selectedDay,
      dayColor: _weekdayColor(context, weekday),
      onTap: () => onDayTap(day),
    );
  }

  /// 요일 글자색: 일요일 빨강, 토요일 파랑, 평일은 기본 글자색 (한국 달력 관례)
  static Color? _weekdayColor(BuildContext context, int weekday) =>
      switch (weekday) {
        0 => Theme.of(context).colorScheme.error,
        6 =>
          Theme.of(context).brightness == Brightness.dark
              ? Colors
                    .blue
                    .shade300 // 어두운 바탕에서는 밝은 파랑
              : Colors.blue.shade700,
        _ => null,
      };
}

/// 날짜 칸 하나: 위에 날짜(오늘은 동그라미, 고른 날은 색칠), 아래에 그날 합계
class _DayCell extends StatelessWidget {
  const _DayCell({
    super.key,
    required this.day,
    required this.amount,
    required this.isToday,
    required this.isSelected,
    required this.dayColor,
    required this.onTap,
  });

  final int day;
  final int amount;
  final bool isToday;
  final bool isSelected;
  final Color? dayColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        height: 56,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 날짜 숫자: 고른 날은 색칠한 동그라미, 오늘은 테두리 동그라미
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? colors.primary : null,
                border: isToday && !isSelected
                    ? Border.all(color: colors.primary, width: 1.5)
                    : null,
              ),
              child: Text(
                '$day',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isSelected ? colors.onPrimary : dayColor,
                  fontWeight: isToday ? FontWeight.bold : null,
                ),
              ),
            ),
            const SizedBox(height: 2),
            // 그날 합계 ("원" 없이 쉼표만). 칸이 좁으면 글씨를 줄인다. 없으면 빈칸.
            SizedBox(
              height: 16,
              child: amount == 0
                  ? null
                  : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          withComma(amount),
                          style: theme.textTheme.labelSmall,
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
