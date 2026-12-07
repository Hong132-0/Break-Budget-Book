import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import 'package:break_budget/models/conversion.dart';
import 'package:break_budget/models/expense.dart';
import 'package:break_budget/services/expense_service.dart';
import 'package:break_budget/services/settings_service.dart';
import 'package:break_budget/widgets/category_style.dart';
import 'package:break_budget/widgets/month_selector.dart';
import 'package:break_budget/widgets/receipt_card.dart';

/// 리포트 탭 화면(F10). 한 달 지출을 카테고리별 원그래프 + 목록과 월간 환산으로 보여준다.
class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  // 보고 있는 달 (그 달의 1일). 처음에는 이번 달.
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('리포트')),
      // 지출이나 시급·단위가 바뀌면 다시 그린다 (입력 탭에서 저장하면 바로 반영)
      body: ListenableBuilder(
        listenable: Listenable.merge([expenseService, settingsService]),
        builder: (context, _) {
          final totals = expenseService.categoryTotals(_month);
          final total = totals.values.fold(0, (sum, amount) => sum + amount);
          // 목록은 많이 쓴 순서대로
          final ranked = totals.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. 달 이동 ◀ 2026년 12월 ▶
                MonthSelector(
                  month: _month,
                  onChanged: (month) => setState(() => _month = month),
                ),

                if (total == 0)
                  // 그 달 지출이 없을 때
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        '이 달에 기록한 지출이 없어요',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge,
                      ),
                    ),
                  )
                else ...[
                  // 2. 카테고리별 원그래프 + 많이 쓴 순 목록
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('카테고리별 지출', style: theme.textTheme.titleSmall),
                          const SizedBox(height: 16),
                          _CategoryDonut(
                            totals: totals,
                            total: total,
                            month: _month.month,
                          ),
                          const SizedBox(height: 16),
                          for (final entry in ranked)
                            _CategoryRow(
                              category: entry.key,
                              amount: entry.value,
                              total: total,
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 3. 월간 환산 리포트 (F4 즉시 환산 카드 재사용)
                  ReceiptCard(amount: total, title: '${_month.month}월에 쓴 돈이면…'),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

/// 카테고리별 원그래프 (가운데가 빈 도넛 모양, 가운데에 그 달 총액).
/// 조각 순서는 카테고리 순서로 고정한다 → 이웃한 색끼리 구분되는지 검사한 순서 그대로.
class _CategoryDonut extends StatelessWidget {
  const _CategoryDonut({
    required this.totals,
    required this.total,
    required this.month,
  });

  final Map<ExpenseCategory, int> totals;
  final int total;
  final int month;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sections: [
                for (final category in ExpenseCategory.values)
                  if ((totals[category] ?? 0) > 0)
                    PieChartSectionData(
                      value: totals[category]!.toDouble(),
                      color: categoryColor(
                        category,
                        dark: theme.brightness == Brightness.dark,
                      ),
                      radius: 36, // 조각 두께
                      showTitle: false, // 조각 위 글씨 없음 (숫자는 아래 목록에)
                    ),
              ],
              sectionsSpace: 2, // 조각 사이 2px 틈 (색이 붙어 보이지 않게)
              centerSpaceRadius: 60, // 가운데 구멍 크기
              startDegreeOffset: -90, // 12시 방향부터 시작
            ),
          ),
          // 가운데 구멍: 그 달 총액
          SizedBox(
            width: 104, // 구멍 안에 들어가게 (금액이 길면 글씨를 줄인다)
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                children: [
                  Text(
                    '$month월에 쓴 돈',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    formatWon(total),
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 목록 한 줄: ● 아이콘 카테고리 / 알바 시간 ……… 금액 / 비율
/// 색은 앞의 점에만 쓰고, 글씨는 기본 글자색으로 쓴다 (색만으로 구분하지 않게).
class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.category,
    required this.amount,
    required this.total,
  });

  final ExpenseCategory category;
  final int amount;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gray = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          // 원그래프 조각과 같은 색 점
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: categoryColor(
                category,
                dark: theme.brightness == Brightness.dark,
              ),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Icon(
            categoryIcon(category),
            size: 20,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(category.label, style: theme.textTheme.bodyLarge),
                Text(
                  '알바 약 ${workTimeText(amount, settingsService.hourlyWage)}',
                  style: gray,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatWon(amount),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              // 비율: 소수점 한 자리 (예: 33.3%, 40%)
              Text('${oneDecimalText(amount * 100, total)}%', style: gray),
            ],
          ),
        ],
      ),
    );
  }
}
