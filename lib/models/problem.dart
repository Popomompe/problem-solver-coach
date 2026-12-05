/// One possible way to fix a problem.
class Solution {
  const Solution({
    required this.text,
    required this.impact,
    required this.effort,
  });

  final String text;

  /// How much this would help, from 1 (a little) to 5 (a lot).
  final int impact;

  /// How hard this is to do, from 1 (easy) to 5 (very hard).
  final int effort;

  /// Higher is better: a big help for little effort.
  double get score => impact / effort;

  Map<String, dynamic> toJson() =>
      {'text': text, 'impact': impact, 'effort': effort};

  factory Solution.fromJson(Map<String, dynamic> json) => Solution(
        text: json['text'] as String,
        impact: json['impact'] as int,
        effort: json['effort'] as int,
      );
}

/// One small task in the action plan.
class ActionStep {
  ActionStep({required this.text, this.done = false});

  final String text;
  bool done;

  Map<String, dynamic> toJson() => {'text': text, 'done': done};

  factory ActionStep.fromJson(Map<String, dynamic> json) => ActionStep(
        text: json['text'] as String,
        done: json['done'] as bool,
      );
}

/// A problem the user is working on, from first idea to lesson learned.
class Problem {
  Problem({
    required this.id,
    required this.title,
    required this.description,
    required this.causes,
    required this.solutions,
    required this.chosenIndex,
    required this.steps,
    required this.createdAt,
    this.solved = false,
    this.lesson = '',
  });

  final String id;
  final String title;
  final String description;
  final List<String> causes;
  final List<Solution> solutions;
  final int chosenIndex;
  final List<ActionStep> steps;
  final DateTime createdAt;
  bool solved;
  String lesson;

  Solution get chosen => solutions[chosenIndex];

  /// Share of action steps that are done, from 0.0 to 1.0.
  double get progress =>
      steps.isEmpty ? 0 : steps.where((s) => s.done).length / steps.length;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'causes': causes,
        'solutions': solutions.map((s) => s.toJson()).toList(),
        'chosenIndex': chosenIndex,
        'steps': steps.map((s) => s.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
        'solved': solved,
        'lesson': lesson,
      };

  factory Problem.fromJson(Map<String, dynamic> json) => Problem(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        causes: (json['causes'] as List<dynamic>).cast<String>(),
        solutions: (json['solutions'] as List<dynamic>)
            .map((e) => Solution.fromJson(e as Map<String, dynamic>))
            .toList(),
        chosenIndex: json['chosenIndex'] as int,
        steps: (json['steps'] as List<dynamic>)
            .map((e) => ActionStep.fromJson(e as Map<String, dynamic>))
            .toList(),
        createdAt: DateTime.parse(json['createdAt'] as String),
        solved: json['solved'] as bool,
        lesson: json['lesson'] as String,
      );
}
