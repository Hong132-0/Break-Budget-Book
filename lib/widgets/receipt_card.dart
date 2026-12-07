import 'package:flutter/material.dart';

import 'package:break_budget/models/conversion.dart';
import 'package:break_budget/services/settings_service.dart';

/// "이 돈이면…" 환산 카드 (F4 즉시 환산 카드). 앱 이름 "체감 영수증"처럼 영수증 모양으로 보여준다.
/// [amount]원을 알바 시간(맨 위, 강조)과 내 생활 단위들(설문 순서)로 바꿔서
/// 이름은 왼쪽, 값은 오른쪽에 적는다. 흰 종이 바탕, 점선, 아래쪽 톱니 모양.
/// 게임 재화(F8)는 과금을 부추기지 않도록 맨 아래에 작은 회색 글씨로만 보여준다.
/// 시급이나 단위가 바뀌면 알아서 다시 그린다.
class ReceiptCard extends StatelessWidget {
  const ReceiptCard({super.key, required this.amount, this.title = '이 돈이면…'});

  /// 환산할 금액 (원)
  final int amount;

  /// 맨 위 왼쪽 제목. 입력 화면은 "이 돈이면…", 리포트(F10)는 "12월에 쓴 돈이면…"
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final gray = colors.onSurfaceVariant;

    return ListenableBuilder(
      listenable: settingsService,
      builder: (context, _) {
        final games = settingsService.gameCurrencies;

        // PhysicalShape: 아래가 톱니 모양인 종이를 오려 내고(clipper) 살짝 그림자를 준다.
        return PhysicalShape(
          clipper: const _ReceiptEdge(),
          // 종이 색: 밝은 화면은 흰색, 어두운 화면은 바탕보다 살짝 밝은 회색
          // (어두운 화면에서는 글자가 밝은색이라 흰 종이 위에서는 안 보인다)
          color: theme.brightness == Brightness.dark
              ? colors.surfaceContainerHighest
              : Colors.white,
          elevation: 2,
          shadowColor: Colors.black54,
          child: Padding(
            // 아래쪽은 톱니가 잘라 먹는 만큼 여백을 더 준다
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. 제목 (왼쪽)
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const _DashedLine(),

                // 2. 알바 시간 (항상 맨 위, 강조)
                _ReceiptRow(
                  label: '알바',
                  value:
                      '약 ${workTimeText(amount, settingsService.hourlyWage)}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colors.primary,
                  ),
                ),

                // 3. 내 생활 단위들 (설문 순서, 그다음 직접 추가한 순서)
                for (final unit in settingsService.lifeUnits)
                  _ReceiptRow(
                    label: unit.name,
                    value: unitValueText(amount, unit),
                    style: theme.textTheme.bodyLarge,
                  ),

                // 4. 게임 재화 (F8, 보조): 점선 아래 작은 회색 글씨
                if (games.isNotEmpty) ...[
                  const _DashedLine(),
                  for (final game in games)
                    _ReceiptRow(
                      label: '게임 재화 · ${game.name}',
                      value: unitValueText(amount, game),
                      style: theme.textTheme.bodySmall?.copyWith(color: gray),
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

/// 영수증 한 줄: 이름은 왼쪽, 값은 오른쪽
class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({required this.label, required this.value, this.style});

  final String label;
  final String value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    // 숫자 폭을 똑같이 맞춰서(tabular) 영수증처럼 가지런하게
    final textStyle = style?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: textStyle),
          const SizedBox(width: 12),
          // 값이 길면 오른쪽 정렬을 유지한 채 줄바꿈
          Expanded(
            child: Text(value, textAlign: TextAlign.right, style: textStyle),
          ),
        ],
      ),
    );
  }
}

/// 가로 점선 (- - - - -)
class _DashedLine extends StatelessWidget {
  const _DashedLine();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: CustomPaint(
        size: const Size(double.infinity, 1),
        painter: _DashPainter(Theme.of(context).colorScheme.outline),
      ),
    );
  }
}

class _DashPainter extends CustomPainter {
  const _DashPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    const dash = 5.0; // 선 길이
    const gap = 4.0; // 빈칸 길이
    for (var x = 0.0; x < size.width; x += dash + gap) {
      canvas.drawLine(Offset(x, 0), Offset(x + dash, 0), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter oldDelegate) => oldDelegate.color != color;
}

/// 영수증 종이 모양: 위는 반듯하고, 아래는 뜯어낸 것처럼 톱니 모양
class _ReceiptEdge extends CustomClipper<Path> {
  const _ReceiptEdge();

  static const double _tooth = 8; // 톱니 하나의 높이·절반 폭

  @override
  Path getClip(Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height - _tooth);
    // 오른쪽에서 왼쪽으로 가며 ∧ 모양을 이어 그린다
    var x = size.width;
    var down = true;
    while (x > 0) {
      x -= _tooth;
      path.lineTo(x < 0 ? 0 : x, down ? size.height : size.height - _tooth);
      down = !down;
    }
    return path
      ..lineTo(0, size.height - _tooth)
      ..close();
  }

  @override
  bool shouldReclip(_ReceiptEdge oldClipper) => false;
}
