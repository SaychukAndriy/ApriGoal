import '../../../core/l10n_codes.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../dashboard/repository/dashboard_repository.dart';
import '../../recipes/models/food_item_model.dart';
import '../../recipes/repository/favourite_foods_repository.dart';
import '../models/recipe_item.dart';

/// Результат копіювання прийому їжі між днями.
class CopyMealResult {
  const CopyMealResult({
    required this.daysWritten,
    required this.entriesPerDay,
    required this.sourceEmpty,
  });

  final int daysWritten;
  final int entriesPerDay;
  final bool sourceEmpty;
}

class NutritionRepository {
  NutritionRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  String _uid() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw StateError(kUserNotAuthorizedCode);
    return uid;
  }

  Future<List<Map<String, dynamic>>> getMealEntries(
    String mealType,
  ) async =>
      getMealEntriesForDate(DateTime.now(), mealType);

  Future<List<Map<String, dynamic>>> getMealEntriesForDate(
    DateTime date,
    String mealType,
  ) async {
    final uid = _uid();
    final dayId = DashboardRepository.todayDocId(date);
    final snap = await _db
        .collection('logs')
        .doc(uid)
        .collection('daily')
        .doc(dayId)
        .collection('meals')
        .doc(mealType)
        .get();
    final raw = snap.data()?['entries'];
    if (raw is! List) return [];
    return raw.map((e) {
      if (e is Map<String, dynamic>) return e;
      if (e is Map) return Map<String, dynamic>.from(e.cast<String, dynamic>());
      return <String, dynamic>{};
    }).where((m) => m.isNotEmpty).toList();
  }

  Future<int> totalCaloriesToday() async {
    var s = 0;
    for (final t in MealTypes.ordered) {
      for (final e in await getMealEntries(t)) {
        s += (e['calories'] as num?)?.round() ?? 0;
      }
    }
    return s;
  }

  Future<void> addRecipeEntry({
    required String mealType,
    required RecipeItem recipe,
  }) async {
    await addMealEntry(
      mealType: mealType,
      foodName: recipe.name,
      calories: recipe.calories,
      proteins: recipe.proteins,
      fats: recipe.fats,
      carbs: recipe.carbs,
    );
  }

  static const List<String> _mealDocIdsForSearch = [
    MealTypes.breakfast,
    MealTypes.snack,
    MealTypes.lunch,
    MealTypes.snack2,
    MealTypes.dinner,
    MealTypes.snack3,
  ];

  /// Унікальні страви з журналу за конкретний день (локальний пошук).
  Future<List<FoodItemModel>> searchCustomDishesForDate(
    DateTime date,
    String query,
  ) async {
    final q = query.trim().toLowerCase();
    if (q.length < 2) return [];
    final seen = <String>{};
    final out = <FoodItemModel>[];
    for (final t in _mealDocIdsForSearch) {
      for (final e in await getMealEntriesForDate(date, t)) {
        final name = (e['recipeName'] as String?)?.trim() ?? '';
        if (name.toLowerCase().contains(q)) {
          final key = '${name.toLowerCase()}_${e['calories']}';
          if (seen.add(key)) {
            out.add(FoodItemModel.fromMealEntry(foodName: name, e: e));
          }
        }
      }
    }
    return out;
  }

  /// Збережені користувачем страви за останні [daysBack] днів (унікальні за ключем назви + калорії).
  Future<List<FoodItemModel>> listSavedCustomDishes({
    int daysBack = 90,
  }) async {
    final today = DateTime.now();
    final seen = <String>{};
    final out = <FoodItemModel>[];
    for (var i = 0; i < daysBack; i++) {
      final d = DateTime(today.year, today.month, today.day)
          .subtract(Duration(days: i));
      for (final t in _mealDocIdsForSearch) {
        for (final e in await getMealEntriesForDate(d, t)) {
          final name = (e['recipeName'] as String?)?.trim() ?? '';
          if (name.isEmpty) continue;
          final key = '${name.toLowerCase()}_${e['calories']}';
          if (seen.add(key)) {
            out.add(FoodItemModel.fromMealEntry(foodName: name, e: e));
          }
        }
      }
    }
    out.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return out;
  }

  /// Зворісна сумісність: пошук по журналу за сьогоднішню дату.
  Future<List<FoodItemModel>> searchTodayCustomDishes(String query) async =>
      searchCustomDishesForDate(DateTime.now(), query);

  /// Запис у щоденник для обраної дати (документ дня як у [DashboardRepository]).
  Future<void> addMealEntryForDate({
    required DateTime date,
    required String mealType,
    required String foodName,
    required int calories,
    required int proteins,
    required int fats,
    required int carbs,
    int? grams,
  }) async {
    final uid = _uid();
    final dayId = DashboardRepository.todayDocId(date);
    final ref = _db
        .collection('logs')
        .doc(uid)
        .collection('daily')
        .doc(dayId)
        .collection('meals')
        .doc(mealType);

    final entry = <String, dynamic>{
      'recipeName': foodName,
      'calories': calories,
      'proteins': proteins,
      'fats': fats,
      'carbs': carbs,
      'addedAt': Timestamp.now(),
    };
    if (grams != null) {
      entry['grams'] = grams;
    }

    await ref.set(
      {
        'entries': FieldValue.arrayUnion([entry]),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  /// Довільний запис з AI / чату (без повного рецепту).
  Future<void> addMealEntry({
    required String mealType,
    required String foodName,
    required int calories,
    required int proteins,
    required int fats,
    required int carbs,
    int? grams,
  }) async {
    final uid = _uid();
    final dayId = DashboardRepository.todayDocId();
    final ref = _db
        .collection('logs')
        .doc(uid)
        .collection('daily')
        .doc(dayId)
        .collection('meals')
        .doc(mealType);

    final entry = <String, dynamic>{
      'recipeName': foodName,
      'calories': calories,
      'proteins': proteins,
      'fats': fats,
      'carbs': carbs,
      'addedAt': Timestamp.now(),
    };
    if (grams != null) {
      entry['grams'] = grams;
    }

    await ref.set(
      {
        'entries': FieldValue.arrayUnion([entry]),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  /// Збережені вручну страви: `users/{uid}/customDishes`.
  Stream<List<FoodItemModel>> watchCustomDishes() {
    return _db
        .collection('users')
        .doc(_uid())
        .collection('customDishes')
        .snapshots()
        .map((snap) {
      final out = snap.docs
          .map((d) => FoodItemModel.fromCustomDishDoc(d.id, d.data()))
          .toList();
      out.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return out;
    });
  }

  /// Документ однієї страви з [watchCustomDishes] (ккал та макроси на 100 г).
  Future<void> addManualCustomDish({
    required String name,
    required double kcalPer100g,
    required String unit,
    double? proteinPer100g,
    double? fatPer100g,
    double? carbsPer100g,
    double? sugar,
    double? saturatedFat,
    double? fiber,
    double? sodium,
    double? cholesterol,
    double? potassium,
  }) async {
    final data = <String, dynamic>{
      'name': name,
      'kcalPer100g': kcalPer100g,
      'unit': unit,
      'source': 'manual',
      'createdAt': FieldValue.serverTimestamp(),
    };
    void putIfNum(String key, double? v) {
      if (v != null) data[key] = v;
    }

    putIfNum('proteinPer100g', proteinPer100g);
    putIfNum('fatPer100g', fatPer100g);
    putIfNum('carbsPer100g', carbsPer100g);
    putIfNum('sugar', sugar);
    putIfNum('saturatedFat', saturatedFat);
    putIfNum('fiber', fiber);
    putIfNum('sodium', sodium);
    putIfNum('cholesterol', cholesterol);
    putIfNum('potassium', potassium);

    await _db
        .collection('users')
        .doc(_uid())
        .collection('customDishes')
        .add(data);
  }

  /// Конструктор власної страви з інгредієнтів.
  Future<void> addCustomDishConstructor({
    required String name,
    required double kcalPer100g,
    required double proteinPer100g,
    required double fatPer100g,
    required double carbsPer100g,
    required double totalWeightG,
    required int servings,
    required List<Map<String, dynamic>> ingredients,
  }) async {
    await _db.collection('users').doc(_uid()).collection('customDishes').add({
      'name': name,
      'kcalPer100g': kcalPer100g,
      'proteinPer100g': proteinPer100g,
      'fatPer100g': fatPer100g,
      'carbsPer100g': carbsPer100g,
      'totalWeightG': totalWeightG,
      'servings': servings,
      'ingredients': ingredients,
      'imageUrl': null,
      'source': 'custom_dish',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Оновлення історії використання продукту (лічильник + останній запис у щоденник).
  Future<void> trackFoodUsage(FoodItemModel food) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final docKey = FavouriteFoodsRepository.docIdForFood(food.id);
    await _db
        .collection('users')
        .doc(uid)
        .collection('foodHistory')
        .doc(docKey)
        .set(
      {
        'id': food.id,
        'name': food.name,
        'kcalPer100g': food.kcalPer100g,
        'proteinPer100g': food.proteinPer100g,
        'fatPer100g': food.fatPer100g,
        'carbsPer100g': food.carbsPer100g,
        'imageUrl': food.imageUrl,
        'source': food.source,
        'emoji': food.emoji,
        'usageCount': FieldValue.increment(1),
        'lastUsed': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  /// Найчастіші продукти за [usageCount] (Firebase).
  Future<List<FoodItemModel>> getFrequentFoods({int limit = 8}) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return [];
    try {
      final snap = await _db
          .collection('users')
          .doc(uid)
          .collection('foodHistory')
          .orderBy('usageCount', descending: true)
          .limit(limit)
          .get();
      return snap.docs.map((doc) {
        final d = doc.data();
        return FoodItemModel.fromFirestoreMap({
          'id': d['id'] as String? ?? '',
          'name': d['name'] as String? ?? '',
          'brand': d['brand'] as String?,
          'imageUrl': d['imageUrl'] as String?,
          'servingSize': d['servingSize'] as String? ?? '100г',
          'kcalPer100g': d['kcalPer100g'] as num?,
          'proteinPer100g': d['proteinPer100g'] as num?,
          'fatPer100g': d['fatPer100g'] as num?,
          'carbsPer100g': d['carbsPer100g'] as num?,
          'kcalPerPortion': d['kcalPerPortion'] as num?,
          'proteinPerPortion': d['proteinPerPortion'] as num?,
          'fatPerPortion': d['fatPerPortion'] as num?,
          'carbsPerPortion': d['carbsPerPortion'] as num?,
          'source': d['source'] as String? ?? 'history',
          if (d['emoji'] != null) 'emoji': d['emoji'],
        });
      }).toList();
    } on Object {
      return [];
    }
  }

  DocumentReference<Map<String, dynamic>> _mealDocRef(
    DateTime date,
    String mealType,
  ) {
    final uid = _uid();
    final dayId = DashboardRepository.todayDocId(date);
    return _db
        .collection('logs')
        .doc(uid)
        .collection('daily')
        .doc(dayId)
        .collection('meals')
        .doc(mealType);
  }

  /// Видалити запис їжі за індексом у масиві `entries`.
  Future<void> removeMealEntryAt({
    required DateTime date,
    required String mealType,
    required int entryIndex,
  }) async {
    final ref = _mealDocRef(date, mealType);
    await _db.runTransaction((transaction) async {
      final snap = await transaction.get(ref);
      final raw = snap.data()?['entries'];
      if (raw is! List) return;
      final list = List<dynamic>.from(raw);
      if (entryIndex < 0 || entryIndex >= list.length) return;
      list.removeAt(entryIndex);
      transaction.set(
        ref,
        {
          'entries': list,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    });
  }

  /// Змінити грами порції та перерахувати КБЖВ пропорційно.
  Future<void> updateMealEntryGramsAt({
    required DateTime date,
    required String mealType,
    required int entryIndex,
    required int newGrams,
  }) async {
    if (newGrams <= 0) {
      throw ArgumentError('newGrams має бути > 0');
    }
    final ref = _mealDocRef(date, mealType);
    await _db.runTransaction((transaction) async {
      final snap = await transaction.get(ref);
      final raw = snap.data()?['entries'];
      if (raw is! List) return;
      final list = List<dynamic>.from(raw);
      if (entryIndex < 0 || entryIndex >= list.length) return;
      final item = list[entryIndex];
      if (item is! Map) return;
      final m = Map<String, dynamic>.from(item);
      var oldG = (m['grams'] as num?)?.toDouble();
      if (oldG == null || oldG <= 0) oldG = 100;
      final ratio = newGrams / oldG;
      m['grams'] = newGrams;
      m['calories'] =
          (((m['calories'] as num?)?.toDouble() ?? 0) * ratio).round();
      m['proteins'] =
          (((m['proteins'] as num?)?.toDouble() ?? 0) * ratio).round();
      m['fats'] = (((m['fats'] as num?)?.toDouble() ?? 0) * ratio).round();
      m['carbs'] =
          (((m['carbs'] as num?)?.toDouble() ?? 0) * ratio).round();
      final fiberRaw = m['fiber'] ?? m['fibers'] ?? m['fibre'];
      if (fiberRaw is num) {
        m['fiber'] = (fiberRaw.toDouble() * ratio).round();
      }
      list[entryIndex] = m;
      transaction.set(
        ref,
        {
          'entries': list,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    });
  }

  static const int _maxCopyTargetDays = 90;

  Map<String, dynamic> _entryForCopy(Map<String, dynamic> e) {
    final name =
        (e['recipeName'] ?? e['title'] ?? e['food'] ?? 'Dish').toString();
    final entry = <String, dynamic>{
      'recipeName': name,
      'calories': (e['calories'] as num?)?.round() ?? 0,
      'proteins': (e['proteins'] as num?)?.round() ??
          (e['protein'] as num?)?.round() ??
          0,
      'fats':
          (e['fats'] as num?)?.round() ?? (e['fat'] as num?)?.round() ?? 0,
      'carbs':
          (e['carbs'] as num?)?.round() ?? (e['carb'] as num?)?.round() ?? 0,
      'addedAt': Timestamp.now(),
    };
    final grams = e['grams'];
    if (grams is num) entry['grams'] = grams.round();
    final fiber = e['fiber'] ?? e['fibers'] ?? e['fibre'];
    if (fiber is num) entry['fiber'] = fiber;
    return entry;
  }

  /// Копіює всі записи прийому [mealType] з [sourceDate] на [targetDates].
  /// [replace]: замінити прийом; інакше — додати до існуючих записів.
  Future<CopyMealResult> copyMealSlot({
    required DateTime sourceDate,
    required String mealType,
    required List<DateTime> targetDates,
    bool replace = false,
  }) async {
    final src = DateTime(sourceDate.year, sourceDate.month, sourceDate.day);
    final raw = await getMealEntriesForDate(src, mealType);
    if (raw.isEmpty) {
      return const CopyMealResult(
        daysWritten: 0,
        entriesPerDay: 0,
        sourceEmpty: true,
      );
    }
    final clones = raw.map(_entryForCopy).toList();
    final uniqueTargets = <String, DateTime>{};
    for (final t in targetDates) {
      final n = DateTime(t.year, t.month, t.day);
      uniqueTargets[DashboardRepository.todayDocId(n)] = n;
    }
    if (uniqueTargets.length > _maxCopyTargetDays) {
      throw ArgumentError('copyTooManyDays:$_maxCopyTargetDays');
    }

    for (final day in uniqueTargets.values) {
      final ref = _mealDocRef(day, mealType);
      if (replace) {
        await ref.set(
          {
            'entries': List<Map<String, dynamic>>.from(clones),
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
      } else {
        await ref.set(
          {
            'entries': FieldValue.arrayUnion(clones),
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
      }
    }

    return CopyMealResult(
      daysWritten: uniqueTargets.length,
      entriesPerDay: clones.length,
      sourceEmpty: false,
    );
  }
}
