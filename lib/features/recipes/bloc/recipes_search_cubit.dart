import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n_codes.dart';
import '../../nutrition/models/recipe_item.dart';
import '../../nutrition/repository/nutrition_repository.dart';
import '../models/food_item_model.dart';
import '../repository/favourite_foods_repository.dart';
import '../services/food_search_history.dart';
import '../services/combined_food_service.dart';

enum FoodSearchFilter { all, products, dishes, mine }

const Object _kUnset = Object();

class RecipesSearchState {
  const RecipesSearchState({
    this.query = '',
    this.filter = FoodSearchFilter.all,
    this.loading = false,
    this.results = const [],
    this.errorMessage,
    this.history = const [],
    this.frequentFoods = const [],
    this.favourites = const [],
    this.favouriteIds = const {},
  });

  final String query;
  final FoodSearchFilter filter;
  final bool loading;
  final List<FoodItemModel> results;
  final String? errorMessage;
  final List<String> history;
  final List<FoodItemModel> frequentFoods;
  final List<FoodItemModel> favourites;
  final Set<String> favouriteIds;

  RecipesSearchState copyWith({
    String? query,
    FoodSearchFilter? filter,
    bool? loading,
    List<FoodItemModel>? results,
    Object? errorMessage = _kUnset,
    List<String>? history,
    List<FoodItemModel>? frequentFoods,
    List<FoodItemModel>? favourites,
    Set<String>? favouriteIds,
  }) {
    return RecipesSearchState(
      query: query ?? this.query,
      filter: filter ?? this.filter,
      loading: loading ?? this.loading,
      results: results ?? this.results,
      errorMessage: identical(errorMessage, _kUnset)
          ? this.errorMessage
          : errorMessage as String?,
      history: history ?? this.history,
      frequentFoods: frequentFoods ?? this.frequentFoods,
      favourites: favourites ?? this.favourites,
      favouriteIds: favouriteIds ?? this.favouriteIds,
    );
  }
}

class RecipesSearchCubit extends Cubit<RecipesSearchState> {
  RecipesSearchCubit({
    required CombinedFoodService combinedFood,
    required NutritionRepository nutritionRepository,
    required FavouriteFoodsRepository favouritesRepository,
  })  : _combined = combinedFood,
        _nutrition = nutritionRepository,
        _favourites = favouritesRepository,
        super(const RecipesSearchState());

  final CombinedFoodService _combined;
  final NutritionRepository _nutrition;
  final FavouriteFoodsRepository _favourites;

  Timer? _debounce;

  Future<void> loadSidebarData() async {
    try {
      final h = await FoodSearchHistory.load();
      final favs = await _favourites.loadFavouriteItems();
      final ids = await _favourites.loadFavouriteIds();
      final frequent = await _nutrition.getFrequentFoods();
      emit(state.copyWith(
        history: h,
        frequentFoods: frequent,
        favourites: favs,
        favouriteIds: ids,
      ));
    } on Object catch (e) {
      debugPrint('RecipesSearch loadSidebarData: $e');
      emit(state.copyWith(
        history: const [],
        frequentFoods: const [],
        favourites: const [],
        favouriteIds: const {},
      ));
    }
  }

  void setFilter(FoodSearchFilter f) {
    emit(state.copyWith(filter: f));
    if (state.query.trim().length >= 2) {
      scheduleSearch(state.query);
    }
  }

  void setQuery(String q) {
    _debounce?.cancel();
    emit(state.copyWith(query: q, errorMessage: null));
    if (q.trim().length < 2) {
      emit(state.copyWith(
        loading: false,
        results: const [],
        errorMessage: null,
      ));
      return;
    }
    emit(state.copyWith(loading: true));
    _debounce = Timer(const Duration(milliseconds: 800), () {
      _runSearch(q.trim());
    });
  }

  void scheduleSearch(String q) => setQuery(q);

  Future<void> _runSearch(String q) async {
    debugPrint('_runSearch called with: $q');
    emit(state.copyWith(
      loading: true,
      results: const [],
      errorMessage: null,
    ));
    _combined.clearFetchError();
    await FoodSearchHistory.recordQuery(q);

    try {
      final filter = state.filter;
      final offFuture = (filter == FoodSearchFilter.products ||
              filter == FoodSearchFilter.all)
          ? _combined.searchFoods(q)
          : Future<List<FoodItemModel>>.value(const []);

      final customFuture = (filter == FoodSearchFilter.mine ||
              filter == FoodSearchFilter.all)
          ? _nutrition.searchTodayCustomDishes(q)
          : Future<List<FoodItemModel>>.value(const []);

      final recipesFuture = (filter == FoodSearchFilter.dishes ||
              filter == FoodSearchFilter.all)
          ? Future<List<FoodItemModel>>.value(_searchSampleRecipes(q))
          : Future<List<FoodItemModel>>.value(const []);

      final results = await Future.wait([offFuture, customFuture, recipesFuture]);
      final merged = <FoodItemModel>[
        ...results[0],
        ...results[1],
        ...results[2],
      ];

      debugPrint(
        '_runSearch merged=${merged.length} '
        '(api=${results[0].length} custom=${results[1].length} recipes=${results[2].length})',
      );
      if (merged.isNotEmpty) {
        debugPrint(
          '_runSearch first: ${merged.first.name} '
          'imageUrl=${merged.first.imageUrl}',
        );
      }

      final emptyMessage = merged.isEmpty
          ? _combined.lastFetchError
          : null;

      if (!isClosed) {
        emit(state.copyWith(
          loading: false,
          results: merged,
          errorMessage: emptyMessage,
          history: await FoodSearchHistory.load(),
        ));
      }
    } on Object catch (e, st) {
      debugPrint('_runSearch error: $e\n$st');
      if (!isClosed) {
        emit(state.copyWith(
          loading: false,
          results: const [],
          errorMessage: kL10nLoadError,
        ));
      }
    }
  }

  List<FoodItemModel> _searchSampleRecipes(String query) {
    final q = query.toLowerCase();
    final out = <FoodItemModel>[];
    for (final r in kSampleRecipes) {
      if (r.name.toLowerCase().contains(q)) {
        out.add(
          FoodItemModel.fromRecipeItem(
            id: 'recipe_${r.id}',
            name: r.name,
            calories: r.calories,
            proteins: r.proteins,
            fats: r.fats,
            carbs: r.carbs,
          ),
        );
      }
    }
    return out;
  }

  Future<void> reloadFrequentFoods() async {
    try {
      final foods = await _nutrition.getFrequentFoods();
      if (!isClosed) emit(state.copyWith(frequentFoods: foods));
    } on Object catch (e) {
      debugPrint('Frequent foods error: $e');
    }
  }

  Future<void> refreshFavourites() async {
    final favs = await _favourites.loadFavouriteItems();
    final ids = await _favourites.loadFavouriteIds();
    emit(state.copyWith(favourites: favs, favouriteIds: ids));
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
