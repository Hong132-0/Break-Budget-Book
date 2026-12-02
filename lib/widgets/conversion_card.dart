import 'package:flutter/material.dart';

import 'package:break_budget/models/conversion.dart';
import 'package:break_budget/services/settings_service.dart';

/// "이 돈이면…" 카드 (F4 즉시 환산 카드).
/// [amount]원을 알바 시간(맨 위)과 내 환산 단위들(설문 순서)로 바꿔 보여준다.
/// 게임 재화(F8)는 과금을 부추기지 않도록 맨 아래에 작은 회색 글씨로만 보여준다.
/// 시급이나 단위가 바뀌면 알아서 다시 그린다.
class ConversionCard extends StatelessWidget {
  const ConversionCard({
    super.key,
    required this.amount,
    this.title = '이 돈이면…',
  });

  /// 환산할 금액 (원)
  final int amount;

  /// 카드 맨 위 제목. 입력 화면은 "이 돈이면…", 리포트(F10)는 "12월에 쓴 돈이면…"
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ListenableBuilder(
      listenable: settingsService,
      builder: (context, _) {
        final games = settingsService.gameCurrencies;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),

                // 1. 알바 시간 (항상 맨 위, 강조)
                Row(
                  children: [
                    Icon(Icons.schedule, size: 20, color: colors.primary),
                    const SizedBox(width: 6),
                    Text(
                      '알바 약 ${workTimeText(amount, settingsService.hourlyWage)}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: colors.primary,
                      ),
                    ),
                  ],
                ),

                // 2. 내 생활 단위들 (설문 순서, 그다음 직접 추가한 순서)
                for (final unit in settingsService.lifeUnits)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      '· ${unitText(amount, unit)}',
                      style: theme.textTheme.bodyLarge,
                    ),
                  ),

                // 3. 게임 재화 (F8, 보조). 여러 개면 " · "로 이어 붙인다.
                if (games.isNotEmpty) ...[
                  const Divider(height: 20),
                  Text(
                    '게임 재화로는 '
                    '${games.map((g) => unitText(amount, g)).join(' · ')}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
