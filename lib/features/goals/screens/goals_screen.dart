import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme.dart';
import '../../../l10n/l10n_ext.dart';
import '../models/goal_model.dart';
import '../repository/goals_repository.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  final GoalsRepository _repo = GoalsRepository();
  List<GoalModel> _goals = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final list = await _repo.getGoals();
      if (mounted) {
        setState(() {
          _goals = list;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.goalsErrorPrefix('$e'))),
        );
      }
    }
  }

  List<GoalModel> get _active =>
      _goals.where((g) => !g.isCompleted).toList();
  List<GoalModel> get _done => _goals.where((g) => g.isCompleted).toList();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: ApriGoalColors.background,
      appBar: AppBar(
        title: Text(l10n.goalsScreenTitle),
        bottom: TabBar(
          controller: _tabs,
          tabs: [
            Tab(text: l10n.goalsTabActive),
            Tab(text: l10n.goalsTabCompleted),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await context.push('/goals/create');
          await _load();
          if (mounted) _tabs.animateTo(0);
        },
        backgroundColor: ApriGoalColors.accent,
        child: const Icon(Icons.add),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabs,
              children: [
                _GoalList(goals: _active, repo: _repo, onChanged: _load),
                _GoalList(
                  goals: _done,
                  repo: _repo,
                  onChanged: _load,
                  completed: true,
                ),
              ],
            ),
    );
  }
}

class _GoalList extends StatelessWidget {
  const _GoalList({
    required this.goals,
    required this.repo,
    required this.onChanged,
    this.completed = false,
  });

  final List<GoalModel> goals;
  final GoalsRepository repo;
  final VoidCallback onChanged;
  final bool completed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (goals.isEmpty) {
      return Center(
        child: Text(
          completed ? l10n.goalsEmptyCompleted : l10n.goalsEmptyActive,
          style: const TextStyle(color: ApriGoalColors.textSecondary),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: goals.length,
      itemBuilder: (context, i) {
        final g = goals[i];
        return Card(
          child: ListTile(
            title: Text(g.title),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.goalsProgress(
                    g.currentValue.toStringAsFixed(1),
                    g.targetValue.toStringAsFixed(1),
                    g.unit,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: g.progress.clamp(0.0, 1.0),
                    minHeight: 8,
                    backgroundColor:
                        ApriGoalColors.primary.withValues(alpha: 0.12),
                    color: ApriGoalColors.primaryLight,
                  ),
                ),
              ],
            ),
            isThreeLine: true,
            trailing: PopupMenuButton<String>(
              onSelected: (v) async {
                if (v == 'del') {
                  await repo.deleteGoal(g.id);
                  onChanged();
                } else if (v == 'done' && !g.isCompleted) {
                  await repo.completeGoal(g.id);
                  onChanged();
                }
              },
              itemBuilder: (ctx) => [
                if (!g.isCompleted)
                  PopupMenuItem(
                    value: 'done',
                    child: Text(l10n.goalsMarkDone),
                  ),
                PopupMenuItem(
                  value: 'del',
                  child: Text(l10n.goalsDelete),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
