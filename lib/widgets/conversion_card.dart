import 'package:flutter/material.dart';

import 'package:break_budget/models/conversion.dart';
import 'package:break_budget/services/settings_service.dart';

/// "이 돈이면…" 카드 (F4 즉시 환산 카드).
/// [amount]원을 알바 시간(맨 위)과 내 환산 단위들(설문 순서)로 바꿔 보여준다.
/// 시급이나 단위가 바뀌면 알아서 다시 그린다.
class ConversionCard extends StatelessWidget {
  const ConversionCard({super.key, required this.amount});

  /// 환산할 금액 (원)
  final int amount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ListenableBuilder(
      listenable: settingsService,
      builder: (context, _) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('이 돈이면…', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),

              // 1. 알바 시간 (항상 맨 위, 강조)
              Row(
                children: [
                  Icon(Icons.schedule, size: 20, color: colors.primary),
                  const SizedBox(width: 6),
                  Text(
                    '알바 약 ${workTimeText(amount, settingsService.hourlyWage)}',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(color: colors.primary),
                  ),
                ],
              ),

              // 2. 내 환산 단위들 (설문에서 고른 순서)
              for (final unit in settingsService.units)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    '· ${unitText(amount, unit)}',
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
