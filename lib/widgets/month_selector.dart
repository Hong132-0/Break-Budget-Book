import 'package:flutter/material.dart';

/// "◀ 2026년 12월 ▶" 달 이동 줄. 내역(F5)·리포트(F10) 화면이 같이 쓴다.
/// 이번 달이면 다음 달 버튼을 꺼 둔다 (미래 달은 볼 지출이 없어서).
class MonthSelector extends StatelessWidget {
  const MonthSelector({
    super.key,
    required this.month,
    required this.onChanged,
  });

  /// 보고 있는 달 (그 달의 1일)
  final DateTime month;

  /// 화살표를 누르면 바뀐 달(그 달 1일)을 알려 준다
  final ValueChanged<DateTime> onChanged;

  /// 지금 보는 달이 이번 달인지
  bool get _isThisMonth {
    final now = DateTime.now();
    return month.year == now.year && month.month == now.month;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          // DateTime은 0월·13월을 알아서 작년 12월·내년 1월로 바꿔 준다
          onPressed: () => onChanged(DateTime(month.year, month.month - 1)),
          icon: const Icon(Icons.chevron_left),
          tooltip: '이전 달',
        ),
        Text(
          '${month.year}년 ${month.month}월',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        IconButton(
          // 이번 달이면 버튼을 꺼 둔다(null = 비활성)
          onPressed: _isThisMonth
              ? null
              : () => onChanged(DateTime(month.year, month.month + 1)),
          icon: const Icon(Icons.chevron_right),
          tooltip: '다음 달',
        ),
      ],
    );
  }
}
