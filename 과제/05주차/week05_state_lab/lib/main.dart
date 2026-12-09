import 'package:flutter/material.dart';

void main() => runApp(const StateLabApp());

class StateLabApp extends StatelessWidget {
  const StateLabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '무지출 챌린지',
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      home: const ChallengeScreen(),
    );
  }
}

const days = ['월', '화', '수', '목', '금', '토', '일'];

/// 요일을 눌러 "무지출 성공"을 표시하고, 다시 누르면 취소하는 화면.
///
/// 상태 계약
/// - 원본 상태: [_successDays] (성공한 요일 번호 집합) 하나뿐이다.
/// - 계산값: 성공 일수, 진행률, 안내 문구는 build에서 원본으로 계산하고 따로 저장하지 않는다.
class ChallengeScreen extends StatefulWidget {
  const ChallengeScreen({super.key});

  @override
  State<ChallengeScreen> createState() => _ChallengeScreenState();
}

class _ChallengeScreenState extends State<ChallengeScreen> {
  final Set<int> _successDays = {};

  /// 이벤트: 요일을 누름 → 상태: 성공/취소 전환 → UI: 다시 그림.
  void _toggleDay(int day) {
    setState(() {
      if (!_successDays.remove(day)) _successDays.add(day);
    });
  }

  @override
  Widget build(BuildContext context) {
    final count = _successDays.length; // 계산값
    final rate = count / days.length; // 계산값
    final message = count == 0
        ? '아직 성공한 날이 없어요'
        : '이번 주 $count일 무지출 성공!'; // 계산값

    return Scaffold(
      appBar: AppBar(title: const Text('이번 주 무지출 챌린지')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(message, key: const Key('message'), style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: rate, minHeight: 10),
            const SizedBox(height: 4),
            Text('${(rate * 100).round()}%', key: const Key('rate')),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: [
                for (var i = 0; i < days.length; i++)
                  FilterChip(
                    label: Text(days[i]),
                    selected: _successDays.contains(i),
                    onSelected: (_) => _toggleDay(i),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
