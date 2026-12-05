import 'package:flutter/material.dart';

import '../models/problem.dart';

class ProblemCard extends StatelessWidget {
  const ProblemCard({super.key, required this.problem, required this.onTap});

  final Problem problem;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final percent = (problem.progress * 100).round();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      problem.title,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  if (problem.solved)
                    Icon(Icons.check_circle, color: theme.colorScheme.primary),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Plan: ${problem.chosen.text}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (!problem.solved) ...[
                const SizedBox(height: 12),
                LinearProgressIndicator(value: problem.progress),
                const SizedBox(height: 4),
                Text('$percent% of action steps done',
                    style: theme.textTheme.bodySmall),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
