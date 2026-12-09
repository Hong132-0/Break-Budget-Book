/// 공부 목표 하나. 제목과 완료 여부만 가진다.
class StudyGoal {
  const StudyGoal({required this.title, this.done = false});

  final String title;
  final bool done;

  StudyGoal copyWith({bool? done}) =>
      StudyGoal(title: title, done: done ?? this.done);
}
