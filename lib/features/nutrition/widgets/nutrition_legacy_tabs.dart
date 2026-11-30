import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme.dart';
import '../../../l10n/l10n_ext.dart';
import '../../recipes/models/food_item_model.dart';
import '../repository/nutrition_repository.dart';

const Color _searchFill = Color(0xFFF2F2F0);

class NutritionMyDishesTab extends StatefulWidget {
  const NutritionMyDishesTab({
    super.key,
    required this.repository,
    this.onCreateDish,
  });

  final NutritionRepository repository;
  final VoidCallback? onCreateDish;

  @override
  State<NutritionMyDishesTab> createState() => _NutritionMyDishesTabState();
}

class _NutritionMyDishesTabState extends State<NutritionMyDishesTab> {
  late TextEditingController _myDishesQuery;

  @override
  void initState() {
    super.initState();
    _myDishesQuery = TextEditingController();
  }

  @override
  void dispose() {
    _myDishesQuery.dispose();
    super.dispose();
  }

  InputDecoration _searchDecoration({required String hint}) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: _searchFill,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: ApriGoalColors.primary, width: 1.2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      prefixIcon: const Padding(
        padding: EdgeInsets.only(left: 4),
        child: Text('🔍', style: TextStyle(fontSize: 18)),
      ),
      prefixIconConstraints: const BoxConstraints(minWidth: 40),
    );
  }

  @override
  Widget build(BuildContext context) {
    const accentGreen = Color(0xFF2D5A27);
    const accentOrange = Color(0xFFC8541A);

    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: TextField(
            controller: _myDishesQuery,
            onChanged: (_) => setState(() {}),
            decoration: _searchDecoration(hint: l10n.searchMyDishesHint).copyWith(
              suffixIcon: widget.onCreateDish != null
                  ? IconButton(
                      tooltip: l10n.createDishTooltip,
                      onPressed: widget.onCreateDish,
                      icon: const Icon(Icons.add),
                      color: accentGreen,
                    )
                  : null,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: StreamBuilder<List<FoodItemModel>>(
            stream: widget.repository.watchCustomDishes(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      l10n.loadErrorWithDetail('${snapshot.error}'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: ApriGoalColors.textSecondary,
                      ),
                    ),
                  ),
                );
              }
              if (!snapshot.hasData) {
                return const Center(
                  child: CircularProgressIndicator(color: accentGreen),
                );
              }
              var list = snapshot.data!;
              final q = _myDishesQuery.text.trim().toLowerCase();
              if (q.isNotEmpty) {
                list = list
                    .where((e) => e.name.toLowerCase().contains(q))
                    .toList();
              }
              list = List<FoodItemModel>.from(list);
              list.sort((a, b) => a.name
                  .toLowerCase()
                  .compareTo(b.name.toLowerCase()));
              if (list.isEmpty) {
                if (q.isNotEmpty) {
                  return ListView(
                    padding: const EdgeInsets.only(bottom: 100),
                    children: [
                      const SizedBox(height: 48),
                      Center(
                        child: Text(
                          l10n.nothingFound,
                          style: const TextStyle(
                            fontSize: 16,
                            color: ApriGoalColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  );
                }
                return LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: 100),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.restaurant_menu,
                                  size: 64, color: Colors.grey[300]),
                              const SizedBox(height: 16),
                              Text(
                                l10n.noDishesYet,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                l10n.createFirstDishHint,
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.grey[400]),
                              ),
                              const SizedBox(height: 24),
                              ElevatedButton.icon(
                                onPressed: () => context
                                    .push('/nutrition/create-dish'),
                                icon: const Icon(Icons.add),
                                label: Text(l10n.createDishTitle),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: accentGreen,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.only(bottom: 100),
                itemCount: list.length,
                itemBuilder: (context, i) {
                  final item = list[i];
                  return _MyCustomDishTile(
                    item: item,
                    accentGreen: accentGreen,
                    accentOrange: accentOrange,
                    onTap: () =>
                        context.push('/nutrition/food', extra: item),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _MyCustomDishTile extends StatelessWidget {
  const _MyCustomDishTile({
    required this.item,
    required this.accentGreen,
    required this.accentOrange,
    required this.onTap,
  });

  final FoodItemModel item;
  final Color accentGreen;
  final Color accentOrange;
  final VoidCallback onTap;

  String _initialLetter(String name) {
    final t = name.trim();
    if (t.isEmpty) return '?';
    return t[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final kcal = item.kcalPer100g ?? 0;
    final subtitle = l10n.kcalPer100g(kcal.toStringAsFixed(0));

    Widget? badge;
    if (item.source == 'apri_created') {
      badge = Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: accentGreen.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          'Apri',
          style: TextStyle(
            fontSize: 11,
            color: accentGreen,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    } else if (item.source == 'manual') {
      badge = Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: accentOrange.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          l10n.foodDetailSourceManual,
          style: TextStyle(
            fontSize: 11,
            color: accentOrange,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Ink(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              leading: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: accentGreen.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(
                    _initialLetter(item.name),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: accentGreen,
                    ),
                  ),
                ),
              ),
              title: Text(
                item.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
              subtitle: Text(
                subtitle,
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (badge != null) ...[
                    badge,
                    const SizedBox(width: 8),
                  ],
                  Icon(Icons.chevron_right, color: Colors.grey[400]),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
