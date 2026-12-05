import 'package:flutter/material.dart';

import '../models/problem.dart';
import '../services/problem_store.dart';

/// A 4-step guide: describe, find causes, compare solutions, make a plan.
class NewProblemScreen extends StatefulWidget {
  const NewProblemScreen({super.key, required this.store});

  final ProblemStore store;

  @override
  State<NewProblemScreen> createState() => _NewProblemScreenState();
}

class _NewProblemScreenState extends State<NewProblemScreen> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _causeCtrl = TextEditingController();
  final _solutionCtrl = TextEditingController();
  final _stepCtrl = TextEditingController();

  final List<String> _causes = [];
  final List<Solution> _solutions = [];
  final List<String> _steps = [];

  int _step = 0;
  double _impact = 3;
  double _effort = 3;
  int? _chosen;
  bool _pickedByUser = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _causeCtrl.dispose();
    _solutionCtrl.dispose();
    _stepCtrl.dispose();
    super.dispose();
  }

  void _warn(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  int _bestIndex() {
    var best = 0;
    for (var i = 1; i < _solutions.length; i++) {
      if (_solutions[i].score > _solutions[best].score) best = i;
    }
    return best;
  }

  void _addCause() {
    final text = _causeCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _causes.add(text);
      _causeCtrl.clear();
    });
  }

  void _addSolution() {
    final text = _solutionCtrl.text.trim();
    if (text.isEmpty) {
      _warn('Write the solution first.');
      return;
    }
    setState(() {
      _solutions.add(Solution(
        text: text,
        impact: _impact.round(),
        effort: _effort.round(),
      ));
      _solutionCtrl.clear();
      _impact = 3;
      _effort = 3;
      if (!_pickedByUser) _chosen = _bestIndex();
    });
  }

  void _removeSolution(int index) {
    setState(() {
      _solutions.removeAt(index);
      _pickedByUser = false;
      _chosen = _solutions.isEmpty ? null : _bestIndex();
    });
  }

  void _addActionStep() {
    final text = _stepCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _steps.add(text);
      _stepCtrl.clear();
    });
  }

  void _next() {
    switch (_step) {
      case 0:
        if (_titleCtrl.text.trim().isEmpty) {
          _warn('Please describe the problem first.');
          return;
        }
        break;
      case 1:
        if (_causes.isEmpty) {
          _warn('Add at least one possible cause.');
          return;
        }
        break;
      case 2:
        if (_solutions.isEmpty) {
          _warn('Add at least one solution.');
          return;
        }
        break;
      case 3:
        _save();
        return;
    }
    setState(() => _step++);
  }

  void _back() {
    if (_step > 0) setState(() => _step--);
  }

  Future<void> _save() async {
    if (_chosen == null) {
      _warn('Pick the solution you will try.');
      return;
    }
    if (_steps.isEmpty) {
      _warn('Add at least one action step.');
      return;
    }
    final problem = Problem(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      causes: List.of(_causes),
      solutions: List.of(_solutions),
      chosenIndex: _chosen!,
      steps: _steps.map((t) => ActionStep(text: t)).toList(),
      createdAt: DateTime.now(),
    );
    await widget.store.add(problem);
    if (!mounted) return;
    Navigator.pop(context);
  }

  Widget _inputRow(
    TextEditingController controller,
    String label,
    VoidCallback onAdd,
  ) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: label),
            onSubmitted: (_) => onAdd(),
          ),
        ),
        const SizedBox(width: 8),
        IconButton.filled(onPressed: onAdd, icon: const Icon(Icons.add)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('New problem')),
      body: Stepper(
        currentStep: _step,
        onStepContinue: _next,
        onStepCancel: _back,
        onStepTapped: (i) {
          if (i < _step) setState(() => _step = i);
        },
        controlsBuilder: (context, details) => Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Row(
            children: [
              FilledButton(
                onPressed: details.onStepContinue,
                child: Text(_step == 3 ? 'Save problem' : 'Next'),
              ),
              const SizedBox(width: 8),
              if (_step > 0)
                TextButton(
                  onPressed: details.onStepCancel,
                  child: const Text('Back'),
                ),
            ],
          ),
        ),
        steps: [
          Step(
            title: const Text('Describe the problem'),
            isActive: _step >= 0,
            state: _step > 0 ? StepState.complete : StepState.indexed,
            content: Column(
              children: [
                TextField(
                  controller: _titleCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'What is the problem?',
                    hintText: 'Example: I keep missing deadlines',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _descCtrl,
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'More details (optional)',
                  ),
                ),
              ],
            ),
          ),
          Step(
            title: const Text('Find the causes'),
            isActive: _step >= 1,
            state: _step > 1 ? StepState.complete : StepState.indexed,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Why is this happening? Add each reason.'),
                _inputRow(_causeCtrl, 'A possible cause', _addCause),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (var i = 0; i < _causes.length; i++)
                      InputChip(
                        label: Text(_causes[i]),
                        onDeleted: () => setState(() => _causes.removeAt(i)),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Step(
            title: const Text('Compare solutions'),
            isActive: _step >= 2,
            state: _step > 2 ? StepState.complete : StepState.indexed,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _solutionCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'An idea to fix it',
                  ),
                ),
                Text('How much would it help? ${_impact.round()} / 5'),
                Slider(
                  value: _impact,
                  min: 1,
                  max: 5,
                  divisions: 4,
                  label: _impact.round().toString(),
                  onChanged: (v) => setState(() => _impact = v),
                ),
                Text('How hard is it? ${_effort.round()} / 5'),
                Slider(
                  value: _effort,
                  min: 1,
                  max: 5,
                  divisions: 4,
                  label: _effort.round().toString(),
                  onChanged: (v) => setState(() => _effort = v),
                ),
                FilledButton.tonalIcon(
                  onPressed: _addSolution,
                  icon: const Icon(Icons.add),
                  label: const Text('Add solution'),
                ),
                const SizedBox(height: 8),
                for (var i = 0; i < _solutions.length; i++)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: i == _bestIndex()
                        ? Icon(Icons.star, color: scheme.primary)
                        : const Icon(Icons.lightbulb_outline),
                    title: Text(_solutions[i].text),
                    subtitle: Text(
                      'Help ${_solutions[i].impact}, effort '
                      '${_solutions[i].effort}, score '
                      '${_solutions[i].score.toStringAsFixed(1)}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => _removeSolution(i),
                    ),
                  ),
                if (_solutions.isNotEmpty)
                  const Text(
                    'The star marks the best score: the biggest help for the '
                    'least effort.',
                  ),
              ],
            ),
          ),
          Step(
            title: const Text('Make an action plan'),
            isActive: _step >= 3,
            state: StepState.indexed,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Pick the solution you will try:'),
                for (var i = 0; i < _solutions.length; i++)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      _chosen == i
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color: scheme.primary,
                    ),
                    title: Text(_solutions[i].text),
                    onTap: () => setState(() {
                      _chosen = i;
                      _pickedByUser = true;
                    }),
                  ),
                const Divider(),
                const Text('Break it into small steps:'),
                _inputRow(_stepCtrl, 'An action step', _addActionStep),
                for (var i = 0; i < _steps.length; i++)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      radius: 12,
                      child: Text('${i + 1}',
                          style: const TextStyle(fontSize: 12)),
                    ),
                    title: Text(_steps[i]),
                    trailing: IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(() => _steps.removeAt(i)),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
