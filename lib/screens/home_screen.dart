import 'package:flutter/material.dart';

import '../models/problem.dart';
import '../services/problem_store.dart';
import '../widgets/problem_card.dart';
import 'detail_screen.dart';
import 'new_problem_screen.dart';

enum ProblemFilter { all, open, solved }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store});

  final ProblemStore store;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  ProblemFilter _filter = ProblemFilter.all;

  List<Problem> _visibleProblems() {
    final all = widget.store.problems;
    switch (_filter) {
      case ProblemFilter.open:
        return all.where((p) => !p.solved).toList();
      case ProblemFilter.solved:
        return all.where((p) => p.solved).toList();
      case ProblemFilter.all:
        return all;
    }
  }

  void _openNew() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NewProblemScreen(store: widget.store),
      ),
    );
  }

  void _openDetail(Problem problem) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailScreen(store: widget.store, problemId: problem.id),
      ),
    );
  }

  void _delete(Problem problem) {
    final index = widget.store.problems.indexOf(problem);
    widget.store.remove(problem.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Problem deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => widget.store.insertAt(index, problem),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Problem Solver Coach')),
      body: ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final items = _visibleProblems();
          return Column(
            children: [
              _SummaryRow(store: widget.store),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SegmentedButton<ProblemFilter>(
                  segments: const [
                    ButtonSegment(value: ProblemFilter.all, label: Text('All')),
                    ButtonSegment(
                        value: ProblemFilter.open, label: Text('Open')),
                    ButtonSegment(
                        value: ProblemFilter.solved, label: Text('Solved')),
                  ],
                  selected: {_filter},
                  onSelectionChanged: (s) => setState(() => _filter = s.first),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: items.isEmpty
                    ? const _EmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 88),
                        itemCount: items.length,
                        itemBuilder: (context, i) {
                          final p = items[i];
                          return Dismissible(
                            key: ValueKey(p.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              color: Theme.of(context).colorScheme.errorContainer,
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 24),
                              child: const Icon(Icons.delete),
                            ),
                            onDismissed: (_) => _delete(p),
                            child: ProblemCard(
                              problem: p,
                              onTap: () => _openDetail(p),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openNew,
        icon: const Icon(Icons.add),
        label: const Text('New problem'),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.store});

  final ProblemStore store;

  @override
  Widget build(BuildContext context) {
    final total = store.problems.length;
    final rate = total == 0 ? 0 : (store.solvedCount / total * 100).round();
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          _StatTile(label: 'Open', value: '${store.openCount}'),
          const SizedBox(width: 8),
          _StatTile(label: 'Solved', value: '${store.solvedCount}'),
          const SizedBox(width: 8),
          _StatTile(label: 'Success', value: '$rate%'),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(color: scheme.onPrimaryContainer),
            ),
            Text(label, style: TextStyle(color: scheme.onPrimaryContainer)),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Text(
          'Nothing here yet.\nTap "New problem" and the coach will guide you '
          'step by step.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
