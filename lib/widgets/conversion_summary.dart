import 'package:flutter/material.dart';

import 'package:break_budget/models/conversion.dart';
import 'package:break_budget/services/settings_service.dart';

/// 금액을 알바 시간 + 생활 단위로 바꾼 환산 줄 (F9 초과분 환산).
/// 예: "넘는 5,000원이면  알바 약 29분  · 헬스장 5일 치  · 친구 만나기 한 달 예산의 16.7%"
///
/// 한글은 글자 사이 어디서나 줄이 바뀔 수 있어서, 문장 하나로 쓰면 "친구 만 / 나기"처럼
/// 단어 중간에서 끊긴다. 그래서 항목마다 따로 Text로 만들어 Wrap에 넣는다.
/// Wrap은 칸이 모자라면 조각을 통째로 다음 줄로 넘기므로, 줄은 항목과 항목 사이에서만 바뀐다.
class ConversionSummary extends StatelessWidget {
  const ConversionSummary({
    super.key,
    required this.prefix,
    required this.amount,
    this.style,
  });

  /// 맨 앞에 붙는 말. 예: "넘는 5,000원이면", "넘은 돈이면"
  final String prefix;

  /// 환산할 금액 (원)
  final int amount;

  /// 글자 모양 (색·크기)
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    // 게임 재화는 과금을 부추기지 않도록 빼고, 알바 시간과 생활 단위만 쓴다.
    final items = conversionItems(
      amount,
      settingsService.hourlyWage,
      settingsService.lifeUnits,
    );

    return Wrap(
      spacing: 4, // 조각 사이 가로 간격
      runSpacing: 2, // 줄 사이 세로 간격
      children: [
        Text(prefix, style: style),
        for (var i = 0; i < items.length; i++)
          // 두 번째 항목부터는 앞에 가운뎃점을 붙인다
          Text(i == 0 ? items[i] : '· ${items[i]}', style: style),
      ],
    );
  }
}
