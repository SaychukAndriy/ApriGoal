import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n_ext.dart';
import '../models/goal_model.dart';
import '../repository/goals_repository.dart';

class CreateGoalScreen extends StatefulWidget {
  const CreateGoalScreen({super.key});

  @override
  State<CreateGoalScreen> createState() => _CreateGoalScreenState();
}

class _CreateGoalScreenState extends State<CreateGoalScreen> {
  final GoalsRepository _repo = GoalsRepository();
  final _title = TextEditingController();
  final _desc = TextEditingController();
  final _target = TextEditingController();
  final _unit = TextEditingController();
  GoalType _type = GoalType.weight;
  DateTime _deadline = DateTime.now().add(const Duration(days: 30));
  bool _saving = false;
  bool _unitInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_unitInitialized) {
      _unit.text = _unitForType(_type, context.l10n);
      _unitInitialized = true;
    }
  }

  String _unitForType(GoalType type, AppLocalizations l10n) {
    return switch (type) {
      GoalType.weight => l10n.createGoalUnitKg,
      GoalType.calories => l10n.createGoalUnitKcal,
      GoalType.workout => l10n.createGoalUnitTimes,
      GoalType.water => l10n.createGoalUnitGlasses,
      GoalType.custom => l10n.createGoalUnitCustom,
    };
  }

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    _target.dispose();
    _unit.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final t = double.tryParse(_target.text.replaceAll(',', '.'));
    if (_title.text.trim().isEmpty || t == null || t <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.createGoalValidation)),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await _repo.addGoal(
        GoalModel(
          id: '',
          title: _title.text.trim(),
          description: _desc.text.trim(),
          targetValue: t,
          currentValue: 0,
          unit: _unit.text.trim(),
          deadline: _deadline,
          createdAt: DateTime.now(),
          isCompleted: false,
          goalType: _type,
        ),
      );
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.goalsErrorPrefix('$e'))),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: ApriGoalColors.background,
      appBar: AppBar(title: Text(l10n.createGoalTitle)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SegmentedButton<GoalType>(
            segments: [
              ButtonSegment(
                value: GoalType.weight,
                label: Text(l10n.createGoalTypeWeight),
              ),
              ButtonSegment(
                value: GoalType.calories,
                label: Text(l10n.createGoalTypeCalories),
              ),
              ButtonSegment(
                value: GoalType.workout,
                label: Text(l10n.createGoalTypeWorkout),
              ),
              ButtonSegment(
                value: GoalType.water,
                label: Text(l10n.createGoalTypeWater),
              ),
              ButtonSegment(
                value: GoalType.custom,
                label: Text(l10n.createGoalTypeCustom),
              ),
            ],
            selected: {_type},
            onSelectionChanged: (s) {
              setState(() {
                _type = s.first;
                _unit.text = _unitForType(_type, l10n);
              });
            },
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _title,
            decoration: InputDecoration(labelText: l10n.createGoalNameLabel),
          ),
          TextField(
            controller: _desc,
            decoration: InputDecoration(labelText: l10n.createGoalDescriptionLabel),
          ),
          TextField(
            controller: _target,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: l10n.createGoalTargetLabel),
          ),
          TextField(
            controller: _unit,
            decoration: InputDecoration(labelText: l10n.createGoalUnitLabel),
          ),
          ListTile(
            title: Text(l10n.createGoalDeadline),
            subtitle: Text(
              '${_deadline.day.toString().padLeft(2, '0')}.'
              '${_deadline.month.toString().padLeft(2, '0')}.${_deadline.year}',
            ),
            onTap: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: _deadline,
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
              );
              if (d != null) setState(() => _deadline = d);
            },
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(l10n.createGoalSubmit),
          ),
        ],
      ),
    );
  }
}
