import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n_codes.dart';
import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n_ext.dart';
import '../../nutrition/repository/nutrition_repository.dart';
import '../../nutrition/widgets/nutrition_legacy_tabs.dart';
import '../bloc/recipes_search_cubit.dart';
import '../models/food_item_model.dart';
import '../repository/favourite_foods_repository.dart';
import '../services/combined_food_service.dart';
import '../services/local_food_service.dart';
import '../services/open_food_facts_service.dart';

const Color _tabIndicator = Color(0xFF2D5A27);
const Color _bg = Color(0xFFFAFAF8);
const Color _recipeLeadingGreen = Color(0xFF2D5A27);

/// Статичний каталог для вкладки «Рецепти» (поки без детальних екранів).
const List<Map<String, Object>> _recipesCatalogMeta = [
  {'kcal': 320, 'time': '10 хв', 'emoji': '🥣'},
  {'kcal': 480, 'time': '30 хв', 'emoji': '🍗'},
  {'kcal': 180, 'time': '60 хв', 'emoji': '🍲'},
  {'kcal': 280, 'time': '25 хв', 'emoji': '🥗'},
  {'kcal': 220, 'time': '15 хв', 'emoji': '🍳'},
  {'kcal': 350, 'time': '20 хв', 'emoji': '🐟'},
  {'kcal': 290, 'time': '15 хв', 'emoji': '🥗'},
  {'kcal': 380, 'time': '45 хв', 'emoji': '🥟'},
  {'kcal': 310, 'time': '20 хв', 'emoji': '🥞'},
  {'kcal': 250, 'time': '25 хв', 'emoji': '🍗'},
];

List<({String name, int kcal, String time, String emoji})> _recipesCatalog(
  AppLocalizations l10n,
) {
  final names = [
    l10n.recipesCatalogOatmealBerries,
    l10n.recipesCatalogChickenBulgur,
    l10n.recipesCatalogBorscht,
    l10n.recipesCatalogBuckwheatVeg,
    l10n.recipesCatalogVeggieOmelet,
    l10n.recipesCatalogBakedSalmon,
    l10n.recipesCatalogCaesarSalad,
    l10n.recipesCatalogCheeseVarenyky,
    l10n.recipesCatalogSyrniki,
    l10n.recipesCatalogGrilledChicken,
  ];
  return List.generate(_recipesCatalogMeta.length, (i) {
    final m = _recipesCatalogMeta[i];
    return (
      name: names[i],
      kcal: m['kcal']! as int,
      time: m['time']! as String,
      emoji: m['emoji']! as String,
    );
  });
}

class RecipesScreen extends StatefulWidget {
  const RecipesScreen({super.key});

  @override
  State<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends State<RecipesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  late TextEditingController _productSearch;
  final _nutritionRepo = NutritionRepository();

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _productSearch = TextEditingController();
    _tabs.addListener(_onTabChanged);
  }

  void _createDish() {
    if (!mounted) return;
    context.push('/nutrition/create-dish');
  }

  void _onTabChanged() {
    if (_tabs.indexIsChanging) return;
    setState(() {});
  }

  @override
  void dispose() {
    _tabs.removeListener(_onTabChanged);
    _tabs.dispose();
    _productSearch.dispose();
    super.dispose();
  }

  void _openFoodDetail(FoodItemModel food) {
    context.push('/nutrition/food', extra: food).then((_) {
      if (mounted) {
        context.read<RecipesSearchCubit>().refreshFavourites();
        context.read<RecipesSearchCubit>().reloadFrequentFoods();
      }
    });
  }

  /// Глобальний пошук: синхронізує вкладку «Рецепти» та фільтр «Все» під час активного запиту.
  void _applyGlobalSearchInput(BuildContext context, String raw) {
    final cubit = context.read<RecipesSearchCubit>();
    cubit.setQuery(raw);
    final trimmed = raw.trim();
    if (trimmed.length >= 2) {
      if (_tabs.index == 0) {
        _tabs.animateTo(1);
      }
      if (cubit.state.filter != FoodSearchFilter.all) {
        cubit.setFilter(FoodSearchFilter.all);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RecipesSearchCubit(
        combinedFood: CombinedFoodService(
          LocalFoodService(),
          OpenFoodFactsService(),
        ),
        nutritionRepository: _nutritionRepo,
        favouritesRepository: FavouriteFoodsRepository(),
      )..loadSidebarData(),
      child: Builder(
        builder: (context) {
          final l10n = context.l10n;
          return Scaffold(
            backgroundColor: _bg,
            appBar: AppBar(
              title: Text(l10n.recipesScreenTitle),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(48),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: TabBar(
                    controller: _tabs,
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    indicatorColor: _tabIndicator,
                    indicatorWeight: 3,
                    labelColor: ApriGoalColors.textPrimary,
                    unselectedLabelColor: ApriGoalColors.textSecondary,
                    labelStyle: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                    tabs: [
                      Tab(text: l10n.recipesTabMyDishes),
                      Tab(text: l10n.recipesTabRecipes),
                    ],
                  ),
                ),
              ),
            ),
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_tabs.index == 1) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: TextField(
                      controller: _productSearch,
                      onChanged: (t) =>
                          _applyGlobalSearchInput(context, t),
                      decoration: InputDecoration(
                        hintText: l10n.recipesSearchHint,
                        filled: true,
                        fillColor: const Color(0xFFF2F2F0),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        prefixIcon: const Padding(
                          padding: EdgeInsets.only(left: 8),
                          child: Icon(Icons.search_rounded,
                              color: ApriGoalColors.textHint),
                        ),
                      ),
                    ),
                  ),
                  BlocBuilder<RecipesSearchCubit, RecipesSearchState>(
                    buildWhen: (p, c) => p.filter != c.filter,
                    builder: (context, s) {
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _chip(context, FoodSearchFilter.all,
                                  l10n.recipesFilterAll, s.filter),
                              _chip(
                                  context,
                                  FoodSearchFilter.products,
                                  l10n.recipesFilterProducts,
                                  s.filter),
                              _chip(
                                  context,
                                  FoodSearchFilter.dishes,
                                  l10n.recipesFilterDishes,
                                  s.filter),
                              _chip(context, FoodSearchFilter.mine,
                                  l10n.recipesFilterMine, s.filter),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
                Expanded(
                  child: BlocBuilder<RecipesSearchCubit, RecipesSearchState>(
                    builder: (context, state) {
                      final recipesTab = _tabs.index == 1;
                      final activeGlobalSearch = recipesTab &&
                          state.query.trim().length >= 2;

                      if (activeGlobalSearch) {
                        if (state.loading) {
                          return const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFF2D5A27),
                            ),
                          );
                        }
                        if (state.results.isEmpty) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Text(
                                resolveCubitMessage(
                                      l10n, state.errorMessage) ??
                                    l10n.recipesNothingFound,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: ApriGoalColors.textSecondary,
                                ),
                              ),
                            ),
                          );
                        }
                        final items = state.results;
                        debugPrint(
                            'Recipes UI showing ${items.length} items');
                        return ListView.builder(
                          padding: const EdgeInsets.only(bottom: 100),
                          itemCount: items.length,
                          itemBuilder: (context, i) {
                            final item = items[i];
                            final fav = state.favouriteIds.contains(
                                FavouriteFoodsRepository.docIdForFood(
                                    item.id));
                            return FoodListTile(
                              item: item,
                              isFavourite: fav,
                              onTap: () => _openFoodDetail(item),
                              onAdd: () => _openFoodDetail(item),
                            );
                          },
                        );
                      }

                      return Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: recipesTab ? 16 : 0,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (recipesTab) ...[
                              if (state.frequentFoods.isNotEmpty) ...[
                                Padding(
                                  padding:
                                      const EdgeInsets.only(bottom: 8),
                                  child: Text(
                                    l10n.recipesFrequentSearches,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                ),
                                ...state.frequentFoods.map((item) {
                                  final fav = state.favouriteIds.contains(
                                      FavouriteFoodsRepository.docIdForFood(
                                          item.id));
                                  return FoodListTile(
                                    item: item,
                                    isFavourite: fav,
                                    onTap: () => _openFoodDetail(item),
                                    onAdd: () => _openFoodDetail(item),
                                  );
                                }),
                                const SizedBox(height: 16),
                              ],
                              if (state.history.isNotEmpty) ...[
                                Padding(
                                  padding:
                                      const EdgeInsets.only(bottom: 8),
                                  child: Text(
                                    l10n.recipesRecentSearches,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                ),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 4,
                                  children: [
                                    for (final h in state.history)
                                      ActionChip(
                                        label: Text(h),
                                        onPressed: () {
                                          _productSearch.text = h;
                                          _applyGlobalSearchInput(
                                              context, h);
                                          setState(() {});
                                        },
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                              ],
                              if (state.favourites.isNotEmpty) ...[
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Text(
                                    l10n.recipesFavourites,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                                ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxHeight: math.min(
                                      state.favourites.length * 76.0,
                                      240,
                                    ),
                                  ),
                                  child: ListView.separated(
                                    shrinkWrap: true,
                                    physics:
                                        const ClampingScrollPhysics(),
                                    itemCount: state.favourites.length,
                                    separatorBuilder: (_, _) =>
                                        const Divider(height: 1),
                                    itemBuilder: (context, i) {
                                      final f = state.favourites[i];
                                      return FoodListTile(
                                        item: f,
                                        isFavourite: true,
                                        onTap: () => _openFoodDetail(f),
                                        onAdd: () => _openFoodDetail(f),
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(height: 12),
                              ],
                            ],
                            Expanded(
                              child: TabBarView(
                                controller: _tabs,
                                children: [
                                  NutritionMyDishesTab(
                                    repository: _nutritionRepo,
                                    onCreateDish: _createDish,
                                  ),
                                  const _UkrainianRecipesListTab(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _chip(
    BuildContext context,
    FoodSearchFilter value,
    String label,
    FoodSearchFilter selected,
  ) {
    final sel = selected == value;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: FilterChip(
        label: Text(label),
        selected: sel,
        onSelected: (_) =>
            context.read<RecipesSearchCubit>().setFilter(value),
        selectedColor: ApriGoalColors.primary.withValues(alpha: 0.18),
        checkmarkColor: ApriGoalColors.primary,
      ),
    );
  }
}

class _UkrainianRecipesListTab extends StatelessWidget {
  const _UkrainianRecipesListTab();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final catalog = _recipesCatalog(l10n);
    return ListView.separated(
      padding: const EdgeInsets.only(top: 8, bottom: 100),
      itemCount: catalog.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final r = catalog[i];
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: _recipeLeadingGreen.withValues(alpha: 0.1),
            child: Text(r.emoji, style: const TextStyle(fontSize: 22)),
          ),
          title: Text(
            r.name,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(l10n.recipesCatalogKcalTime('${r.kcal}', r.time)),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.recipesComingSoon)),
            );
          },
        );
      },
    );
  }
}

class FoodListTile extends StatelessWidget {
  const FoodListTile({
    super.key,
    required this.item,
    required this.isFavourite,
    required this.onTap,
    required this.onAdd,
  });

  final FoodItemModel item;
  final bool isFavourite;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                    ? Image.network(
                        item.imageUrl!,
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            Container(
                          width: 56,
                          height: 56,
                          color: Colors.grey[200],
                          child: const Icon(
                            Icons.fastfood,
                            color: Colors.grey,
                            size: 28,
                          ),
                        ),
                      )
                    : Container(
                        width: 56,
                        height: 56,
                        color: Colors.grey[200],
                        child: const Icon(
                          Icons.fastfood,
                          color: Colors.grey,
                          size: 28,
                        ),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.subtitle(l10n),
                      style: const TextStyle(
                        fontSize: 13,
                        color: ApriGoalColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (isFavourite)
                const Padding(
                  padding: EdgeInsets.only(right: 4),
                  child: Icon(Icons.star_rounded,
                      color: Color(0xFFC8541A), size: 22),
                ),
              IconButton(
                onPressed: onAdd,
                style: IconButton.styleFrom(
                  backgroundColor: ApriGoalColors.primary.withValues(alpha: 0.12),
                  foregroundColor: ApriGoalColors.primary,
                ),
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
