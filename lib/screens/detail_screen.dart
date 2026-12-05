import 'package:flutter/material.dart';

import '../models/problem.dart';
import '../services/problem_store.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({
    super.key,
    required this.store,
    required this.problemId,
  });

  final ProblemStore store;
  final String problemId;

  Future<void> _markSolved(BuildContext context, Problem problem) async {
    final lesson = await showDialog<String>(
      context: context,
      builder: (_) => const _LessonDialog(),
    );
    if (lesson == null) return;
    problem.solved = true;
    problem.lesson = lesson.trim();
    await store.update();
  }

  Future<void> _reopen(Problem problem) async {
    problem.solved = false;
    await store.update();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final matches = store.problems.where((p) => p.id == problemId);
        if (matches.isEmpty) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('This problem was deleted.')),
          );
        }
        final problem = matches.first;
        final theme = Theme.of(context);

        return Scaffold(
          appBar: AppBar(title: Text(problem.title)),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (problem.description.isNotEmpty) ...[
                Text(problem.description),
                const SizedBox(height: 16),
              ],
              _heading(context, 'Possible causes'),
              Wrap(
                spacing: 8,
                children: [
                  for (final cause in problem.causes) Chip(label: Text(cause)),
                ],
              ),
              const SizedBox(height: 16),
              _heading(context, 'Solutions compared'),
              for (var i = 0; i < problem.solutions.length; i++)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: i == problem.chosenIndex
                      ? Icon(Icons.star, color: theme.colorScheme.primary)
                      : const Icon(Icons.lightbulb_outline),
                  title: Text(problem.solutions[i].text),
                  subtitle: Text(
                    'Help ${problem.solutions[i].impact}, effort '
                    '${problem.solutions[i].effort}',
                  ),
                  trailing: Text(
                    problem.solutions[i].score.toStringAsFixed(1),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              const SizedBox(height: 16),
              _heading(context, 'Action plan'),
              LinearProgressIndicator(value: problem.progress),
              for (final step in problem.steps)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: step.done,
                  title: Text(
                    step.text,
                    style: step.done
                        ? const TextStyle(
                            decoration: TextDecoration.lineThrough,
                          )
                        : null,
                  ),
                  onChanged: (value) {
                    step.done = value ?? false;
                    store.update();
                  },
                ),
              const SizedBox(height: 16),
              if (problem.solved) ...[
                Card(
                  color: theme.colorScheme.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Solved', style: theme.textTheme.titleMedium),
                        if (problem.lesson.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text('Lesson learned: ${problem.lesson}'),
                        ],
                      ],
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => _reopen(problem),
                  child: const Text('Reopen this problem'),
                ),
              ] else
                FilledButton.icon(
                  onPressed: () => _markSolved(context, problem),
                  icon: const Icon(Icons.check),
                  label: const Text('Mark as solved'),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _heading(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          text,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
      );
}

class _LessonDialog extends StatefulWidget {
  const _LessonDialog();

  @override
  State<_LessonDialog> createState() => _LessonDialogState();
}

class _LessonDialogState extends State<_LessonDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Well done!'),
      content: TextField(
        controller: _controller,
        maxLines: 3,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          labelText: 'What did you learn? (optional)',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
