import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../../nutrition/models/recipe_item.dart';
import '../../nutrition/repository/nutrition_repository.dart';
import '../../../core/app_locale.dart';
import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n_ext.dart';
import '../../../core/widgets/apri_icon_badge.dart';
import '../../dashboard/bloc/dashboard_bloc.dart';
import '../bloc/vision_bloc.dart';
import '../models/apri_action_card.dart';
import '../models/chat_message.dart';
import '../repository/vision_repository.dart';

String _mealTypeForVisionChat() {
  final h = DateTime.now().hour;
  if (h >= 6 && h < 10) return MealTypes.breakfast;
  if (h >= 10 && h < 12) return MealTypes.snack;
  if (h >= 12 && h < 15) return MealTypes.lunch;
  if (h >= 15 && h < 17) return MealTypes.snack2;
  if (h >= 17 && h < 21) return MealTypes.dinner;
  if (h >= 21 && h < 23) return MealTypes.snack3;
  return MealTypes.snack;
}

String _formatChatTime(DateTime t) {
  final h = t.hour.toString().padLeft(2, '0');
  final m = t.minute.toString().padLeft(2, '0');
  return '$h:$m';
}

/// Прибирає службові JSON-блоки Apri (`{"action":...}`), якщо вони все ще потрапили в текст бульбашки.
String _bubbleTextWithoutActionJson(String? text) {
  if (text == null || text.isEmpty) return '';
  var s = text.trim();
  while (true) {
    final idx = s.indexOf('{"action"');
    if (idx < 0) break;
    var depth = 0;
    var end = -1;
    for (var i = idx; i < s.length; i++) {
      final ch = s[i];
      if (ch == '{') {
        depth++;
      } else if (ch == '}') {
        depth--;
        if (depth == 0) {
          end = i + 1;
          break;
        }
      }
    }
    if (end < 0) break;
    s = '${s.substring(0, idx)}${s.substring(end)}'.trim();
  }
  return s.replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
}

String _lastUserTypingCue(List<VisionChatMessage> messages, AppLocalizations l10n) {
  for (var i = messages.length - 1; i >= 0; i--) {
    final m = messages[i];
    if (!m.isUser) continue;
    final text = m.text?.trim() ?? '';
    if (text.isNotEmpty) return text;
    if (m.imageBytes != null) return l10n.visionImageCuePhoto;
  }
  return '';
}

String _getTypingMessage(AppLocalizations l10n, String userMessage) {
  final lower = userMessage.toLowerCase();
  if (lower.contains('схуд') ||
      lower.contains('худ') ||
      lower.contains('дієт') ||
      lower.contains('diet') ||
      lower.contains('lose weight')) {
    return l10n.visionTypingAnalyzingDiet;
  }
  if (lower.contains('рецепт') ||
      lower.contains('страв') ||
      lower.contains('recipe') ||
      lower.contains('dish')) {
    return l10n.visionTypingSearchingRecipes;
  }
  if (lower.contains('калор') ||
      lower.contains('кбжв') ||
      lower.contains('calor') ||
      lower.contains('macro')) {
    return l10n.visionTypingCountingCalories;
  }
  if (lower.contains('запиш') ||
      lower.contains('додай') ||
      lower.contains('log') ||
      lower.contains('add')) {
    return l10n.visionTypingRecordingJournal;
  }
  return l10n.visionTypingDefault;
}

Widget _buildPhotoAnalysisCard(
  BuildContext context,
  AppLocalizations l10n,
  Map<String, dynamic> action,
  Future<void> Function(Map<String, dynamic> food)? onAddFood,
) {
  final foods = action['foods'] as List<dynamic>? ?? [];
  if (foods.isEmpty) return const SizedBox.shrink();

  const accent = Color(0xFF2D5A27);

  return Container(
    margin: const EdgeInsets.only(top: 10),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: accent.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: accent.withValues(alpha: 0.3)),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('📷', style: TextStyle(fontSize: 20)),
            const SizedBox(width: 8),
            Text(
              l10n.visionPhotoAnalysisTitle,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...foods.map((f) {
          if (f is! Map) return const SizedBox.shrink();
          final food = Map<String, dynamic>.from(f);
          final name = food['name']?.toString() ?? '';
          final grams = food['grams'];
          final cal = food['calories'];
          final gramsStr = grams is num ? grams.round().toString() : '$grams';
          final calStr = cal is num ? cal.round().toString() : '$cal';
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          color: ApriGoalColors.textPrimary,
                        ),
                      ),
                      Text(
                        l10n.visionPhotoFoodMacrosLine(gramsStr, calStr),
                        style: TextStyle(
                          fontSize: 12,
                          color: ApriGoalColors.textHint,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed:
                      onAddFood == null ? null : () => onAddFood(food),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    l10n.visionAddFoodButton,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    ),
  );
}

void _maybeRefreshDashboardAfterJournal(
  BuildContext context,
  VisionChatMessage last,
) {
  if (last.isUser) return;
  final l10n = context.l10n;
  final t = last.text ?? '';
  final journalHit = (last.actionCard?.triggersDashboardRefresh ?? false) ||
      t.contains(l10n.visionSavedToJournal) ||
      t.contains(l10n.visionRecordedToJournal);
  if (journalHit) {
    context.read<DashboardBloc>().add(DashboardLoadRequested());
  }
}

Widget _macroChip(String emoji, String value, {required Color accent}) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      color: accent.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      '$emoji $value',
      style: const TextStyle(fontSize: 11, color: ApriGoalColors.textPrimary),
    ),
  );
}

Widget _buildAskGramsCard(AppLocalizations l10n, ApriActionCard card) {
  const accent = Color(0xFFC8541A);
  final food = card.foodName ?? l10n.visionDefaultFoodName;
  return Container(
    margin: const EdgeInsets.only(top: 10),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: accent.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: accent.withValues(alpha: 0.35)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('❓', style: TextStyle(fontSize: 24)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            l10n.visionAskGramsQuestion(food),
            style: const TextStyle(
              fontSize: 14,
              height: 1.35,
              color: ApriGoalColors.textPrimary,
            ),
          ),
        ),
      ],
    ),
  );
}

Widget _buildCreateDishCard(AppLocalizations l10n, ApriActionCard card) {
  const accent = Color(0xFF2D5A27);
  final name = card.dishName ?? '';
  return Container(
    margin: const EdgeInsets.only(top: 10),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: accent.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: accent.withValues(alpha: 0.3)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('🍳', style: TextStyle(fontSize: 24)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                name.isEmpty
                    ? l10n.visionDishCreatedGeneric
                    : l10n.visionDishCreatedNamed(name),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: ApriGoalColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.visionSavedToMyDishes,
                style: TextStyle(
                  fontSize: 12,
                  color: ApriGoalColors.textHint,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

Widget _buildAddFoodActionCard(AppLocalizations l10n, ApriActionCard card) {
  const accent = Color(0xFF2D5A27);
  final food = card.foodName ?? '';
  final meal = card.mealLabel ?? '';
  final gramsStr =
      card.grams != null ? card.grams!.round().toString() : '?';

  return Container(
    margin: const EdgeInsets.only(top: 10),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: accent.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: accent.withValues(alpha: 0.3)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: const Text('✅', style: TextStyle(fontSize: 20)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                food,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: ApriGoalColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.visionMealGramsLine(meal, gramsStr),
                style: TextStyle(
                  fontSize: 12,
                  color: ApriGoalColors.textHint,
                ),
              ),
              if (card.calories != null) ...[
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    _macroChip(
                      '🔥',
                      l10n.visionKcalValue('${card.calories!.round()}'),
                      accent: accent,
                    ),
                    if (card.protein != null)
                      _macroChip(
                        '🥩',
                        l10n.visionGramsValue(
                          card.protein!.toStringAsFixed(1),
                        ),
                        accent: accent,
                      ),
                    if (card.fat != null)
                      _macroChip(
                        '🧈',
                        l10n.visionGramsValue(card.fat!.toStringAsFixed(1)),
                        accent: accent,
                      ),
                    if (card.carbs != null)
                      _macroChip(
                        '🌾',
                        l10n.visionGramsValue(card.carbs!.toStringAsFixed(1)),
                        accent: accent,
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

Widget _buildApriActionCard(AppLocalizations l10n, ApriActionCard card) {
  return switch (card.kind) {
    ApriActionCard.askGrams => _buildAskGramsCard(l10n, card),
    ApriActionCard.createDish => _buildCreateDishCard(l10n, card),
    _ => _buildAddFoodActionCard(l10n, card),
  };
}

class VisionScreen extends StatelessWidget {
  const VisionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final localeCtrl = AppLocaleScope.of(context);
    return ListenableBuilder(
      listenable: localeCtrl,
      builder: (context, _) {
        final locale = localeCtrl.locale;
        return BlocProvider(
          key: ValueKey(locale.languageCode),
          create: (_) {
            final repo = VisionRepository();
            repo.setLocale(locale);
            return VisionBloc(repository: repo, locale: locale);
          },
          child: const _VisionChatView(),
        );
      },
    );
  }
}

class _VisionChatView extends StatefulWidget {
  const _VisionChatView();

  @override
  State<_VisionChatView> createState() => _VisionChatViewState();
}

class _VisionChatViewState extends State<_VisionChatView>
    with SingleTickerProviderStateMixin {
  final _scroll = ScrollController();
  final _input = TextEditingController();
  final _picker = ImagePicker();
  final _speech = stt.SpeechToText();
  bool _speechAvailable = false;
  bool _listening = false;
  late AnimationController _micPulseCtrl;
  late Animation<double> _micPulse;
  int _lastHandledMsgCount = 0;
  String? _prevErrorShown;
  /// Індекс повідомлення користувача, що зараз редагується (відправка = оновлення).
  int? _editingFromIndex;

  List<({IconData icon, String text})> _quickChips(AppLocalizations l10n) =>
      [
        (icon: PhosphorIconsLight.egg, text: l10n.visionQuickChipAteEggBreakfast),
        (
          icon: PhosphorIconsLight.copy,
          text: l10n.visionQuickChipCopyYesterdayBreakfast,
        ),
        (icon: PhosphorIconsLight.scales, text: l10n.visionQuickChipWeighedMorning),
        (icon: PhosphorIconsLight.chartBar, text: l10n.visionQuickChipAnalyzeDay),
        (icon: PhosphorIconsLight.forkKnife, text: l10n.visionQuickChipLunchSuggestion),
      ];

  @override
  void initState() {
    super.initState();
    _micPulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _micPulse = Tween<double>(begin: 1.0, end: 1.14).animate(
      CurvedAnimation(parent: _micPulseCtrl, curve: Curves.easeInOut),
    );
    _initSpeech();
  }

  Future<void> _initSpeech() async {
    final ok = await _speech.initialize(
      onError: (e) => debugPrint('Speech error: $e'),
      onStatus: (s) {
        debugPrint('Speech status: $s');
        if (s == 'done' || s == 'notListening') {
          if (mounted) {
            _micPulseCtrl.stop();
            _micPulseCtrl.reset();
            setState(() => _listening = false);
          }
        }
      },
    );
    if (mounted) setState(() => _speechAvailable = ok);
  }

  @override
  void dispose() {
    _micPulseCtrl.dispose();
    _scroll.dispose();
    _input.dispose();
    _speech.stop();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    final x = await _picker.pickImage(source: source, maxWidth: 1600);
    if (x == null || !mounted) return;
    final bytes = await x.readAsBytes();
    final path = x.path.toLowerCase();
    final mime =
        path.endsWith('.png') ? 'image/png' : 'image/jpeg';
    if (!mounted) return;
    context.read<VisionBloc>().add(
          VisionSendImage(
            bytes: bytes,
            mimeType: mime,
            caption: _input.text.trim(),
          ),
        );
    _input.clear();
  }

  void _showImageSourceSheet() {
    final l10n = context.l10n;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(l10n.visionCamera),
              onTap: () {
                Navigator.pop(ctx);
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!mounted) return;
                  _pickImage(ImageSource.camera);
                });
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.visionGallery),
              onTap: () {
                Navigator.pop(ctx);
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!mounted) return;
                  _pickImage(ImageSource.gallery);
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleMic() async {
    final l10n = context.l10n;
    final locale = AppLocaleScope.of(context).locale;
    if (!_speechAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.visionSpeechUnavailable)),
      );
      return;
    }
    if (_listening) {
      await _speech.stop();
      if (!mounted) return;
      _micPulseCtrl.stop();
      _micPulseCtrl.reset();
      setState(() => _listening = false);
      return;
    }
    setState(() => _listening = true);
    _micPulseCtrl.repeat(reverse: true);
    await _speech.listen(
      onResult: (r) {
        if (!mounted) return;
        setState(() => _input.text = r.recognizedWords);
        if (r.finalResult) {
          final w = r.recognizedWords.trim();
          _speech.stop();
          if (!mounted) return;
          _micPulseCtrl.stop();
          _micPulseCtrl.reset();
          setState(() {
            _listening = false;
            _input.text = w;
          });
        }
      },
      localeId: locale.languageCode == 'en' ? 'en_US' : 'uk_UA',
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 3),
      partialResults: true,
      cancelOnError: false,
      listenMode: stt.ListenMode.confirmation,
    );
  }

  String _messageClipboardText(VisionChatMessage m, AppLocalizations l10n) {
    final t = _bubbleTextWithoutActionJson(m.text);
    if (t.isNotEmpty) return t;
    if (m.imageBytes != null) return l10n.visionClipboardPhoto;
    return l10n.visionClipboardEmpty;
  }

  Future<void> _onBubbleLongPress(
    BuildContext context,
    int index,
    VisionChatMessage msg,
  ) async {
    final l10n = context.l10n;
    final clip = _messageClipboardText(msg, l10n);
    final canEdit = msg.isUser &&
        msg.imageBytes == null &&
        (msg.text?.trim().isNotEmpty ?? false);

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.copy_rounded),
              title: Text(l10n.visionCopy),
              onTap: () async {
                Navigator.pop(ctx);
                await Clipboard.setData(ClipboardData(text: clip));
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.visionCopied)),
                );
              },
            ),
            if (canEdit)
              ListTile(
                leading: const Icon(Icons.edit_rounded),
                title: Text(l10n.visionEdit),
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() {
                    _editingFromIndex = index;
                    _input.text = msg.text!.trim();
                  });
                },
              ),
            ListTile(
              title: Text(l10n.visionClose),
              onTap: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
  }

  void _sendText() {
    final t = _input.text.trim();
    if (t.isEmpty) return;
    final editIdx = _editingFromIndex;
    if (editIdx != null) {
      context.read<VisionBloc>().add(
            VisionReplaceFromAndSend(fromIndex: editIdx, text: t),
          );
      setState(() => _editingFromIndex = null);
    } else {
      context.read<VisionBloc>().add(VisionSendText(t));
    }
    _input.clear();
  }

  Future<void> _addPhotoAnalysisFood(Map<String, dynamic> food) async {
    final l10n = context.l10n;
    try {
      final repo = NutritionRepository();
      final now = DateTime.now();
      final date = DateTime(now.year, now.month, now.day);
      final nameRaw = food['name']?.toString().trim();
      final name = nameRaw != null && nameRaw.isNotEmpty
          ? nameRaw
          : l10n.visionDefaultPhotoFoodName;
      final cal = (food['calories'] as num?)?.round() ?? 0;
      final prot = (food['protein'] as num?)?.round() ??
          (food['proteins'] as num?)?.round() ??
          0;
      final fat =
          (food['fat'] as num?)?.round() ?? (food['fats'] as num?)?.round() ?? 0;
      final carbs = (food['carbs'] as num?)?.round() ??
          (food['carb'] as num?)?.round() ??
          0;
      final grams = (food['grams'] as num?)?.round() ?? 100;

      await repo.addMealEntryForDate(
        date: date,
        mealType: _mealTypeForVisionChat(),
        foodName: name,
        calories: cal,
        proteins: prot,
        fats: fat,
        carbs: carbs,
        grams: grams,
      );

      if (!mounted) return;
      context.read<DashboardBloc>().add(DashboardLoadRequested());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.visionFoodAddedToJournal(name)),
          backgroundColor: const Color(0xFF2D5A27),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<VisionBloc, VisionChatState>(
      listenWhen: (p, c) =>
          p.messages.length != c.messages.length ||
          p.isSending != c.isSending ||
          p.errorMessage != c.errorMessage,
      listener: (context, state) {
        if (!context.mounted) return;

        _scrollToBottom();
        if (state.errorMessage != null &&
            state.errorMessage!.isNotEmpty &&
            state.errorMessage != _prevErrorShown) {
          _prevErrorShown = state.errorMessage;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!)),
          );
        }
        if (state.errorMessage == null) {
          _prevErrorShown = null;
        }
        if (state.messages.length > _lastHandledMsgCount) {
          _lastHandledMsgCount = state.messages.length;
          final last = state.messages.last;
          _maybeRefreshDashboardAfterJournal(context, last);
        }
      },
      builder: (context, state) {
        final l10n = context.l10n;
        final showChips =
            state.messages.length <= 1 && !state.isSending;
        final chips = _quickChips(l10n);

        return Scaffold(
          backgroundColor: ApriGoalColors.background,
          resizeToAvoidBottomInset: true,
          body: Column(
            children: [
              SafeArea(
                bottom: false,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    children: [
                      const SizedBox(width: 40),
                      Expanded(
                        child: Column(
                          children: [
                            const Text(
                              'Apri',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: ApriGoalColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n.visionHeaderSubtitle,
                              style: TextStyle(
                                fontSize: 12,
                                color: ApriGoalColors.textHint.withValues(
                                  alpha: 1,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(l10n.visionSettingsSoon)),
                          );
                        },
                        icon: const Icon(Icons.settings_outlined),
                        color: ApriGoalColors.textPrimary,
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
                child: _ApriDisclaimerStrip(text: l10n.visionDisclaimer),
              ),
              if (showChips)
                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    scrollDirection: Axis.horizontal,
                    itemCount: chips.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, i) {
                      final chip = chips[i];
                      return ActionChip(
                        avatar: Icon(
                          chip.icon,
                          size: 16,
                          color: ApriGoalColors.primary,
                        ),
                        label: Text(
                          chip.text,
                          style: const TextStyle(fontSize: 12),
                        ),
                        onPressed: state.isSending
                            ? null
                            : () => context
                                .read<VisionBloc>()
                                .add(VisionQuickChip(chip.text)),
                        side: const BorderSide(color: ApriGoalColors.divider),
                        backgroundColor: ApriGoalColors.surface,
                      );
                    },
                  ),
                ),
              if (showChips) const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                  itemCount:
                      state.messages.length + (state.isSending ? 1 : 0),
                  itemBuilder: (context, i) {
                    if (i >= state.messages.length) {
                      return _VisionTypingBubble(
                        message: _getTypingMessage(
                          l10n,
                          _lastUserTypingCue(state.messages, l10n),
                        ),
                      );
                    }
                    return GestureDetector(
                      onLongPress: () => _onBubbleLongPress(
                        context,
                        i,
                        state.messages[i],
                      ),
                      behavior: HitTestBehavior.opaque,
                      child: _ChatBubble(
                        l10n: l10n,
                        msg: state.messages[i],
                        onConfirmFood: state.isSending
                            ? null
                            : (map) => context
                                .read<VisionBloc>()
                                .add(VisionConfirmFood(map)),
                        onConfirmYes: state.isSending
                            ? null
                            : () => context
                                .read<VisionBloc>()
                                .add(VisionConfirmYes()),
                        onConfirmNo: state.isSending
                            ? null
                            : () => context
                                .read<VisionBloc>()
                                .add(VisionConfirmNo()),
                        onAddPhotoFood:
                            state.isSending ? null : _addPhotoAnalysisFood,
                      ),
                    );
                  },
                ),
              ),
              if (state.isSending)
                const LinearProgressIndicator(
                  minHeight: 2,
                  color: ApriGoalColors.primary,
                ),
              _InputBar(
                l10n: l10n,
                controller: _input,
                speechListening: _listening,
                speechAvailable: _speechAvailable,
                micPulseAnimation: _listening ? _micPulse : null,
                enabled: !state.isSending,
                sendIcon: _editingFromIndex != null
                    ? Icons.refresh_rounded
                    : Icons.send_rounded,
                onCamera: _showImageSourceSheet,
                onMic: _toggleMic,
                onSend: _sendText,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({
    required this.l10n,
    required this.msg,
    this.onConfirmFood,
    this.onConfirmYes,
    this.onConfirmNo,
    this.onAddPhotoFood,
  });

  final AppLocalizations l10n;
  final VisionChatMessage msg;
  final void Function(Map<String, dynamic>)? onConfirmFood;
  final VoidCallback? onConfirmYes;
  final VoidCallback? onConfirmNo;
  final Future<void> Function(Map<String, dynamic>)? onAddPhotoFood;

  @override
  Widget build(BuildContext context) {
    final timeStr = _formatChatTime(msg.time);
    if (msg.isUser) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (msg.imageBytes != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.memory(
                    msg.imageBytes!,
                    width: 200,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            if (msg.text != null && msg.text!.isNotEmpty)
              Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * 0.78,
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: ApriGoalColors.primary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  msg.text!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    height: 1.35,
                  ),
                ),
              ),
            const SizedBox(height: 4),
            Text(
              timeStr,
              style: const TextStyle(
                fontSize: 11,
                color: ApriGoalColors.textHint,
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: ApriIconBadge.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              PhosphorIconsLight.sparkle,
              color: ApriIconBadge.foreground,
              size: 18,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      () {
                        final apriText = _bubbleTextWithoutActionJson(msg.text);
                        if (apriText.isEmpty) return const SizedBox.shrink();
                        return Text(
                          apriText,
                          style: const TextStyle(
                            fontSize: 15,
                            height: 1.35,
                            color: ApriGoalColors.textPrimary,
                          ),
                        );
                      }(),
                      if (msg.actionCard != null)
                        _buildApriActionCard(l10n, msg.actionCard!),
                      if (msg.photoAnalysis != null)
                        _buildPhotoAnalysisCard(
                          context,
                          l10n,
                          msg.photoAnalysis!,
                          onAddPhotoFood,
                        ),
                      if (msg.showRecordButton && onConfirmFood != null) ...[
                        const SizedBox(height: 10),
                        FilledButton(
                          onPressed: () =>
                              onConfirmFood!(msg.pendingAddFood!),
                          style: FilledButton.styleFrom(
                            backgroundColor: ApriGoalColors.primary,
                            foregroundColor: Colors.white,
                          ),
                          child: Text(l10n.visionRecordToJournal),
                        ),
                      ],
                      if (msg.showYesNoButtons &&
                          onConfirmYes != null &&
                          onConfirmNo != null) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton(
                                onPressed: onConfirmYes,
                                style: FilledButton.styleFrom(
                                  backgroundColor: ApriGoalColors.primary,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                ),
                                child: Text(l10n.visionYes),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: onConfirmNo,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: ApriGoalColors.textPrimary,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  side: const BorderSide(
                                    color: ApriGoalColors.divider,
                                  ),
                                ),
                                child: Text(l10n.visionNo),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  timeStr,
                  style: const TextStyle(
                    fontSize: 11,
                    color: ApriGoalColors.textHint,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VisionTypingBubble extends StatelessWidget {
  const _VisionTypingBubble({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 64, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: Color(0xFF2D5A27),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text(
                '✦',
                style: TextStyle(color: Colors.white, fontSize: 14),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(16),
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(width: 8),
                const _TypingDots(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TypingDots extends StatefulWidget {
  const _TypingDots();

  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        final n = ((_ctrl.value * 3).floor() % 3) + 1;
        return Text(
          '.' * n,
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey[600],
            fontWeight: FontWeight.bold,
          ),
        );
      },
    );
  }
}

class _InputBar extends StatelessWidget {
  const _InputBar({
    required this.l10n,
    required this.controller,
    required this.onCamera,
    required this.onMic,
    required this.onSend,
    required this.enabled,
    required this.speechListening,
    required this.speechAvailable,
    this.micPulseAnimation,
    this.sendIcon = Icons.send_rounded,
  });

  final AppLocalizations l10n;
  final TextEditingController controller;
  final VoidCallback onCamera;
  final VoidCallback onMic;
  final VoidCallback onSend;
  final bool enabled;
  final bool speechListening;
  final bool speechAvailable;
  final Animation<double>? micPulseAnimation;
  final IconData sendIcon;

  static const Color _accentOrange = Color(0xFFC8541A);

  @override
  Widget build(BuildContext context) {
    final pulse = micPulseAnimation ?? AlwaysStoppedAnimation<double>(1.0);

    return Material(
      color: ApriGoalColors.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (speechListening)
                Padding(
                  padding: const EdgeInsets.only(left: 10, bottom: 6),
                  child: Text(
                    l10n.visionSpeakNow,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _accentOrange,
                    ),
                  ),
                ),
              Row(
                children: [
                  IconButton.filledTonal(
                    onPressed: enabled ? onCamera : null,
                    style: IconButton.styleFrom(
                      backgroundColor: ApriGoalColors.surfaceVariant,
                      foregroundColor: ApriGoalColors.textPrimary,
                    ),
                    icon: Icon(
                      PhosphorIconsLight.camera,
                      size: 22,
                      color: ApriGoalColors.textPrimary,
                    ),
                  ),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      enabled: enabled,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => onSend(),
                      decoration: InputDecoration(
                        hintText: l10n.visionInputHint,
                        hintStyle: const TextStyle(
                          color: ApriGoalColors.textHint,
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF2F2F0),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                      ),
                    ),
                  ),
                  ScaleTransition(
                    scale: pulse,
                    child: IconButton.filledTonal(
                      onPressed: enabled && speechAvailable ? onMic : null,
                      style: IconButton.styleFrom(
                        backgroundColor: speechListening
                            ? _accentOrange.withValues(alpha: 0.22)
                            : ApriGoalColors.surfaceVariant,
                        foregroundColor: speechListening
                            ? _accentOrange
                            : ApriGoalColors.textPrimary,
                      ),
                      icon: Icon(
                        PhosphorIconsLight.microphone,
                        size: 22,
                        color: speechListening
                            ? _accentOrange
                            : ApriGoalColors.textPrimary,
                      ),
                    ),
                  ),
                  IconButton.filled(
                    onPressed: enabled ? onSend : null,
                    style: IconButton.styleFrom(
                      backgroundColor: ApriGoalColors.primary,
                      foregroundColor: Colors.white,
                    ),
                    icon: Icon(sendIcon, size: 22),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ApriDisclaimerStrip extends StatelessWidget {
  const _ApriDisclaimerStrip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F4EF),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: ApriGoalColors.divider),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            PhosphorIconsLight.info,
            size: 15,
            color: ApriGoalColors.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 11,
                height: 1.35,
                color: ApriGoalColors.textHint.withValues(alpha: 1),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
