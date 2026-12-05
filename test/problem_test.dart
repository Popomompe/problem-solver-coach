import 'package:flutter_test/flutter_test.dart';
import 'package:problem_solver_coach/models/problem.dart';

void main() {
  test('score is higher for big help and low effort', () {
    const easyWin = Solution(text: 'Easy win', impact: 4, effort: 1);
    const hardJob = Solution(text: 'Hard job', impact: 4, effort: 4);
    expect(easyWin.score, greaterThan(hardJob.score));
  });

  test('progress counts finished steps', () {
    final problem = Problem(
      id: '1',
      title: 'Test',
      description: '',
      causes: ['a'],
      solutions: const [Solution(text: 's', impact: 3, effort: 3)],
      chosenIndex: 0,
      steps: [ActionStep(text: 'one', done: true), ActionStep(text: 'two')],
      createdAt: DateTime(2026, 1, 1),
    );
    expect(problem.progress, 0.5);
  });

  test('a problem survives being saved and loaded', () {
    final original = Problem(
      id: '2',
      title: 'Save me',
      description: 'details',
      causes: ['cause'],
      solutions: const [Solution(text: 'fix', impact: 5, effort: 2)],
      chosenIndex: 0,
      steps: [ActionStep(text: 'step')],
      createdAt: DateTime(2026, 1, 1),
      solved: true,
      lesson: 'learned',
    );
    final copy = Problem.fromJson(original.toJson());
    expect(copy.title, 'Save me');
    expect(copy.chosen.text, 'fix');
    expect(copy.solved, isTrue);
    expect(copy.lesson, 'learned');
  });
}
