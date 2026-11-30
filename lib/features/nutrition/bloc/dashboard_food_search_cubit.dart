import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../recipes/models/food_item_model.dart';
import '../../recipes/repository/favourite_foods_repository.dart';
import '../../recipes/services/food_search_history.dart';
import '../../../core/l10n_codes.dart';
import '../../recipes/services/combined_food_service.dart';
import '../repository/nutrition_repository.dart';

enum DashboardFoodSearchTab { all, products, dishes, recipes }

class DashboardFoodSearchState {
  const DashboardFoodSearchState({
    this.activeTab = DashboardFoodSearchTab.all,
    this.query = '',
    this.loadingRemote = false,
    this.remoteHits = const [],
    this.remoteEmptyMessage,
    this.history = const [],
    this.frequentFoods = const [],
    this.favourites = const [],
    this.savedDishes = const [],
    this.favouriteIds = const {},
  });

  final DashboardFoodSearchTab activeTab;
  final String query;
  final bool loadingRemote;
  final List<FoodItemModel> remoteHits;
  final String? remoteEmptyMessage;
  final List<String> history;
  final List<FoodItemModel> frequentFoods;
  final List<FoodItemModel> favourites;
  final List<FoodItemModel> savedDishes;
  final Set<String> favouriteIds;

  DashboardFoodSearchState copyWith({
    DashboardFoodSearchTab? activeTab,
    String? query,
    bool? loadingRemote,
    List<FoodItemModel>? remoteHits,
    String? remoteEmptyMessage,
    List<String>? history,
    List<FoodItemModel>? frequentFoods,
    List<FoodItemModel>? favourites,
    List<FoodItemModel>? savedDishes,
    Set<String>? favouriteIds,
    bool clearRemoteMessage = false,
  }) {
    return DashboardFoodSearchState(
      activeTab: activeTab ?? this.activeTab,
      query: query ?? this.query,
      loadingRemote: loadingRemote ?? this.loadingRemote,
      remoteHits: remoteHits ?? this.remoteHits,
      remoteEmptyMessage: clearRemoteMessage
          ? null
          : (remoteEmptyMessage ?? this.remoteEmptyMessage),
      history: history ?? this.history,
      frequentFoods: frequentFoods ?? this.frequentFoods,
      favourites: favourites ?? this.favourites,
      savedDishes: savedDishes ?? this.savedDishes,
      favouriteIds: favouriteIds ?? this.favouriteIds,
    );
  }
}

class DashboardFoodSearchCubit extends Cubit<DashboardFoodSearchState> {
  DashboardFoodSearchCubit({
    required DateTime selectedDate,
    required CombinedFoodService combinedFood,
    required NutritionRepository nutritionRepository,
    required FavouriteFoodsRepository favouritesRepository,
  })  : _date = DateTime(selectedDate.year, selectedDate.month, selectedDate.day),
        _combined = combinedFood,
        _nutrition = nutritionRepository,
        _favourites = favouritesRepository,
        super(const DashboardFoodSearchState());

  final DateTime _date;
  final CombinedFoodService _combined;
  final NutritionRepository _nutrition;
  final FavouriteFoodsRepository _favourites;

  Timer? _debounce;

  Future<void> bootstrap() async {
    try {
      final history = await FoodSearchHistory.load();
      final favs = await _favourites.loadFavouriteItems();
      final ids = await _favourites.loadFavouriteIds();
      final dishes = await _nutrition.listSavedCustomDishes();
      final frequent = await _nutrition.getFrequentFoods();
      emit(state.copyWith(
        history: history,
        frequentFoods: frequent,
        favourites: favs,
        favouriteIds: ids,
        savedDishes: dishes,
      ));
    } on Object catch (e) {
      debugPrint('DashboardFoodSearch bootstrap: $e');
      emit(state.copyWith(
        history: const [],
        frequentFoods: const [],
        favourites: const [],
        favouriteIds: const {},
        savedDishes: const [],
      ));
    }
  }

  void setTab(DashboardFoodSearchTab tab) {
    emit(state.copyWith(activeTab: tab, clearRemoteMessage: true));
    _scheduleRemoteSearch();
  }

  void setQuery(String raw) {
    _debounce?.cancel();
    emit(state.copyWith(query: raw, clearRemoteMessage: true));
    if (raw.trim().length < 2) {
      emit(state.copyWith(
        loadingRemote: false,
        remoteHits: const [],
        clearRemoteMessage: true,
      ));
      return;
    }
    final skipRemote = state.activeTab == DashboardFoodSearchTab.dishes ||
        state.activeTab == DashboardFoodSearchTab.recipes;
    if (skipRemote) {
      emit(state.copyWith(
        loadingRemote: false,
        remoteHits: const [],
        clearRemoteMessage: true,
      ));
      return;
    }
    emit(state.copyWith(loadingRemote: true));
    _debounce = Timer(const Duration(milliseconds: 800), () {
      _runRemoteSearch(raw.trim());
    });
  }

  void applyChipQuery(String term) {
    emit(state.copyWith(query: term));
    setQuery(term);
  }

  Future<void> _scheduleRemoteSearch() async {
    final q = state.query.trim();
    if (q.length < 2) return;
    emit(state.copyWith(loadingRemote: true));
    await _runRemoteSearch(q);
  }

  Future<void> _runRemoteSearch(String q) async {
    await FoodSearchHistory.recordQuery(q);
    final tab = state.activeTab;
    if (tab == DashboardFoodSearchTab.dishes ||
        tab == DashboardFoodSearchTab.recipes) {
      final hist = await FoodSearchHistory.load();
      if (!isClosed) {
        emit(state.copyWith(
          loadingRemote: false,
          remoteHits: const [],
          clearRemoteMessage: true,
          history: hist,
        ));
      }
      return;
    }

    _combined.clearFetchError();
    emit(state.copyWith(loadingRemote: true, remoteHits: const []));

    try {
      debugPrint('_runRemoteSearch query="$q" tab=$tab');
      final off = await _combined.searchFoods(q);
      debugPrint('_runRemoteSearch combined returned ${off.length}');
      List<FoodItemModel> merged;
      if (tab == DashboardFoodSearchTab.products) {
        merged = off;
      } else {
        final local =
            await _nutrition.searchCustomDishesForDate(_date, q);
        merged = [...off, ...local];
      }

      debugPrint('_runRemoteSearch merged=${merged.length}');
      if (merged.isNotEmpty) {
        debugPrint(
          '_runRemoteSearch first=${merged.first.name} img=${merged.first.imageUrl}',
        );
      }

      final msg = merged.isEmpty
          ? _combined.lastFetchError
          : null;

      if (!isClosed) {
        emit(state.copyWith(
          loadingRemote: false,
          remoteHits: merged,
          remoteEmptyMessage: msg,
          history: await FoodSearchHistory.load(),
        ));
      }
    } on Object catch (e, st) {
      debugPrint('_runRemoteSearch error: $e\n$st');
      if (!isClosed) {
        emit(state.copyWith(
          loadingRemote: false,
          remoteHits: const [],
          remoteEmptyMessage: kL10nLoadError,
          history: await FoodSearchHistory.load(),
        ));
      }
    }
  }

  Future<void> reloadFrequentFoods() async {
    try {
      final list = await _nutrition.getFrequentFoods();
      if (!isClosed) emit(state.copyWith(frequentFoods: list));
    } on Object catch (e) {
      debugPrint('Frequent foods error: $e');
    }
  }

  Future<void> refreshFavourites() async {
    try {
      final favs = await _favourites.loadFavouriteItems();
      final ids = await _favourites.loadFavouriteIds();
      emit(state.copyWith(favourites: favs, favouriteIds: ids));
    } on Object {}
  }

  Future<void> reloadSavedDishes() async {
    try {
      final dishes = await _nutrition.listSavedCustomDishes();
      emit(state.copyWith(savedDishes: dishes));
    } on Object {}
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
