import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n_codes.dart';
import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n_ext.dart';
import '../../../l10n/meal_l10n.dart';
import '../../recipes/models/food_item_model.dart';
import '../../recipes/repository/favourite_foods_repository.dart';
import '../../recipes/screens/food_detail_screen.dart';
import '../../recipes/services/combined_food_service.dart';
import '../../recipes/services/local_food_service.dart';
import '../../recipes/services/open_food_facts_service.dart';
import '../bloc/dashboard_food_search_cubit.dart';
import '../models/recipe_item.dart';
import '../repository/nutrition_repository.dart';
import '../screens/create_dish_screen.dart';
import '../screens/manual_entry_screen.dart';
import 'nutrition_food_list_tile.dart';
import 'quick_add_bottom_sheet.dart';

/// Повноекранний пошук їжі з головної (кнопка + у прийомі їжі).
class DashboardFoodSearchSheet {
  DashboardFoodSearchSheet._();

  static Future<void> open(
    BuildContext context, {
    required String mealType,
    required DateTime selectedDate,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => BlocProvider(
        create: (_) {
          final c = DashboardFoodSearchCubit(
            selectedDate: selectedDate,
            combinedFood: CombinedFoodService(
              LocalFoodService(),
              OpenFoodFactsService(),
            ),
            nutritionRepository: NutritionRepository(),
            favouritesRepository: FavouriteFoodsRepository(),
          );
          Future.microtask(() => c.bootstrap());
          return c;
        },
        child: DashboardFoodSearchPanel(
          mealType: mealType,
          selectedDate: selectedDate,
        ),
      ),
    );
  }
}

class DashboardFoodSearchPanel extends StatefulWidget {
  const DashboardFoodSearchPanel({
    super.key,
    required this.mealType,
    required this.selectedDate,
    this.pickIngredientMode = false,
    this.fullPage = false,
  });

  final String mealType;
  final DateTime selectedDate;
  final bool pickIngredientMode;
  /// Якщо true — контент для [Scaffold.body] без [DraggableScrollableSheet].
  final bool fullPage;

  @override
  State<DashboardFoodSearchPanel> createState() =>
      _DashboardFoodSearchPanelState();
}

class _DashboardFoodSearchPanelState extends State<DashboardFoodSearchPanel>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  late TextEditingController _search;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 4, vsync: this);
    _search = TextEditingController();
    _tabCtrl.addListener(_onTabTick);
  }

  void _onTabTick() {
    if (_tabCtrl.indexIsChanging) return;
    context.read<DashboardFoodSearchCubit>().setTab(
          DashboardFoodSearchTab.values[_tabCtrl.index],
        );
  }

  @override
  void dispose() {
    _tabCtrl.removeListener(_onTabTick);
    _tabCtrl.dispose();
    _search.dispose();
    super.dispose();
  }

  void _onQuickAddSnackbar(FoodItemModel item) {
    if (!mounted) return;
    final l10n = context.l10n;
    context.read<DashboardFoodSearchCubit>().reloadFrequentFoods();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          l10n.foodAddedToMeal(item.name, l10n.mealLabel(widget.mealType)),
        ),
        backgroundColor: const Color(0xFF2D5A27),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _toggleFavourite(FoodItemModel item, bool isFav) async {
    await FavouriteFoodsRepository().setFavourite(item, !isFav);
    if (mounted) context.read<DashboardFoodSearchCubit>().refreshFavourites();
  }

  void _openDetail(FoodItemModel item) {
    if (widget.pickIngredientMode) {
      if (!mounted) return;
      Navigator.of(context).pop(item);
      return;
    }
    context
        .push(
      '/nutrition/food',
      extra: FoodDetailScreenExtra(
        food: item,
        initialMealType: widget.mealType,
      ),
    )
        .then((_) {
      if (mounted) {
        context.read<DashboardFoodSearchCubit>().refreshFavourites();
        context.read<DashboardFoodSearchCubit>().reloadFrequentFoods();
      }
    });
  }

  FoodItemModel _recipeAsFood(RecipeItem r) {
    return FoodItemModel.fromRecipeItem(
      id: 'recipe_${r.id}',
      name: r.name,
      calories: r.calories,
      proteins: r.proteins,
      fats: r.fats,
      carbs: r.carbs,
    );
  }

  void Function(FoodItemModel food)? get _onPickIngredient =>
      widget.pickIngredientMode
          ? (FoodItemModel food) {
              if (!mounted) return;
              Navigator.of(context).pop(food);
            }
          : null;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final topInset = MediaQuery.paddingOf(context).top;

    final inner = Container(
      decoration: BoxDecoration(
        color: ApriGoalColors.surface,
        borderRadius: widget.fullPage
            ? BorderRadius.zero
            : const BorderRadius.vertical(top: Radius.circular(18)),
      ),
      child: Column(
        children: [
          if (!widget.fullPage) SizedBox(height: topInset > 0 ? 6 : 12),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: _search,
              builder: (context, val, _) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _search,
                        onChanged: (t) => context
                            .read<DashboardFoodSearchCubit>()
                            .setQuery(t),
                        decoration: InputDecoration(
                          hintText: l10n.searchHint,
                          filled: true,
                          fillColor: const Color(0xFFF2F2F0),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          prefixIcon: const Icon(Icons.search_rounded,
                              color: ApriGoalColors.textHint),
                          suffixIcon: IconButton(
                            onPressed: () {},
                            icon:
                                const Icon(Icons.qr_code_scanner_rounded),
                            color: ApriGoalColors.textHint,
                            tooltip: l10n.barcodeTooltip,
                          ),
                        ),
                      ),
                    ),
                    if (!widget.pickIngredientMode) ...[
                      const SizedBox(width: 4),
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert_rounded,
                            color: ApriGoalColors.textSecondary),
                        onSelected: (value) {
                          if (value == 'manual') {
                            context.push(
                              '/nutrition/manual-entry',
                              extra: ManualEntryScreenArgs(
                                mealType: widget.mealType,
                                selectedDate: widget.selectedDate,
                              ),
                            );
                          } else if (value == 'create_dish') {
                            context.push(
                              '/nutrition/create-dish',
                              extra: CreateDishScreenArgs(
                                mealType: widget.mealType,
                                selectedDate: widget.selectedDate,
                              ),
                            );
                          }
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: 'manual',
                            child: Text(l10n.manualEntry),
                          ),
                          PopupMenuItem(
                            value: 'create_dish',
                            child: Text(l10n.createCustomDish),
                          ),
                        ],
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
          TabBar(
            controller: _tabCtrl,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            indicatorColor: ApriGoalColors.primary,
            labelColor: ApriGoalColors.textPrimary,
            unselectedLabelColor: ApriGoalColors.textSecondary,
            labelStyle: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
            tabs: [
              Tab(text: l10n.tabAll),
              Tab(text: l10n.tabProducts),
              Tab(text: l10n.tabDishes),
              Tab(text: l10n.tabRecipes),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                BlocBuilder<DashboardFoodSearchCubit,
                    DashboardFoodSearchState>(
                  builder: (context, state) => _tabAll(context, state, l10n),
                ),
                BlocBuilder<DashboardFoodSearchCubit,
                    DashboardFoodSearchState>(
                  builder: (context, state) =>
                      _tabProducts(context, state, l10n),
                ),
                BlocBuilder<DashboardFoodSearchCubit,
                    DashboardFoodSearchState>(
                  builder: (context, state) => _tabDishes(context, state, l10n),
                ),
                BlocBuilder<DashboardFoodSearchCubit,
                    DashboardFoodSearchState>(
                  builder: (context, state) =>
                      _tabRecipes(context, state, l10n),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (widget.fullPage) {
      return inner;
    }

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.95,
      minChildSize: 0.55,
      maxChildSize: 0.95,
      builder: (context, _) => inner,
    );
  }

  Widget _tabAll(
    BuildContext context,
    DashboardFoodSearchState state,
    AppLocalizations l10n,
  ) {
    final q = state.query.trim();
    if (q.length >= 2) {
      if (state.loadingRemote) {
        return const Center(
          child: CircularProgressIndicator(color: Color(0xFF2D5A27)),
        );
      }
      if (state.remoteHits.isEmpty) {
        return Center(
          child: Text(
            resolveCubitMessage(l10n, state.remoteEmptyMessage) ??
                l10n.nothingFound,
            style: const TextStyle(color: ApriGoalColors.textSecondary),
            textAlign: TextAlign.center,
          ),
        );
      }
      return ListView.builder(
        padding: const EdgeInsets.only(bottom: 32),
        itemCount: state.remoteHits.length,
        itemBuilder: (context, i) {
          final item = state.remoteHits[i];
          final fav = NutritionFoodListTile.favouriteIdMatch(
              state.favouriteIds, item);
          return NutritionFoodListTile(
            item: item,
            isFavourite: fav,
            onTap: () => _openDetail(item),
            mealType: widget.mealType,
            selectedDate: widget.selectedDate,
            onPickForIngredient: _onPickIngredient,
            onQuickAdded: () => _onQuickAddSnackbar(item),
            onToggleFavourite: () => _toggleFavourite(item, fav),
          );
        },
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        if (state.frequentFoods.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              l10n.frequentSearches,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
          ),
          ...state.frequentFoods.map((item) {
            final fav = NutritionFoodListTile.favouriteIdMatch(
                state.favouriteIds, item);
            return NutritionFoodListTile(
              item: item,
              isFavourite: fav,
              onTap: () => _openDetail(item),
              mealType: widget.mealType,
              selectedDate: widget.selectedDate,
              onPickForIngredient: _onPickIngredient,
              onQuickAdded: () => _onQuickAddSnackbar(item),
              onToggleFavourite: () => _toggleFavourite(item, fav),
            );
          }),
          const SizedBox(height: 16),
        ],
        if (state.history.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              l10n.recentSearches,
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
                    _search.text = h;
                    context.read<DashboardFoodSearchCubit>().applyChipQuery(h);
                  },
                ),
            ],
          ),
          const SizedBox(height: 20),
        ],
        if (state.favourites.isNotEmpty) ...[
          Text(
            l10n.favourites,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
          ),
          const SizedBox(height: 8),
          ...state.favourites.map((item) {
            final fav = NutritionFoodListTile.favouriteIdMatch(
                state.favouriteIds, item);
            return NutritionFoodListTile(
              item: item,
              isFavourite: fav,
              onTap: () => _openDetail(item),
              mealType: widget.mealType,
              selectedDate: widget.selectedDate,
              onPickForIngredient: _onPickIngredient,
              onQuickAdded: () => _onQuickAddSnackbar(item),
              onToggleFavourite: () => _toggleFavourite(item, fav),
            );
          }),
        ],
        if (state.frequentFoods.isEmpty &&
            state.history.isEmpty &&
            state.favourites.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Text(
              l10n.searchEmptyHint,
              textAlign: TextAlign.center,
              style: const TextStyle(color: ApriGoalColors.textSecondary),
            ),
          ),
      ],
    );
  }

  Widget _tabProducts(
    BuildContext context,
    DashboardFoodSearchState state,
    AppLocalizations l10n,
  ) {
    final q = state.query.trim();
    if (q.length < 2) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l10n.productsMinChars,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: ApriGoalColors.textSecondary,
              fontSize: 15,
            ),
          ),
        ),
      );
    }
    if (state.loadingRemote) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF2D5A27)),
      );
    }
    final list = state.remoteHits;
    if (list.isEmpty) {
      return Center(
        child: Text(
          state.remoteEmptyMessage ?? l10n.nothingFound,
          style: const TextStyle(color: ApriGoalColors.textSecondary),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 32),
      itemCount: list.length,
      itemBuilder: (context, i) {
        final item = list[i];
        final fav =
            NutritionFoodListTile.favouriteIdMatch(state.favouriteIds, item);
        return NutritionFoodListTile(
          item: item,
          isFavourite: fav,
          onTap: () => _openDetail(item),
          mealType: widget.mealType,
          selectedDate: widget.selectedDate,
          onPickForIngredient: _onPickIngredient,
          onQuickAdded: () => _onQuickAddSnackbar(item),
          onToggleFavourite: () => _toggleFavourite(item, fav),
        );
      },
    );
  }

  Widget _tabDishes(
    BuildContext context,
    DashboardFoodSearchState state,
    AppLocalizations l10n,
  ) {
    final q = state.query.trim().toLowerCase();
    final list = q.isEmpty
        ? state.savedDishes
        : state.savedDishes
            .where((e) => e.name.toLowerCase().contains(q))
            .toList();
    if (list.isEmpty) {
      return Center(
        child: Text(
          q.isEmpty ? l10n.noSavedDishes : l10n.nothingFound,
          style: const TextStyle(color: ApriGoalColors.textSecondary),
          textAlign: TextAlign.center,
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 32),
      itemCount: list.length,
      itemBuilder: (context, i) {
        final item = list[i];
        final fav =
            NutritionFoodListTile.favouriteIdMatch(state.favouriteIds, item);
        return NutritionFoodListTile(
          item: item,
          isFavourite: fav,
          onTap: () => _openDetail(item),
          mealType: widget.mealType,
          selectedDate: widget.selectedDate,
          onPickForIngredient: _onPickIngredient,
          onQuickAdded: () => _onQuickAddSnackbar(item),
          onToggleFavourite: () => _toggleFavourite(item, fav),
        );
      },
    );
  }

  Widget _tabRecipes(
    BuildContext context,
    DashboardFoodSearchState state,
    AppLocalizations l10n,
  ) {
    final q = state.query.trim().toLowerCase();
    var recipes = kSampleRecipes.toList();
    if (q.isNotEmpty) {
      recipes =
          recipes.where((r) => r.name.toLowerCase().contains(q)).toList();
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 32),
      itemCount: recipes.length,
      itemBuilder: (context, i) {
        final r = recipes[i];
        return ListTile(
          title: Text(
            r.name,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(l10n.kcalPerServing('${r.calories}')),
          trailing: IconButton(
            onPressed: () {
              final food = _recipeAsFood(r);
              if (widget.pickIngredientMode) {
                if (!mounted) return;
                Navigator.of(context).pop(food);
                return;
              }
              QuickAddBottomSheet.show(
                context,
                food: food,
                mealType: widget.mealType,
                selectedDate: widget.selectedDate,
                onAdded: () => _onQuickAddSnackbar(food),
              );
            },
            icon: const Icon(Icons.add_rounded),
            color: ApriGoalColors.primary,
          ),
          onTap: () => _openDetail(_recipeAsFood(r)),
        );
      },
    );
  }
}
