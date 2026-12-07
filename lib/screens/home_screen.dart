import 'package:flutter/material.dart';

import 'package:break_budget/models/conversion.dart';
import 'package:break_budget/models/expense.dart';
import 'package:break_budget/screens/add_expense_screen.dart';
import 'package:break_budget/services/expense_service.dart';
import 'package:break_budget/services/settings_service.dart';
import 'package:break_budget/widgets/conversion_summary.dart';
import 'package:break_budget/widgets/expense_tile.dart';

/// 홈 탭 화면(F6). 이번 달 총액·알바 환산, 게임 과금 한도 막대, 최근 지출 3건을 보여준다.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('홈')),
      // 지출 목록이나 설정(시급·한도)이 바뀌면 아래를 다시 그린다.
      body: ListenableBuilder(
        listenable: Listenable.merge([expenseService, settingsService]),
        builder: (context, _) {
          final now = DateTime.now();
          final thisMonth = expenseService.monthly(now);
          final total = thisMonth.fold(0, (sum, e) => sum + e.amount);
          final gameTotal = thisMonth
              .where((e) => e.category == ExpenseCategory.game)
              .fold(0, (sum, e) => sum + e.amount);
          final recent = expenseService.recent(3);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // 1. 이번 달 총액 + 알바 환산
              _MonthSummaryCard(
                month: now.month,
                total: total,
                hourlyWage: settingsService.hourlyWage,
              ),
              const SizedBox(height: 12),

              // 2. 게임 과금 한도 막대
              _GameLimitCard(
                spent: gameTotal,
                limit: settingsService.gameMonthlyLimit,
              ),
              const SizedBox(height: 24),

              // 3. 최근 지출 3건 (누르면 수정 화면)
              Text('최근 지출', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Card(
                clipBehavior: Clip.antiAlias, // 누를 때 물결이 카드 모서리 밖으로 안 나가게
                child: recent.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.all(20),
                        child: Text('아직 기록한 지출이 없어요'),
                      )
                    : Column(
                        children: [
                          for (final expense in recent)
                            ExpenseTile(
                              expense: expense,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      AddExpenseScreen(expense: expense),
                                ),
                              ),
                            ),
                        ],
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// 카드 1: "11월에 쓴 돈 42,000원 / 알바 약 4시간 4분"
class _MonthSummaryCard extends StatelessWidget {
  const _MonthSummaryCard({
    required this.month,
    required this.total,
    required this.hourlyWage,
  });

  final int month;
  final int total;
  final int hourlyWage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$month월에 쓴 돈', style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(
              formatWon(total),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.schedule, size: 20, color: colors.primary),
                const SizedBox(width: 6),
                Text(
                  '알바 약 ${workTimeText(total, hourlyWage)}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '시급 ${formatWon(hourlyWage)} 기준',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 카드 2: 게임 과금 한도. 한도를 안 정했으면 안내 문구, 정했으면 막대.
/// 한도를 넘으면 빨간색으로 바뀌고, 넘은 돈을 알바 시간·생활 단위로 바꿔 보여준다 (F9).
class _GameLimitCard extends StatelessWidget {
  const _GameLimitCard({required this.spent, required this.limit});

  /// 이번 달 게임 과금 합계
  final int spent;

  /// 월 한도. null이면 아직 안 정함.
  final int? limit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final limit = this.limit;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.sports_esports, size: 20),
                const SizedBox(width: 8),
                Text('게임 과금 한도', style: theme.textTheme.titleSmall),
              ],
            ),
            const SizedBox(height: 12),
            if (limit == null) ...[
              // 한도를 아직 안 정한 경우
              Text(
                '이번 달 ${formatWon(spent)}',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                '한도를 아직 정하지 않았어요',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ] else ...[
              // 한도를 정한 경우: "30,000원 / 50,000원" + 막대 + 남은(넘은) 금액
              Text(
                '${formatWon(spent)} / ${formatWon(limit)}',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                // 막대 길이 = 쓴 돈 ÷ 한도 (0~1 사이로 자른다)
                value: limit > 0 ? (spent / limit).clamp(0.0, 1.0) : 1.0,
                minHeight: 10,
                borderRadius: BorderRadius.circular(5),
                color: spent > limit ? colors.error : null, // 넘으면 빨간색
              ),
              const SizedBox(height: 8),
              Text(
                spent > limit
                    ? '${formatWon(spent - limit)} 넘었어요'
                    : '${formatWon(limit - spent)} 남았어요',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: spent > limit ? colors.error : null,
                ),
              ),
              // 넘었을 때만: 넘은 돈의 환산 (F9, 게임 재화는 빼고 생활 단위만)
              if (spent > limit) ...[
                const SizedBox(height: 4),
                // 항목 단위로 줄바꿈되는 환산 줄 (단어 중간에서 끊기지 않게)
                ConversionSummary(
                  prefix: '넘은 돈이면',
                  amount: spent - limit,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.error,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
