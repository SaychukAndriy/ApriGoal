import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

import '../../../core/constants.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n_ext.dart';
import '../../../l10n/meal_l10n.dart';
import '../../ai/utils/date_parser.dart';
import '../../dashboard/repository/dashboard_repository.dart';
import '../../nutrition/models/recipe_item.dart';
import '../../nutrition/repository/nutrition_repository.dart';
import '../../progress/repository/progress_repository.dart';
import '../../recipes/models/food_item_model.dart';
import '../../recipes/services/local_food_service.dart';
import '../models/apri_action_card.dart';
import 'vision_system_prompt.dart';

// —— Legacy: план дня (залишено для сумісності) ——————————————————

class VisionMeal {
  VisionMeal({
    required this.title,
    required this.calories,
    required this.proteins,
    required this.fats,
    required this.carbs,
  });
  final String title;
  final int calories;
  final int proteins;
  final int fats;
  final int carbs;
}

class VisionWorkout {
  VisionWorkout({
    required this.title,
    required this.minutes,
    required this.notes,
  });
  final String title;
  final int minutes;
  final String notes;
}

class DayVisionPlan {
  DayVisionPlan({
    required this.breakfast,
    required this.lunch,
    required this.dinner,
    required this.workout,
  });
  final VisionMeal breakfast;
  final VisionMeal lunch;
  final VisionMeal dinner;
  final VisionWorkout workout;
}

/// Результат розбору відповіді Gemini.
class ApriParseOutcome {
  ApriParseOutcome({
    required this.visibleText,
    this.savedToJournal = false,
    this.pendingAddFood,
    this.pendingConfirmation,
    this.actionCard,
    this.photoAnalysis,
  });

  /// Текст без JSON-блоків для показу в чаті.
  final String visibleText;
  final bool savedToJournal;
  final Map<String, dynamic>? pendingAddFood;
  final Map<String, dynamic>? pendingConfirmation;

  /// Картка дії для UI чату.
  final ApriActionCard? actionCard;

  /// Результат аналізу фото: JSON з `action` == photo_analysis та масивом foods.
  final Map<String, dynamic>? photoAnalysis;
}

class VisionRepository {
  VisionRepository({
    FirebaseFirestore? firestore,
    NutritionRepository? nutritionRepository,
    DashboardRepository? dashboardRepository,
    ProgressRepository? progressRepository,
  })  : _db = firestore ?? FirebaseFirestore.instance,
        _nutrition = nutritionRepository ?? NutritionRepository(),
        _dashboard = dashboardRepository ?? DashboardRepository(),
        _progress = progressRepository ?? ProgressRepository();

  final FirebaseFirestore _db;
  final NutritionRepository _nutrition;
  final DashboardRepository _dashboard;
  final ProgressRepository _progress;

  Locale _locale = const Locale('uk');

  AppLocalizations get _s => l10nFor(_locale);

  bool get _isEn => _locale.languageCode == 'en';

  /// Sync locale for user-visible replies and system prompt. Resets chat session.
  void setLocale(Locale locale) {
    if (_locale == locale) return;
    _locale = locale;
    resetChatSession();
  }

  static const _model = 'gemini-2.5-flash';

  ChatSession? _chat;
  GenerativeModel? _modelInstance;

  Map<String, dynamic>? _pendingAction;
  String? _pendingQuestion;

  void _clearPending() {
    _pendingAction = null;
    _pendingQuestion = null;
  }

  String _uid() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw StateError(_s.visionErrorNotAuthorized);
    return uid;
  }

  Future<Map<String, dynamic>> _userContext() async {
    final uid = _uid();
    final snap = await _db.collection('users').doc(uid).get();
    final u = snap.data() ?? {};
    final kcal = (u['dailyCalories'] as num?)?.round() ?? 2000;
    final goalRaw = u['goal']?.toString() ?? 'maintain';
    final name = (u['displayName'] as String?)?.trim() ?? '';
    return {
      'dailyCalories': kcal,
      'goal': _goalLocalized(goalRaw),
      'goalRaw': goalRaw,
      'name': name,
    };
  }

  /// Страви користувача та щоденник за сьогодні — додається до кожного запиту до Gemini.
  Future<String> _buildUserContext() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return '';

    QuerySnapshot<Map<String, dynamic>> dishSnap;
    try {
      dishSnap = await _db
          .collection('users')
          .doc(uid)
          .collection('customDishes')
          .orderBy('createdAt', descending: true)
          .limit(20)
          .get();
    } catch (_) {
      dishSnap = await _db
          .collection('users')
          .doc(uid)
          .collection('customDishes')
          .limit(20)
          .get();
    }

    final kcalUnit = _isEn ? 'kcal/100g' : 'ккал/100г';
    final dishLines = dishSnap.docs.map((d) {
      final data = d.data();
      final n = data['name']?.toString() ?? '';
      final kcal = (data['kcalPer100g'] as num?)?.toStringAsFixed(0) ?? '?';
      return '- $n ($kcal $kcalUnit)';
    }).join('\n');

    final dishesBlock = dishLines.isEmpty
        ? (_isEn ? '(no saved dishes)' : '(немає збережених страв)')
        : dishLines;

    final today = DateTime.now();
    final day = DateTime(today.year, today.month, today.day);

    final diaryLines = <String>[];
    const slots = [
      MealTypes.breakfast,
      MealTypes.snack,
      MealTypes.lunch,
      MealTypes.snack2,
      MealTypes.dinner,
      MealTypes.snack3,
    ];
    for (final t in slots) {
      final entries = await _nutrition.getMealEntriesForDate(day, t);
      for (final e in entries) {
        final name = (e['recipeName'] as String?)?.trim() ?? '';
        if (name.isEmpty) continue;
        final cal = (e['calories'] as num?)?.round() ?? 0;
        diaryLines.add(
          _isEn ? '- $name: $cal kcal' : '- $name: $cal ккал',
        );
      }
    }

    final diary = diaryLines.isEmpty
        ? (_isEn ? 'Nothing logged today yet' : 'Сьогодні ще нічого не записано')
        : diaryLines.join('\n');

    if (_isEn) {
      return '''
YOUR DISHES (${dishSnap.docs.length}):
$dishesBlock

TODAY'S JOURNAL:
$diary
''';
    }
    return '''
ТВОЇ СТРАВИ (${dishSnap.docs.length}):
$dishesBlock

ЩОДЕННИК СЬОГОДНІ:
$diary
''';
  }

  String _stripMarkdown(String text) {
    return text
        .replaceAllMapped(
            RegExp(r'\*\*(.+?)\*\*'), (m) => m.group(1) ?? '')
        .replaceAllMapped(RegExp(r'\*(.+?)\*'), (m) => m.group(1) ?? '')
        .replaceAll(RegExp(r'#{1,6}\s'), '')
        .replaceAll(RegExp(r'^\s*[\*\-]\s+', multiLine: true), '• ')
        .replaceAll(RegExp(r'^\s*\d+\.\s+', multiLine: true), '')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
  }

  String _goalLocalized(String raw) {
    final s = raw.toLowerCase().trim();
    if (s.contains('lose') ||
        s.contains('loss') ||
        s.contains('cut') ||
        s == 'схуднення') {
      return _s.goalLoseTitle;
    }
    if (s.contains('gain') || s.contains('bulk') || s.contains('mass')) {
      return _s.goalGainTitle;
    }
    if (s.contains('maintain')) {
      return _s.goalMaintainTitle;
    }
    return raw;
  }

  Tool _apriGeminiTools() {
    return Tool(
      functionDeclarations: [
        FunctionDeclaration(
          'saveBodyMeasurements',
          'Зберегти виміри тіла та вагу користувача за вказану дату. Викликай лише після явного підтвердження у діалозі.',
          Schema.object(
            properties: {
              'date_offset_days': Schema.integer(
                description:
                    'Кількість днів назад від сьогодні (0 = сьогодні, 1 = вчора). Не передавай разом із date_string.',
                nullable: true,
              ),
              'date_string': Schema.string(
                description:
                    'Дата у форматі DD.MM.YYYY або текст («10 травня»). Має пріоритет над date_offset_days.',
                nullable: true,
              ),
              'weight_kg': Schema.number(
                description: 'Вага в кг',
                nullable: true,
              ),
              'chest_cm': Schema.number(
                description: 'Обхват грудей в см',
                nullable: true,
              ),
              'waist_cm': Schema.number(
                description: 'Обхват талії в см',
                nullable: true,
              ),
              'hips_cm': Schema.number(
                description: 'Обхват стегон в см',
                nullable: true,
              ),
              'neck_cm': Schema.number(
                description: 'Обхват шиї в см',
                nullable: true,
              ),
              'bicep_cm': Schema.number(
                description: 'Обхват біцепса в см',
                nullable: true,
              ),
              'calf_cm': Schema.number(
                description: 'Обхват гомілки в см',
                nullable: true,
              ),
            },
          ),
        ),
      ],
    );
  }

  double? _readToolDouble(Object? v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v.trim().replaceAll(',', '.'));
    return null;
  }

  int? _readToolInt(Object? v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.round();
    if (v is String) return int.tryParse(v.trim());
    return null;
  }

  Future<Map<String, Object?>> _handleSaveBodyMeasurementsTool(
    Map<String, Object?> args,
  ) async {
    try {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      late final DateTime targetDate;
      final ds = args['date_string']?.toString().trim();
      if (ds != null && ds.isNotEmpty) {
        final parsed = DateParser.parse(ds, locale: _locale);
        if (parsed == null) {
          return {
            'ok': false,
            'error': 'bad_date',
            'message': _s.visionErrorBadDate,
          };
        }
        targetDate = DateTime(parsed.year, parsed.month, parsed.day);
      } else {
        final offset = _readToolInt(args['date_offset_days']);
        final days = offset ?? 0;
        if (days < 0 || days > 3650) {
          return {
            'ok': false,
            'error': 'bad_offset',
            'message': _s.visionErrorBadOffset,
          };
        }
        final d = now.subtract(Duration(days: days));
        targetDate = DateTime(d.year, d.month, d.day);
      }

      if (targetDate.isAfter(today)) {
        return {
          'ok': false,
          'error': 'future_date',
          'message': _s.visionErrorFutureDate,
        };
      }

      var weightKg = _readToolDouble(args['weight_kg']);
      var chestCm = _readToolDouble(args['chest_cm']);
      var waistCm = _readToolDouble(args['waist_cm']);
      var hipsCm = _readToolDouble(args['hips_cm']);
      var neckCm = _readToolDouble(args['neck_cm']);
      var bicepsCm = _readToolDouble(args['bicep_cm']);
      var calfCm = _readToolDouble(args['calf_cm']);

      if (weightKg != null && (weightKg <= 20 || weightKg >= 400)) {
        weightKg = null;
      }
      double? cm(double? v) =>
          (v != null && v > 0 && v < 400) ? v : null;
      chestCm = cm(chestCm);
      waistCm = cm(waistCm);
      hipsCm = cm(hipsCm);
      neckCm = cm(neckCm);
      bicepsCm = cm(bicepsCm);
      calfCm = cm(calfCm);

      final hasAny = weightKg != null ||
          chestCm != null ||
          waistCm != null ||
          hipsCm != null ||
          neckCm != null ||
          bicepsCm != null ||
          calfCm != null;

      if (!hasAny) {
        return {
          'ok': false,
          'error': 'no_metrics',
          'message': _s.visionErrorNoMetrics,
        };
      }

      await _progress.saveBodyMeasurementsForDate(
        date: targetDate,
        weightKg: weightKg,
        chestCm: chestCm,
        waistCm: waistCm,
        hipsCm: hipsCm,
        neckCm: neckCm,
        bicepsCm: bicepsCm,
        calfCm: calfCm,
      );

      final parts = <String>[];
      if (weightKg != null) {
        parts.add(_s.visionMetricWeight(weightKg.toStringAsFixed(1)));
      }
      if (chestCm != null) {
        parts.add(_s.visionMetricChest(chestCm.toStringAsFixed(1)));
      }
      if (waistCm != null) {
        parts.add(_s.visionMetricWaist(waistCm.toStringAsFixed(1)));
      }
      if (hipsCm != null) {
        parts.add(_s.visionMetricHips(hipsCm.toStringAsFixed(1)));
      }
      if (neckCm != null) {
        parts.add(_s.visionMetricNeck(neckCm.toStringAsFixed(1)));
      }
      if (bicepsCm != null) {
        parts.add(_s.visionMetricBiceps(bicepsCm.toStringAsFixed(1)));
      }
      if (calfCm != null) {
        parts.add(_s.visionMetricCalf(calfCm.toStringAsFixed(1)));
      }

      final msg = _s.visionMeasurementsSaved(
        DateParser.format(targetDate, locale: _locale),
        parts.join(', '),
      );
      return {'ok': true, 'message': msg};
    } catch (_) {
      return {
        'ok': false,
        'error': 'exception',
        'message': _s.visionErrorSaveDataFailed,
      };
    }
  }

  Future<String> _applyToolCallsAndCollectText(
    GenerateContentResponse first,
  ) async {
    var res = first;
    String? lastToolMessage;
    for (var guard = 0; guard < 8; guard++) {
      final calls = res.functionCalls.toList();
      if (calls.isEmpty) break;

      final responses = <FunctionResponse>[];
      for (final call in calls) {
        switch (call.name) {
          case 'saveBodyMeasurements':
            final out = await _handleSaveBodyMeasurementsTool(call.args);
            if (out['ok'] == true && out['message'] is String) {
              lastToolMessage = out['message'] as String;
            }
            responses.add(FunctionResponse(call.name, out));
          default:
            responses.add(
              FunctionResponse(call.name, {
                'ok': false,
                'error': 'unsupported',
                'message': _s.visionErrorUnsupportedFunction,
              }),
            );
        }
      }
      res = await _chat!.sendMessage(Content.functionResponses(responses));
    }

    String rawText = '';
    try {
      rawText = res.text?.trim() ?? '';
    } catch (_) {
      rawText = '';
    }
    if (rawText.isEmpty && lastToolMessage != null) {
      rawText = lastToolMessage.trim();
    }
    if (rawText.isEmpty) {
      throw StateError(_s.visionErrorEmptyModelResponse);
    }
    return rawText;
  }

  /// Для UI / підтвердження фото: id прийому їжі як у [MealTypes].
  String mealTypeFromActionJson(String? raw) => _mealTypeFromJson(raw);

  Future<void> _ensureChat() async {
    if (_chat != null) return;
    final key = AppConstants.geminiApiKey.trim();
    if (key.isEmpty) {
      throw StateError(_s.visionErrorMissingApiKey);
    }
    final ctx = await _userContext();
    _modelInstance = GenerativeModel(
      model: _model,
      apiKey: key,
      systemInstruction: Content.system(
        buildVisionSystemPrompt(
          languageCode: _locale.languageCode,
          profile: ctx,
        ),
      ),
      tools: [_apriGeminiTools()],
    );
    _chat = _modelInstance!.startChat(history: []);
  }

  /// Один запит до Gemini (текст і/або фото). Оновлює історію чату.
  Future<String> sendMessage(
    String text, {
    Uint8List? imageBytes,
    String imageMimeType = 'image/jpeg',
  }) async {
    try {
      await _ensureChat();
      final prompt = text.trim().isEmpty
          ? buildVisionPhotoAnalysisPrompt(languageCode: _locale.languageCode)
          : text;

      final userCtx = (await _buildUserContext()).trim();
      final fullPrompt = userCtx.isEmpty
          ? prompt
          : '$userCtx\n\n───\n\n$prompt';

      final Content msg;
      if (imageBytes != null) {
        msg = Content.multi([
          DataPart(imageMimeType, imageBytes),
          TextPart(fullPrompt),
        ]);
      } else {
        msg = Content.text(fullPrompt);
      }

      final res = await _chat!.sendMessage(msg);
      final rawText = await _applyToolCallsAndCollectText(res);
      final cleanText = _stripMarkdown(rawText);
      if (cleanText.isEmpty) {
        throw StateError(_s.visionErrorEmptyModelResponse);
      }
      return cleanText;
    } catch (e) {
      print('GEMINI CHAT ERROR: $e');
      rethrow;
    }
  }

  /// Скинути сесію чату (наприклад при виході з екрану).
  void resetChatSession() {
    _chat = null;
    _modelInstance = null;
    _clearPending();
  }

  /// Якщо очікується відповідь на запит грамівки або так/ні — без Gemini.
  Future<ApriParseOutcome?> tryConsumePendingUserReply(String userMessage) async {
    if (_pendingAction == null || _pendingQuestion == null) {
      return null;
    }

    if (_pendingQuestion == 'yes_no') {
      if (_isAffirmative(userMessage)) {
        return _executePendingConfirmation();
      }
      if (_isNegative(userMessage)) {
        _clearPending();
        return ApriParseOutcome(visibleText: _s.visionConfirmCancelled);
      }
      return null;
    }

    if (_pendingQuestion != 'grams') {
      return null;
    }
    final grams = _extractGrams(userMessage);
    if (grams == null) {
      _clearPending();
      return null;
    }

    final merged = Map<String, dynamic>.from(_pendingAction!);
    merged['action'] = 'add_food';
    merged['grams'] = grams.round();
    final mealRaw = merged['meal']?.toString().trim();
    merged['meal'] =
        (mealRaw != null && mealRaw.isNotEmpty) ? mealRaw : _mealFromLocalTime();

    _clearPending();

    try {
      final cardMap = await _tryAddFoodWithLookup(merged);
      if (cardMap == null) {
        final food = (merged['food']?.toString() ?? '').trim();
        return ApriParseOutcome(
          visibleText: food.isEmpty
              ? _s.visionErrorRecordGeneric
              : _s.visionErrorRecordFoodNamed(food),
        );
      }
      final textOut = _s.visionRecordedFoodGrams(
        '${cardMap['food']}',
        '${cardMap['mealLabel']}',
        '${cardMap['grams']}',
      );
      return ApriParseOutcome(
        visibleText: textOut,
        savedToJournal: true,
        actionCard: _addFoodCardFromMap(cardMap),
      );
    } catch (_) {
      return ApriParseOutcome(
        visibleText: _s.visionErrorDuringRecord,
      );
    }
  }

  bool _isAffirmative(String raw) {
    final s = raw.toLowerCase().trim();
    if (_isEn) {
      return s == 'yes' ||
          s == 'y' ||
          s == 'yeah' ||
          s == 'yep' ||
          s == 'sure' ||
          s == 'ok' ||
          s == 'okay' ||
          s == 'confirm' ||
          s == 'confirmed' ||
          s.startsWith('yes,') ||
          s.contains('confirm') ||
          s.contains('go ahead') ||
          s.contains('log it') ||
          s.contains('record it') ||
          s.contains('do it');
    }
    return s == 'так' ||
        s == 'yes' ||
        s == 'y' ||
        s.startsWith('так,') ||
        s.contains('підтверджую') ||
        s.contains('записуй') ||
        s.contains('запиши');
  }

  bool _isNegative(String raw) {
    final s = raw.toLowerCase().trim();
    if (_isEn) {
      return s == 'no' ||
          s == 'n' ||
          s == 'nope' ||
          s.startsWith('no,') ||
          s.contains('cancel') ||
          s.contains('abort') ||
          s == "don't" ||
          s.contains("don't") ||
          s.contains('do not');
    }
    return s == 'ні' ||
        s == 'no' ||
        s == 'n' ||
        s.startsWith('ні,') ||
        s.contains('скас') ||
        s == 'не';
  }

  Map<String, Object?> _confirmationToToolArgs(Map<String, dynamic> m) {
    Object? pick(String a, String b) => m[a] ?? m[b];
    return {
      'weight_kg': pick('weight_kg', 'weight'),
      'chest_cm': pick('chest_cm', 'chest'),
      'waist_cm': pick('waist_cm', 'waist'),
      'hips_cm': pick('hips_cm', 'hips'),
      'neck_cm': pick('neck_cm', 'neck'),
      'bicep_cm': pick('bicep_cm', 'biceps'),
      'calf_cm': pick('calf_cm', 'calf'),
      'date_offset_days': m['date_offset_days'],
      'date_string': m['date_string'],
    };
  }

  Future<ApriParseOutcome> confirmPendingYes() async {
    if (_pendingQuestion != 'yes_no' || _pendingAction == null) {
      return ApriParseOutcome(visibleText: _s.visionNoPendingConfirmation);
    }
    return _executePendingConfirmation();
  }

  Future<ApriParseOutcome> confirmPendingNo() async {
    if (_pendingQuestion != 'yes_no') {
      return ApriParseOutcome(visibleText: _s.visionConfirmCancelled);
    }
    _clearPending();
    return ApriParseOutcome(visibleText: _s.visionConfirmCancelled);
  }

  Future<ApriParseOutcome> _executePendingConfirmation() async {
    final stored = Map<String, dynamic>.from(_pendingAction!);
    _clearPending();

    final kind = stored['kind']?.toString();
    if (kind != 'body_measurements') {
      return ApriParseOutcome(visibleText: _s.visionUnknownConfirmationType);
    }

    final result = await _handleSaveBodyMeasurementsTool(
      _confirmationToToolArgs(stored),
    );
    final ok = result['ok'] == true;
    final msg = result['message']?.toString() ??
        (ok ? _s.visionSavedShort : _s.visionSaveFailedShort);
    return ApriParseOutcome(visibleText: msg, savedToJournal: ok);
  }

  String _mealFromLocalTime([DateTime? now]) {
    final n = now ?? DateTime.now();
    final h = n.hour + n.minute / 60.0;
    if (h >= 6 && h < 10) return MealTypes.breakfast;
    if (h >= 10 && h < 12) return MealTypes.snack;
    if (h >= 12 && h < 15) return MealTypes.lunch;
    if (h >= 15 && h < 17) return MealTypes.snack2;
    if (h >= 17 && h < 21) return MealTypes.dinner;
    if (h >= 21 && h < 23) return MealTypes.snack3;
    return MealTypes.snack;
  }

  double? _extractGrams(String text) {
    const commonAmounts = {
      // Ukrainian
      'тарілка': 250.0,
      'тарілку': 250.0,
      'півтарілки': 125.0,
      'пів тарілки': 125.0,
      'половина тарілки': 125.0,
      'порція': 200.0,
      'порцію': 200.0,
      'склянка': 200.0,
      'склянку': 200.0,
      'чашка': 200.0,
      'чашку': 200.0,
      'шматок': 100.0,
      'шматочок': 50.0,
      'штука': 100.0,
      'штуку': 100.0,
      'ложка': 15.0,
      'ложку': 15.0,
      'столова ложка': 15.0,
      'чайна ложка': 5.0,
      // English
      'plate': 250.0,
      'half plate': 125.0,
      'half a plate': 125.0,
      'serving': 200.0,
      'portion': 200.0,
      'glass': 200.0,
      'cup': 200.0,
      'mug': 250.0,
      'slice': 100.0,
      'piece': 100.0,
      'spoon': 15.0,
      'tablespoon': 15.0,
      'tbsp': 15.0,
      'teaspoon': 5.0,
      'tsp': 5.0,
      'bowl': 300.0,
    };

    final lower = text.toLowerCase().trim();
    for (final e in commonAmounts.entries) {
      if (lower.contains(e.key)) return e.value;
    }

    final numRegex = RegExp(r'(\d+(?:[.,]\d+)?)');
    final match = numRegex.firstMatch(text);
    if (match != null) {
      return double.tryParse(match.group(1)!.replaceAll(',', '.'));
    }
    return null;
  }

  ApriActionCard _addFoodCardFromMap(Map<String, dynamic> card) {
    return ApriActionCard(
      kind: ApriActionCard.addFood,
      foodName: card['food'] as String?,
      mealLabel: card['mealLabel'] as String?,
      grams: (card['grams'] as num?)?.toDouble(),
      calories: (card['calories'] as num?)?.toDouble(),
      protein: (card['protein'] as num?)?.toDouble(),
      fat: (card['fat'] as num?)?.toDouble(),
      carbs: (card['carbs'] as num?)?.toDouble(),
    );
  }

  bool _hasPositiveGrams(Map<String, dynamic> m) {
    final g = m['grams'];
    if (g is num) return g > 0;
    final p = int.tryParse('$g'.trim());
    return p != null && p > 0;
  }

  Future<String> _buildTodayStatsParagraph() async {
    var cal = 0;
    var p = 0;
    var f = 0;
    var cb = 0;
    const slots = [
      MealTypes.breakfast,
      MealTypes.snack,
      MealTypes.lunch,
      MealTypes.snack2,
      MealTypes.dinner,
      MealTypes.snack3,
    ];
    final day = DateTime.now();
    for (final t in slots) {
      for (final e in await _nutrition.getMealEntriesForDate(day, t)) {
        cal += (e['calories'] as num?)?.round() ?? 0;
        p += (e['proteins'] as num?)?.round() ?? 0;
        f += (e['fats'] as num?)?.round() ?? 0;
        cb += (e['carbs'] as num?)?.round() ?? 0;
      }
    }
    final ctx = await _userContext();
    final target = ctx['dailyCalories'] as int;
    final left = target - cal;
    return _s.visionTodayStats(
      '$cal',
      '$target',
      '$left',
      '$p',
      '$f',
      '$cb',
    );
  }

  Future<bool> _handleCreateDish(Map<String, dynamic> action) async {
    final uid = _uid();
    final dishName = (action['name'] as String? ?? '').trim();
    final ingredients = action['ingredients'] as List<dynamic>? ?? [];
    if (dishName.isEmpty || ingredients.isEmpty) return false;

    var totalKcal = 0.0;
    var totalProt = 0.0;
    var totalFat = 0.0;
    var totalCarbs = 0.0;
    var totalGrams = 0.0;

    final local = LocalFoodService();
    for (final ing in ingredients) {
      if (ing is! Map) continue;
      final ingMap = Map<String, dynamic>.from(ing);
      final ingName = (ingMap['name'] as String? ?? '').trim();
      final ingGrams = (ingMap['grams'] as num?)?.toDouble() ?? 100;
      if (ingName.length < 2) continue;

      final results = local.searchFoods(ingName);
      if (results.isNotEmpty) {
        final food = results.first;
        final mult = ingGrams / 100.0;
        totalKcal += (food.kcalPer100g ?? 0) * mult;
        totalProt += (food.proteinPer100g ?? 0) * mult;
        totalFat += (food.fatPer100g ?? 0) * mult;
        totalCarbs += (food.carbsPer100g ?? 0) * mult;
      }
      totalGrams += ingGrams;
    }

    if (totalGrams <= 0) return false;

    await _db.collection('users').doc(uid).collection('customDishes').add({
      'name': dishName,
      'kcalPer100g': totalKcal / totalGrams * 100,
      'proteinPer100g': totalProt / totalGrams * 100,
      'fatPer100g': totalFat / totalGrams * 100,
      'carbsPer100g': totalCarbs / totalGrams * 100,
      'totalWeightG': totalGrams,
      'ingredients': ingredients,
      'source': 'apri_created',
      'createdAt': FieldValue.serverTimestamp(),
    });
    return true;
  }

  /// Видаляє JSON із тексту для показу користувачу.
  String stripJsonForDisplay(String raw) {
    var t = raw.trim();
    final fence = RegExp(r'```(?:json)?\s*([\s\S]*?)```', multiLine: true);
    t = t.replaceAll(fence, '');
    while (true) {
      final span = _jsonSpan(t);
      if (span == null) break;
      final slice = t.substring(span.$1, span.$2);
      bool decodedOk = false;
      try {
        jsonDecode(slice);
        decodedOk = true;
      } catch (_) {}
      final looksApri = decodedOk ||
          slice.contains('"action"') ||
          slice.contains('"foods"');
      if (!looksApri) break;
      t = (t.substring(0, span.$1) + t.substring(span.$2)).trim();
    }
    return t.replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
  }

  /// Текст для чату: ніколи не підставляти сирий JSON, якщо він уже вирізаний.
  String _visibleChatText(String stripped, String raw) {
    final s = stripped.trim();
    if (s.isNotEmpty) return s;
    if (_extractJsonObject(raw.trim()) != null) return '';
    return raw.trim();
  }

  (int, int)? _jsonSpan(String text) {
    var start = text.indexOf('{');
    if (start < 0) return null;
    var d = 0;
    for (var i = start; i < text.length; i++) {
      if (text[i] == '{') d++;
      if (text[i] == '}') {
        d--;
        if (d == 0) return (start, i + 1);
      }
    }
    return null;
  }

  Map<String, dynamic>? _extractJsonObject(String text) {
    final span = _jsonSpan(text);
    if (span == null) return null;
    try {
      return jsonDecode(text.substring(span.$1, span.$2))
          as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  int _intVal(Map<String, dynamic> m, List<String> keys) {
    for (final k in keys) {
      final v = m[k];
      if (v is num) return v.round();
      if (v is String) {
        final parsed = double.tryParse(v.trim().replaceAll(',', '.'));
        if (parsed != null) return parsed.round();
      }
    }
    return 0;
  }

  int _waterMlFromAction(Map<String, dynamic> m) {
    final ml = _intVal(m, ['ml', 'water_ml']);
    if (ml > 0) return ml;
    final liters = m['liters'] ?? m['l'];
    if (liters is num && liters > 0) return (liters * 1000).round();
    if (liters is String) {
      final parsed = double.tryParse(liters.trim().replaceAll(',', '.'));
      if (parsed != null && parsed > 0) return (parsed * 1000).round();
    }
    return 0;
  }

  double _doubleVal(Map<String, dynamic> m, String key) {
    final v = m[key];
    if (v is num) return v.toDouble();
    return 0;
  }

  String _mealTypeFromJson(String? raw) {
    final s = (raw ?? 'snack').toLowerCase().trim();
    if (s == 'breakfast' ||
        s.contains('снід') ||
        s.contains('ранок')) {
      return MealTypes.breakfast;
    }
    if (s == 'lunch' || s.contains('обід')) {
      return MealTypes.lunch;
    }
    if (s == 'dinner' || s.contains('вечер')) {
      return MealTypes.dinner;
    }
    if (s == 'snack2' ||
        s.contains('другий') && s.contains('перекус')) {
      return MealTypes.snack2;
    }
    if (s == 'snack3' ||
        s.contains('третій') && s.contains('перекус')) {
      return MealTypes.snack3;
    }
    if (s == 'snack' || s.contains('перекус')) {
      return MealTypes.snack;
    }
    return MealTypes.snack;
  }

  DateTime _todayNorm() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  DateTime? _parseIsoOrPhraseDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final t = raw.trim();
    final iso = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(t);
    if (iso != null) {
      try {
        return DateTime(
          int.parse(iso.group(1)!),
          int.parse(iso.group(2)!),
          int.parse(iso.group(3)!),
        );
      } catch (_) {
        return null;
      }
    }
    return DateParser.parse(t, locale: _locale);
  }

  DateTime? _dateFromActionFields(
    Map<String, dynamic> m,
    String prefix,
  ) {
    final iso = m['${prefix}_date']?.toString();
    final parsed = _parseIsoOrPhraseDate(iso);
    if (parsed != null) return parsed;

    final phrase = m['${prefix}_date_phrase']?.toString();
    final fromPhrase = _parseIsoOrPhraseDate(phrase);
    if (fromPhrase != null) return fromPhrase;

    final offset = m['${prefix}_date_offset_days'];
    if (offset is num) {
      return _todayNorm().add(Duration(days: offset.round()));
    }
    return null;
  }

  List<DateTime> _resolveCopyTargetDates(Map<String, dynamic> m) {
    final today = _todayNorm();

    List<DateTime> clampPast(Iterable<DateTime> days) => days
        .map((d) => DateTime(d.year, d.month, d.day))
        .where((d) => !d.isAfter(today))
        .toList();

    final lastN = m['target_last_n_days'];
    if (lastN is num && lastN.round() > 0) {
      final n = lastN.round().clamp(1, 90);
      return clampPast(
        List.generate(
          n,
          (i) => today.subtract(Duration(days: n - 1 - i)),
        ),
      );
    }

    final from = _parseIsoOrPhraseDate(m['target_from']?.toString());
    final to = _parseIsoOrPhraseDate(m['target_to']?.toString());
    if (from != null && to != null) {
      final start = from.isBefore(to) ? from : to;
      final end = from.isBefore(to) ? to : from;
      final out = <DateTime>[];
      var d = start;
      while (!d.isAfter(end)) {
        out.add(DateTime(d.year, d.month, d.day));
        d = d.add(const Duration(days: 1));
        if (out.length > 90) break;
      }
      return clampPast(out);
    }

    final single = _dateFromActionFields(m, 'target');
    if (single != null) {
      return clampPast([single]);
    }

    return [today];
  }

  bool _copyMealReplaceMode(Map<String, dynamic> m, int targetCount) {
    final mode = m['mode']?.toString().toLowerCase().trim();
    if (mode == 'replace' || mode == 'set' || mode == 'overwrite') {
      return true;
    }
    if (mode == 'append' || mode == 'add') return false;
    return targetCount > 1 ||
        m['target_last_n_days'] != null ||
        m['target_from'] != null;
  }

  Future<String> _doCopyMeal(Map<String, dynamic> m) async {
    final meal = _mealTypeFromJson(m['meal']?.toString());
    final mealLabel = _s.mealLabel(meal);

    var source = _dateFromActionFields(m, 'source');
    source ??= _todayNorm().subtract(const Duration(days: 1));

    final targets = _resolveCopyTargetDates(m);
    if (targets.isEmpty) {
      throw StateError(_s.visionCopyMealFailed);
    }

    final replace = _copyMealReplaceMode(m, targets.length);
    final result = await _nutrition.copyMealSlot(
      sourceDate: source,
      mealType: meal,
      targetDates: targets,
      replace: replace,
    );

    if (result.sourceEmpty) {
      return _s.visionCopyMealSourceEmpty(
        mealLabel,
        DateParser.format(source, locale: _locale),
      );
    }

    final srcLabel = DateParser.format(source, locale: _locale);
    if (targets.length == 1) {
      final tgt = DateParser.format(targets.first, locale: _locale);
      final verb =
          replace ? _s.visionCopyVerbReplace : _s.visionCopyVerbAppend;
      final countLabel = result.entriesPerDay == 1
          ? _s.visionPositionSingular
          : _s.visionPositionsPlural;
      return _s.visionCopyMealSingle(
        verb,
        mealLabel,
        srcLabel,
        tgt,
        '${result.entriesPerDay}',
        countLabel,
      );
    }

    final fromL = DateParser.format(targets.first, locale: _locale);
    final toL = DateParser.format(targets.last, locale: _locale);
    return _s.visionCopyMealRange(
      mealLabel,
      srcLabel,
      '${targets.length}',
      fromL,
      toL,
      '${result.entriesPerDay} ${_s.visionPosPerDay}',
      replace ? _s.visionCopyModeReplace : _s.visionCopyModeAppend,
    );
  }

  Future<void> _doAddFoodDirect(Map<String, dynamic> m) async {
    final meal = _mealTypeFromJson(m['meal']?.toString());
    final food = m['food']?.toString() ?? _s.visionDefaultDishName;
    final cal = _intVal(m, ['calories', 'kcal']);
    final p = _intVal(m, ['protein', 'proteins']);
    final f = _intVal(m, ['fat', 'fats']);
    final c = _intVal(m, ['carbs', 'carb']);
    final grams = m['grams'];
    await _nutrition.addMealEntry(
      mealType: meal,
      foodName: food,
      calories: cal,
      proteins: p,
      fats: f,
      carbs: c,
      grams: grams is num ? grams.round() : int.tryParse('$grams'),
    );
  }

  /// Текстові повідомлення: шукає страву в customDishes та локальній базі,
  /// масштабує БЖВ на грами; якщо не знайдено — використовує числа з JSON.
  /// Повертає дані для картки або null, якщо запис неможливий.
  Future<Map<String, dynamic>?> _tryAddFoodWithLookup(
    Map<String, dynamic> m,
  ) async {
    final mealDoc = _mealTypeFromJson(m['meal']?.toString());
    final mealLabel = _s.mealLabel(mealDoc);
    final foodQuery = (m['food']?.toString() ?? '').trim();
    if (foodQuery.isEmpty) return null;

    final grams = (m['grams'] as num?)?.toDouble() ?? 100.0;
    final gRound = grams.round().clamp(1, 100000);

    FoodItemModel? found;

    try {
      final uid = _uid();
      final snap = await _db
          .collection('users')
          .doc(uid)
          .collection('customDishes')
          .get();
      final q = foodQuery.toLowerCase();
      for (final doc in snap.docs) {
        final data = doc.data();
        final name = (data['name'] as String? ?? '').toLowerCase().trim();
        if (name.isEmpty) continue;
        if (name.contains(q) || (q.length >= 2 && q.contains(name))) {
          found = FoodItemModel.fromCustomDishDoc(doc.id, data);
          break;
        }
      }
    } catch (_) {}

    if (found == null && foodQuery.length >= 2) {
      final local = LocalFoodService().searchFoods(foodQuery);
      if (local.isNotEmpty) found = local.first;
    }

    final jsonCal = _intVal(m, ['calories', 'kcal']);
    final jsonP = _intVal(m, ['protein', 'proteins']);
    final jsonF = _intVal(m, ['fat', 'fats']);
    final jsonC = _intVal(m, ['carbs', 'carb']);

    final factor = grams / 100.0;

    late final String displayName;
    late final int cal;
    late final int p;
    late final int f;
    late final int c;

    if (found != null) {
      displayName = found.name;
      final k100 = found.kcalPer100g;
      if (k100 != null && k100 > 0) {
        cal = (k100 * factor).round();
        p = ((found.proteinPer100g ?? 0) * factor).round();
        f = ((found.fatPer100g ?? 0) * factor).round();
        c = ((found.carbsPer100g ?? 0) * factor).round();
      } else if (jsonCal > 0) {
        cal = jsonCal;
        p = jsonP;
        f = jsonF;
        c = jsonC;
      } else {
        return null;
      }
    } else {
      if (jsonCal <= 0) return null;
      displayName = foodQuery;
      cal = jsonCal;
      p = jsonP;
      f = jsonF;
      c = jsonC;
    }

    await _nutrition.addMealEntryForDate(
      date: DateTime.now(),
      mealType: mealDoc,
      foodName: displayName,
      calories: cal,
      proteins: p,
      fats: f,
      carbs: c,
      grams: gRound,
    );

    return {
      'food': displayName,
      'mealLabel': mealLabel,
      'grams': gRound,
      'calories': cal,
      'protein': p.toDouble(),
      'fat': f.toDouble(),
      'carbs': c.toDouble(),
    };
  }

  Future<void> _saveMeasurement(Map<String, dynamic> action) async {
    final uid = _uid();
    final type = action['type']?.toString() ?? '';
    final value = (action['value'] as num?)?.toDouble() ?? 0;
    final unit = action['unit']?.toString() ?? '';

    if (type.isEmpty || value <= 0) return;

    await _db.collection('users').doc(uid).collection('measurements').add({
      'type': type,
      'value': value,
      'unit': unit,
      'recordedAt': FieldValue.serverTimestamp(),
    });

    const fieldMap = {
      'weight': 'currentWeight',
      'waist': 'waistCm',
      'hips': 'hipsCm',
      'chest': 'chestCm',
      'neck': 'neckCm',
      'biceps': 'bicepsCm',
      'calf': 'calfCm',
    };

    final field = fieldMap[type];
    if (field != null) {
      await _db.collection('users').doc(uid).update({field: value});
    }

    if (type == 'weight') {
      await _progress.logWeight(value, DateTime.now());
    }
  }

  String _measurementSavedSummary(Map<String, dynamic> m) {
    final type = m['type']?.toString() ?? '';
    final value = (m['value'] as num?)?.toDouble() ?? 0;
    final unitRaw = m['unit']?.toString() ?? '';
    final u = unitRaw.trim();
    final label = switch (type) {
      'weight' => _s.visionMeasurementLabelWeight,
      'waist' => _s.visionMeasurementLabelWaist,
      'hips' => _s.visionMeasurementLabelHips,
      'chest' => _s.visionMeasurementLabelChest,
      'neck' => _s.visionMeasurementLabelNeck,
      'biceps' => _s.visionMeasurementLabelBiceps,
      'calf' => _s.visionMeasurementLabelCalf,
      _ => _s.visionMeasurementLabelGeneric,
    };
    final suffix = u.isEmpty ? '.' : ' $u.';
    return _s.visionMeasurementSavedLabel(
      label,
      value.toStringAsFixed(1),
      suffix,
    );
  }

  /// Виконує дію з JSON (add_food / log_weight / add_water).
  Future<void> executeAction(Map<String, dynamic> m) async {
    final action = m['action']?.toString();
    switch (action) {
      case 'not_found':
        return;
      case 'add_food':
        await _doAddFoodDirect(m);
        return;
      case 'log_weight':
        await _progress.logWeight(
          _doubleVal(m, 'weight'),
          DateTime.now(),
        );
        return;
      case 'add_water':
        final ml = _waterMlFromAction(m);
        if (ml > 0) {
          await _dashboard.addWaterMl(DateTime.now(), ml);
        }
        return;
      case 'copy_meal':
        await _doCopyMeal(m);
        return;
      case 'save_measurement':
        await _saveMeasurement(Map<String, dynamic>.from(m));
        return;
      case 'create_dish':
      case 'ask_grams':
      case 'show_stats':
      case 'photo_analysis':
        return;
      default:
        return;
    }
  }

  /// Розбирає відповідь; за потреби записує у Firestore. Для фото з [fromImage]=true
  /// add_food не виконується одразу — повертається в [ApriParseOutcome.pendingAddFood].
  Future<ApriParseOutcome> parseAndExecuteAction(
    String response, {
    bool fromImage = false,
  }) async {
    final visible = stripJsonForDisplay(response);
    final m = _extractJsonObject(response);
    if (m == null || m['action'] == null) {
      return ApriParseOutcome(visibleText: _visibleChatText(visible, response));
    }

    final action = m['action']?.toString();

    if (action == 'confirm_prompt') {
      _pendingAction = Map<String, dynamic>.from(m);
      _pendingQuestion = 'yes_no';
      return ApriParseOutcome(
        visibleText: _visibleChatText(visible, response),
        pendingConfirmation: Map<String, dynamic>.from(m),
      );
    }

    if (action == 'not_found') {
      final food = (m['food']?.toString() ?? '').trim();
      var vis = visible;
      if (vis.isEmpty) {
        vis = food.isEmpty
            ? _s.visionFoodNotFoundGeneric
            : _s.visionFoodNotFoundNamed(food);
      }
      return ApriParseOutcome(visibleText: vis);
    }

    if (action == 'show_stats') {
      final stats = await _buildTodayStatsParagraph();
      final vis =
          visible.trim().isEmpty ? stats : '${visible.trim()}\n\n$stats';
      return ApriParseOutcome(visibleText: vis);
    }

    if (action == 'ask_grams') {
      final food = (m['food']?.toString() ?? '').trim();
      final mealRaw = m['meal']?.toString().trim();
      _pendingAction = {
        'food': food,
        'meal': (mealRaw != null && mealRaw.isNotEmpty)
            ? mealRaw
            : _mealFromLocalTime(),
        'calories': m['calories'],
        'protein': m['protein'],
        'fat': m['fat'],
        'carbs': m['carbs'],
      };
      _pendingQuestion = 'grams';
      final vis =
          visible.trim().isEmpty ? _s.visionAskGramsDefault : visible;
      return ApriParseOutcome(
        visibleText: vis,
        actionCard: ApriActionCard(
          kind: ApriActionCard.askGrams,
          foodName: food.isEmpty ? null : food,
        ),
      );
    }

    if (action == 'create_dish') {
      try {
        final ok = await _handleCreateDish(m);
        if (!ok) {
          return ApriParseOutcome(
            visibleText: visible.trim().isEmpty
                ? _s.visionCreateDishNeedIngredients
                : visible,
          );
        }
        final name = (m['name'] as String? ?? '').trim();
        var textOut = visible.trim();
        if (textOut.isEmpty) {
          textOut = name.isEmpty
              ? _s.visionDishSavedGeneric
              : _s.visionDishSavedNamed(name);
        }
        return ApriParseOutcome(
          visibleText: textOut,
          actionCard: ApriActionCard(
            kind: ApriActionCard.createDish,
            dishName: name.isEmpty ? null : name,
          ),
        );
      } catch (_) {
        return ApriParseOutcome(
          visibleText: visible.trim().isEmpty
              ? _s.visionCreateDishFailed
              : visible,
        );
      }
    }

    if (action == 'save_measurement') {
      try {
        await _saveMeasurement(Map<String, dynamic>.from(m));
        final summary = _measurementSavedSummary(m);
        final vis =
            visible.trim().isEmpty ? summary : '${visible.trim()}\n\n$summary';
        return ApriParseOutcome(visibleText: vis);
      } catch (_) {
        return ApriParseOutcome(
          visibleText: visible.trim().isEmpty
              ? _s.visionMeasurementSaveFailed
              : visible,
        );
      }
    }

    if (action == 'copy_meal') {
      try {
        final summary = await _doCopyMeal(m);
        final vis =
            visible.trim().isEmpty ? summary : '${visible.trim()}\n\n$summary';
        return ApriParseOutcome(visibleText: vis, savedToJournal: true);
      } on ArgumentError catch (e) {
        return ApriParseOutcome(
          visibleText: visible.trim().isEmpty ? e.message ?? '$e' : visible,
        );
      } catch (_) {
        return ApriParseOutcome(
          visibleText:
              visible.trim().isEmpty ? _s.visionCopyMealFailed : visible,
        );
      }
    }

    if (fromImage && action == 'photo_analysis') {
      final foods = m['foods'];
      if (foods is List && foods.isNotEmpty) {
        return ApriParseOutcome(
          visibleText: _visibleChatText(visible, response),
          photoAnalysis: Map<String, dynamic>.from(m),
        );
      }
    }

    if (action == 'add_food' && fromImage) {
      return ApriParseOutcome(
        visibleText: _visibleChatText(visible, response),
        pendingAddFood: Map<String, dynamic>.from(m),
      );
    }

    if (action == 'add_food' && !fromImage) {
      if (!_hasPositiveGrams(m)) {
        final food = (m['food']?.toString() ?? '').trim();
        _pendingAction = Map<String, dynamic>.from(m);
        final mr = m['meal']?.toString().trim();
        _pendingAction!['meal'] =
            (mr != null && mr.isNotEmpty) ? mr : _mealFromLocalTime();
        _pendingQuestion = 'grams';
        final vis = visible.trim().isEmpty
            ? (food.isEmpty
                ? _s.visionAskGramsGeneric
                : _s.visionAskGramsFood(food))
            : visible;
        return ApriParseOutcome(
          visibleText: vis,
          actionCard: ApriActionCard(
            kind: ApriActionCard.askGrams,
            foodName: food.isEmpty ? null : food,
          ),
        );
      }

      try {
        final cardMap = await _tryAddFoodWithLookup(m);
        if (cardMap == null) {
          final food = (m['food']?.toString() ?? '').trim();
          final failVis = visible.isEmpty
              ? (food.isEmpty
                  ? _s.visionAddFoodFailedGeneric
                  : _s.visionAddFoodFailedNamed(food))
              : visible;
          return ApriParseOutcome(visibleText: failVis);
        }
        var textOut = visible;
        if (textOut.isEmpty) {
          textOut = _s.visionRecordedFoodEnjoy(
            '${cardMap['food']}',
            '${cardMap['mealLabel']}',
          );
        }
        return ApriParseOutcome(
          visibleText: textOut,
          savedToJournal: true,
          actionCard: _addFoodCardFromMap(cardMap),
        );
      } catch (_) {
        return ApriParseOutcome(
          visibleText: _visibleChatText(visible, response),
        );
      }
    }

    try {
      await executeAction(m);
      final journal = action == 'log_weight' ||
          action == 'add_water' ||
          action == 'copy_meal';
      return ApriParseOutcome(
        visibleText: _visibleChatText(visible, response),
        savedToJournal: journal,
      );
    } catch (_) {
      return ApriParseOutcome(
        visibleText: _visibleChatText(visible, response),
      );
    }
  }

  // —— Legacy API —————————————————————————————————————————

  Future<String> _buildUserBrief() async {
    final uid = _uid();
    final snap = await _db.collection('users').doc(uid).get();
    final u = snap.data() ?? {};
    final name = u['displayName'] ?? '';
    final kcal = u['dailyCalories'] ?? 2000;
    final goal = u['goal'] ?? 'maintain';
    final act = u['activity'] ?? 'medium';
    return '''
Користувач: $name
Цільова норма калорій на день: $kcal ккал
Мета: $goal
Активність: $act
Згенеруй збалансований план лише з українськими назвами страв.
''';
  }

  Future<DayVisionPlan> generateForCurrentUser() async {
    final brief = await _buildUserBrief();
    return generateFromBrief(brief);
  }

  Future<DayVisionPlan> generateFromBrief(String userBrief) async {
    final key = AppConstants.geminiApiKey.trim();
    if (key.isEmpty) {
      throw StateError(_s.visionErrorMissingApiKey);
    }

    final model = GenerativeModel(
      model: _model,
      apiKey: key,
    );

    final prompt = '''
Ти персональний тренер і нутриціолог. $userBrief

СФОРМУЙ ВІДПОВІДЬ ЛИШЕ як один валідний JSON (без markdown, без ```), структура:
{
  "breakfast":{"title":"...","calories":0,"proteins":0,"fats":0,"carbs":0},
  "lunch":{"title":"...","calories":0,"proteins":0,"fats":0,"carbs":0},
  "dinner":{"title":"...","calories":0,"proteins":0,"fats":0,"carbs":0},
  "workout":{"title":"...","minutes":45,"notes":"..."}
}
Усі поля чисел — цілі. calories — ккал страви, proteins/fats/carbs — грами.
''';

    try {
      final res = await model.generateContent([Content.text(prompt)]);
      final raw = res.text?.trim() ?? '';
      return _parsePlan(raw);
    } catch (e) {
      print('GEMINI ERROR: $e');
      final s = e.toString();
      if (s.contains('503') ||
          s.toLowerCase().contains('overloaded') ||
          s.toLowerCase().contains('unavailable')) {
        throw VisionUnavailableException();
      }
      rethrow;
    }
  }

  DayVisionPlan _parsePlan(String raw) {
    var t = raw.trim();
    if (t.startsWith('```')) {
      t = t.replaceFirst(RegExp(r'^```json?\s*'), '');
      t = t.replaceFirst(RegExp(r'\s*```$'), '');
    }
    final map = jsonDecode(t) as Map<String, dynamic>;
    VisionMeal meal(String k) {
      final o = map[k] as Map<String, dynamic>;
      return VisionMeal(
        title: '${o['title']}',
        calories: (o['calories'] as num?)?.round() ?? 0,
        proteins: (o['proteins'] as num?)?.round() ?? 0,
        fats: (o['fats'] as num?)?.round() ?? 0,
        carbs: (o['carbs'] as num?)?.round() ?? 0,
      );
    }

    final w = map['workout'] as Map<String, dynamic>;
    final workout = VisionWorkout(
      title: '${w['title']}',
      minutes: (w['minutes'] as num?)?.round() ?? 45,
      notes: '${w['notes'] ?? ''}',
    );
    return DayVisionPlan(
      breakfast: meal('breakfast'),
      lunch: meal('lunch'),
      dinner: meal('dinner'),
      workout: workout,
    );
  }

  Future<void> persistPlanToFirestore(DayVisionPlan plan) async {
    final uid = _uid();
    final dayId = DashboardRepository.todayDocId();
    final base = _db
        .collection('logs')
        .doc(uid)
        .collection('daily')
        .doc(dayId);

    Future<void> addMeal(String type, VisionMeal vm) async {
      final ref = base.collection('meals').doc(type);
      final entry = {
        'recipeName': vm.title,
        'calories': vm.calories,
        'proteins': vm.proteins,
        'fats': vm.fats,
        'carbs': vm.carbs,
        'addedAt': Timestamp.now(),
      };
      await ref.set(
        {
          'entries': FieldValue.arrayUnion([entry]),
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    }

    await addMeal('breakfast', plan.breakfast);
    await addMeal('lunch', plan.lunch);
    await addMeal('dinner', plan.dinner);
  }
}

class VisionUnavailableException implements Exception {}
