import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme.dart';
import '../../../l10n/l10n_ext.dart';
import '../../../l10n/meal_l10n.dart';
import '../../dashboard/bloc/dashboard_bloc.dart';
import '../models/recipe_item.dart';
import '../repository/nutrition_repository.dart';

const Color _tabIndicator = Color(0xFF2D5A27);

const List<String> _recipeEmojis = [
  '🥣', '🍗', '🍲', '🐟', '🥞', '🥗', '🥪', '🍛', '🧀', '🥤',
];

String _emojiForRecipe(RecipeItem r) {
  final i = kSampleRecipes.indexWhere((e) => e.id == r.id);
  if (i < 0) return '🍽️';
  return _recipeEmojis[i % _recipeEmojis.length];
}

class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({super.key, required this.recipeId});

  final String recipeId;

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _repo = NutritionRepository();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _showAddToDiarySheet(RecipeItem r) async {
    final hostContext = context;
    final hostL10n = context.l10n;
    var mealType = MealTypes.breakfast;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final l10n = sheetContext.l10n;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: StatefulBuilder(
              builder: (modalContext, setModal) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.addToDiaryTitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      r.name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: ApriGoalColors.textSecondary),
                    ),
                    const SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          l10n.mealTypeLabel,
                          style:
                              Theme.of(modalContext).textTheme.bodySmall?.copyWith(
                                    color: ApriGoalColors.textSecondary,
                                  ),
                        ),
                      ),
                    ),
                    DropdownButton<String>(
                      isExpanded: true,
                      value: mealType,
                      items: [
                        DropdownMenuItem(
                          value: MealTypes.breakfast,
                          child: Text(l10n.mealLabel(MealTypes.breakfast)),
                        ),
                        DropdownMenuItem(
                          value: MealTypes.lunch,
                          child: Text(l10n.mealLabel(MealTypes.lunch)),
                        ),
                        DropdownMenuItem(
                          value: MealTypes.dinner,
                          child: Text(l10n.mealLabel(MealTypes.dinner)),
                        ),
                        DropdownMenuItem(
                          value: MealTypes.snack,
                          child: Text(l10n.mealLabel(MealTypes.snack)),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setModal(() => mealType = v);
                      },
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: () async {
                        try {
                          await _repo.addRecipeEntry(
                            mealType: mealType,
                            recipe: r,
                          );
                          if (!mounted) return;
                          Navigator.pop(sheetContext);
                          if (!mounted) return;
                          hostContext.read<DashboardBloc>().add(
                                DashboardLoadRequested(
                                  locale: Localizations.localeOf(hostContext),
                                ),
                              );
                          ScaffoldMessenger.of(hostContext).showSnackBar(
                            SnackBar(content: Text(hostL10n.addedToDiary)),
                          );
                        } catch (e) {
                          if (!sheetContext.mounted) return;
                          ScaffoldMessenger.of(sheetContext).showSnackBar(
                            SnackBar(content: Text('$e')),
                          );
                        }
                      },
                      child: Text(l10n.add),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
    if (!mounted) return;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = recipeById(widget.recipeId);
    if (r == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.recipeTitle)),
        body: Center(child: Text(l10n.recipeNotFound)),
      );
    }

    final emoji = _emojiForRecipe(r);
    final gradColors = [
      r.placeholderColor.withValues(alpha: 0.95),
      r.placeholderColor.withValues(alpha: 0.45),
    ];

    return Scaffold(
      backgroundColor: ApriGoalColors.background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SafeArea(
            bottom: false,
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: () => context.pop(),
                ),
              ],
            ),
          ),
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(20),
            ),
            child: Container(
              height: 220,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: gradColors,
                ),
              ),
              child: Center(
                child: Text(
                  emoji,
                  style: const TextStyle(fontSize: 88),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  r.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 22,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.recipeMacrosLine(
                    '${r.calories}',
                    '${r.proteins}',
                    '${r.fats}',
                    '${r.carbs}',
                  ),
                  style: const TextStyle(
                    fontSize: 15,
                    color: ApriGoalColors.textSecondary,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          TabBar(
            controller: _tabController,
            indicatorColor: _tabIndicator,
            indicatorWeight: 3,
            labelColor: ApriGoalColors.textPrimary,
            unselectedLabelColor: ApriGoalColors.textSecondary,
            labelStyle: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
            tabs: [
              Tab(text: l10n.ingredientsTab),
              Tab(text: l10n.cookingTab),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  children: [
                    for (final line in r.ingredients)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Icon(
                                Icons.fiber_manual_record,
                                size: 8,
                                color: ApriGoalColors.primary,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                line,
                                style: const TextStyle(
                                  fontSize: 15,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  children: [
                    for (var i = 0; i < r.steps.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 16,
                              backgroundColor: ApriGoalColors.primary,
                              foregroundColor: Colors.white,
                              child: Text(
                                '${i + 1}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                r.steps[i],
                                style: const TextStyle(
                                  fontSize: 15,
                                  height: 1.45,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              16,
              8,
              16,
              8 + MediaQuery.paddingOf(context).bottom,
            ),
            decoration: const BoxDecoration(
              color: ApriGoalColors.surface,
              boxShadow: [
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 8,
                  offset: Offset(0, -2),
                ),
              ],
            ),
            child: FilledButton(
              onPressed: () => _showAddToDiarySheet(r),
              child: Text(l10n.addToDiaryTitle),
            ),
          ),
        ],
      ),
    );
  }
}
