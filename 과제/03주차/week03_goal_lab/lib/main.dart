import 'package:flutter/material.dart';

import 'study_goal.dart';

void main() => runApp(const GoalApp());

class GoalApp extends StatelessWidget {
  const GoalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StudyGoal',
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      home: const GoalScreen(),
    );
  }
}

/// 공부 목표를 추가하고, 눌러서 완료·미완료를 바꾸는 화면.
class GoalScreen extends StatefulWidget {
  const GoalScreen({super.key});

  @override
  State<GoalScreen> createState() => _GoalScreenState();
}

class _GoalScreenState extends State<GoalScreen> {
  final _controller = TextEditingController();
  final List<StudyGoal> _goals = [];
  String? _error;

  /// AC1·AC2: 빈 값이면 오류를 보여주고, 아니면 목록 끝에 추가한다.
  void _addGoal() {
    final title = _controller.text.trim();
    setState(() {
      if (title.isEmpty) {
        _error = '목표를 입력하세요';
        return;
      }
      _error = null;
      _goals.add(StudyGoal(title: title));
      _controller.clear();
    });
  }

  /// AC3: 누른 목표의 완료 상태를 반대로 바꾼다.
  void _toggleGoal(int index) {
    setState(() {
      _goals[index] = _goals[index].copyWith(done: !_goals[index].done);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final doneCount = _goals.where((g) => g.done).length;
    return Scaffold(
      appBar: AppBar(title: const Text('공부 목표')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('goalInput'),
                    controller: _controller,
                    decoration: InputDecoration(
                      labelText: '새 목표',
                      errorText: _error,
                    ),
                    onSubmitted: (_) => _addGoal(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(onPressed: _addGoal, child: const Text('추가')),
              ],
            ),
            const SizedBox(height: 12),
            Text('완료 $doneCount / 전체 ${_goals.length}'),
            const SizedBox(height: 8),
            Expanded(
              child: _goals.isEmpty
                  ? const Center(child: Text('아직 목표가 없습니다'))
                  : ListView.builder(
                      itemCount: _goals.length,
                      itemBuilder: (context, i) {
                        final goal = _goals[i];
                        return CheckboxListTile(
                          value: goal.done,
                          onChanged: (_) => _toggleGoal(i),
                          title: Text(
                            goal.title,
                            style: TextStyle(
                              decoration:
                                  goal.done ? TextDecoration.lineThrough : null,
                            ),
                          ),
                          subtitle: Text(goal.done ? '완료' : '진행 중'),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
