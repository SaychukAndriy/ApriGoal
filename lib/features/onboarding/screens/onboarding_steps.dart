import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../core/adaptive_layout.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/apri_icon_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n_ext.dart';
import '../models/user_setup_data.dart';
import '../utils/harris_benedict.dart';

const _kQuizStepCount = 6;

/// БЖВ блок у ResultStep — локальні кольори (ApriGoalColors не чіпаємо).
const Color _macroBilBg = Color(0xFFEBF5EB);
const Color _macroBilFg = Color(0xFF2D5A27);
const Color _macroFatBg = Color(0xFFFFF3E8);
const Color _macroFatFg = Color(0xFFC8541A);
const Color _macroCarbBg = Color(0xFFF0F4FF);
const Color _macroCarbFg = Color(0xFF3A5A8C);

const Color _dualKcalFirst = Color(0xFF1C1C1E);
const Color _dualKcalSecond = Color(0xFF2D5A27);
const Color _bmrTdeeColor = Color(0xFF6B6B6B);

const Color _recommendedChipBorderFg = Color(0xFF2D5A27);

int onboardingQuizStepCount() => _kQuizStepCount;

Widget _adaptiveStepScroll(
  BuildContext context,
  Widget child, {
  bool center = false,
  bool topPadding32 = false,
}) {
  final hPad = AdaptiveLayout.gap(context, 20);
  final bottomPad = AdaptiveLayout.gap(context, 24);
  final topPad = topPadding32 ? 32.0 : 0.0;

  if (center) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(hPad, topPad, hPad, bottomPad),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight - topPad - bottomPad,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [child],
            ),
          ),
        );
      },
    );
  }

  return SingleChildScrollView(
    physics: const BouncingScrollPhysics(),
    padding: EdgeInsets.fromLTRB(hPad, topPad, hPad, bottomPad),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [child],
    ),
  );
}

TextStyle _stepTitleStyle(BuildContext context) => TextStyle(
      fontSize: AdaptiveLayout.sp(context, 26),
      fontWeight: FontWeight.w800,
      color: ApriGoalColors.textPrimary,
    );

String _fmtDdMmYyyy(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

String _fmtWeight(double v) => v.truncateToDouble() == v
    ? '${v.toInt()}'
    : v.toStringAsFixed(1);

Future<int?> showOnboardingIntDialog(
  BuildContext context, {
  required String title,
  required int initial,
  required int min,
  required int max,
}) {
  final ctrl = TextEditingController(text: '$initial');
  final l = context.l10n;
  return showDialog<int>(
    context: context,
    builder: (ctx) {
      void submit() {
        final v = int.tryParse(ctrl.text.trim().replaceAll(',', ''));
        if (v != null && v >= min && v <= max) {
          Navigator.pop(ctx, v);
        }
      }

      return AlertDialog(
        title: Text(title),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
          ),
          onSubmitted: (_) => submit(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: submit,
            child: Text(l.done),
          ),
        ],
      );
    },
  );
}

Future<double?> showOnboardingWeightInputDialog(
  BuildContext context, {
  required String title,
  required double initial,
  required double min,
  required double max,
}) {
  final ctrl = TextEditingController(text: _fmtWeight(initial));
  final l = context.l10n;
  return showDialog<double>(
    context: context,
    builder: (ctx) {
      double? parsed() {
        final t =
            ctrl.text.trim().replaceAll(',', '.').replaceAll(RegExp(r'\s'), '');
        return double.tryParse(t);
      }

      void submit() {
        final v = parsed();
        if (v != null && v >= min && v <= max) {
          Navigator.pop(ctx, v);
        }
      }

      return AlertDialog(
        title: Text(title),
        content: TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          autofocus: true,
          decoration: InputDecoration(
            border: const OutlineInputBorder(),
            hintText: l.weightHintExample,
          ),
          onSubmitted: (_) => submit(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: submit,
            child: Text(l.done),
          ),
        ],
      );
    },
  );
}

/// Смуги прогресу (індекс 0..5 = поточний крок серед 6).
Widget buildQuizProgressBars(int stepIndex) {
  return Padding(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_kQuizStepCount, (i) {
        final active = i <= stepIndex.clamp(0, _kQuizStepCount - 1);
        return Padding(
          padding: EdgeInsets.only(right: i < _kQuizStepCount - 1 ? 4 : 0),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: active ? 32 : 24,
            height: 3,
            decoration: BoxDecoration(
              color: active
                  ? ApriGoalColors.textPrimary
                  : ApriGoalColors.divider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    ),
  );
}

final ButtonStyle _onboardingDarkButton = FilledButton.styleFrom(
  backgroundColor: ApriGoalColors.textPrimary,
  foregroundColor: ApriGoalColors.surface,
  disabledBackgroundColor: ApriGoalColors.divider,
  disabledForegroundColor: ApriGoalColors.textHint,
  minimumSize: const Size.fromHeight(52),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(14),
  ),
);

final ButtonStyle _onboardingOutlinedButton = OutlinedButton.styleFrom(
  foregroundColor: const Color(0xFF1C1C1E),
  backgroundColor: ApriGoalColors.surface,
  side: const BorderSide(color: Color(0xFFE5E5E5)),
  minimumSize: const Size.fromHeight(52),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(14),
  ),
);

Widget _backLinkUnderline(
  VoidCallback onBack, {
  required BuildContext context,
  required String label,
}) {
  final bottom = MediaQuery.paddingOf(context).bottom;
  return Padding(
    padding: EdgeInsets.only(bottom: bottom > 0 ? 8 : 12),
    child: Center(
      child: GestureDetector(
        onTap: onBack,
        behavior: HitTestBehavior.opaque,
        child: Text(
          label,
          style: TextStyle(
            decoration: TextDecoration.underline,
            decorationColor: ApriGoalColors.textSecondary,
            color: ApriGoalColors.textSecondary,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
    ),
  );
}

Widget _circleBtn({
  required IconData icon,
  required VoidCallback onTap,
}) {
  return Material(
    color: ApriGoalColors.surface,
    clipBehavior: Clip.antiAlias,
    shape: const CircleBorder(side: BorderSide(color: ApriGoalColors.divider)),
    child: InkWell(
      onTap: onTap,
      child: SizedBox(
        width: 52,
        height: 52,
        child: Icon(icon, color: ApriGoalColors.textPrimary, size: 26),
      ),
    ),
  );
}

// --- Крок: ціль ----------------------------------------------------------------

class GoalStep extends StatelessWidget {
  const GoalStep({
    super.key,
    required this.data,
    required this.onChanged,
    required this.onContinue,
    required this.onBack,
  });

  final UserSetupData data;
  final ValueChanged<AppFitnessGoal> onChanged;
  final VoidCallback onContinue;
  final VoidCallback onBack;

  Widget _goalCard({
    required String emoji,
    required String title,
    required String subtitle,
    required Color iconBg,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: ApriGoalColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? ApriGoalColors.primary : Colors.transparent,
          width: 2,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(emoji, style: const TextStyle(fontSize: 24)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                        color: ApriGoalColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: ApriGoalColors.textSecondary,
                        height: 1.35,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final canContinue = data.goal != null;

    return _adaptiveStepScroll(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.goalStepTitle,
            style: _stepTitleStyle(context),
          ),
          const SizedBox(height: 22),
          _goalCard(
            emoji: '🔻',
            title: l.goalLoseTitle,
            subtitle: l.goalLoseSubtitle,
            iconBg: const Color(0xFFFFF0E8),
            selected: data.goal == AppFitnessGoal.loseWeight,
            onTap: () => onChanged(AppFitnessGoal.loseWeight),
          ),
          const SizedBox(height: 12),
          _goalCard(
            emoji: '➖',
            title: l.goalMaintainTitle,
            subtitle: l.goalMaintainSubtitle,
            iconBg: const Color(0xFFE8F0FF),
            selected: data.goal == AppFitnessGoal.stayFit,
            onTap: () => onChanged(AppFitnessGoal.stayFit),
          ),
          const SizedBox(height: 12),
          _goalCard(
            emoji: '📈',
            title: l.goalGainTitle,
            subtitle: l.goalGainSubtitle,
            iconBg: const Color(0xFFE8F5E0),
            selected: data.goal == AppFitnessGoal.gainMuscle,
            onTap: () => onChanged(AppFitnessGoal.gainMuscle),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: canContinue ? onContinue : null,
            style: _onboardingDarkButton,
            child: Text(l.nextShort),
          ),
          _backLinkUnderline(onBack, context: context, label: l.back),
        ],
      ),
      center: true,
    );
  }
}

// --- Крок: стать ----------------------------------------------------------------

class GenderStep extends StatelessWidget {
  const GenderStep({
    super.key,
    required this.data,
    required this.onPickFemale,
    required this.onPickMale,
    required this.onContinue,
    required this.onBack,
  });

  final UserSetupData data;
  final VoidCallback onPickFemale;
  final VoidCallback onPickMale;
  final VoidCallback onContinue;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final selectedF =
        data.genderChosen && !data.genderPreferNotSay &&
            data.gender == HbGender.female;
    final selectedM =
        data.genderChosen && !data.genderPreferNotSay &&
            data.gender == HbGender.male;
    final canContinue = data.genderChosen;

    Widget squareCard({
      required bool selected,
      required IconData icon,
      required String label,
      required VoidCallback onTap,
    }) {
      return Expanded(
        child: AspectRatio(
          aspectRatio: 1,
          child: Material(
            color: ApriGoalColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: selected ? ApriGoalColors.primary : ApriGoalColors.divider,
                width: selected ? 2 : 1,
              ),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: onTap,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 42, color: ApriGoalColors.primary),
                  const SizedBox(height: 12),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: ApriGoalColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return _adaptiveStepScroll(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.genderStepTitle,
            style: _stepTitleStyle(context),
          ),
          const SizedBox(height: 28),
          Row(
            children: [
              squareCard(
                selected: selectedF,
                icon: Icons.female_rounded,
                label: l.genderFemale,
                onTap: onPickFemale,
              ),
              const SizedBox(width: 14),
              squareCard(
                selected: selectedM,
                icon: Icons.male_rounded,
                label: l.genderMale,
                onTap: onPickMale,
              ),
            ],
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: canContinue ? onContinue : null,
            style: _onboardingDarkButton,
            child: Text(l.nextShort),
          ),
          _backLinkUnderline(onBack, context: context, label: l.back),
        ],
      ),
      center: true,
    );
  }
}

class BirthDateStep extends StatelessWidget {
  const BirthDateStep({
    super.key,
    required this.birthDate,
    required this.onBirthDateChanged,
    required this.onContinue,
    required this.onBack,
  });

  final DateTime? birthDate;
  final ValueChanged<DateTime?> onBirthDateChanged;
  final VoidCallback onContinue;
  final VoidCallback onBack;

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: birthDate ??
          DateTime(now.year - 25, now.month, now.day),
      firstDate: DateTime(now.year - 90, 1, 1),
      lastDate: DateTime(now.year - 14, 12, 31),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: ApriGoalColors.primary,
                  onPrimary: Colors.white,
                ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
    if (picked != null) {
      onBirthDateChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final hasDate = birthDate != null;

    return _adaptiveStepScroll(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.birthDateStepTitle,
            style: _stepTitleStyle(context),
          ),
          const SizedBox(height: 8),
          Text(
            l.birthDateStepSubtitle,
            style: TextStyle(
              fontSize: 15,
              color: ApriGoalColors.textSecondary,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 28),
          Material(
            color: ApriGoalColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: ApriGoalColors.divider),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => _pick(context),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 22,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        hasDate ? _fmtDdMmYyyy(birthDate!) : l.datePlaceholder,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: hasDate
                              ? ApriGoalColors.textPrimary
                              : ApriGoalColors.textHint,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.calendar_today_rounded,
                      size: 20,
                      color: ApriGoalColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: hasDate ? onContinue : null,
            style: _onboardingDarkButton,
            child: Text(l.nextShort),
          ),
          _backLinkUnderline(onBack, context: context, label: l.back),
        ],
      ),
      topPadding32: true,
    );
  }
}

class HeightWeightStep extends StatelessWidget {
  const HeightWeightStep({
    super.key,
    required this.heightCm,
    required this.weightKg,
    required this.onHeightChanged,
    required this.onWeightChanged,
    required this.onContinue,
    required this.onBack,
  });

  final double heightCm;
  final double weightKg;
  final ValueChanged<double> onHeightChanged;
  final ValueChanged<double> onWeightChanged;
  final VoidCallback onContinue;
  final VoidCallback onBack;

  Widget _card({
    required BuildContext context,
    required String label,
    required double value,
    required String suffix,
    required bool roundDisplay,
    required VoidCallback minus,
    required VoidCallback plus,
    required Future<void> Function() onEditValue,
  }) {
    final display =
        roundDisplay ? value.round().toString() : _fmtWeight(value);

    return Material(
      color: ApriGoalColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: ApriGoalColors.divider),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
                fontSize: 12,
                color: ApriGoalColors.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _circleBtn(icon: Icons.remove_rounded, onTap: minus),
                const SizedBox(width: 14),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () async => onEditValue(),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            display,
                            style: const TextStyle(
                              fontSize: 42,
                              fontWeight: FontWeight.w800,
                              color: ApriGoalColors.textPrimary,
                              decoration: TextDecoration.underline,
                              decorationColor:
                                  Color(0xFF9B9B9B),
                            ),
                          ),
                          Text(
                            suffix,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: ApriGoalColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                _circleBtn(icon: Icons.add_rounded, onTap: plus),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Future<void> editHeight() async {
      final h = await showOnboardingIntDialog(
        context,
        title: l.heightDialogTitle,
        initial: heightCm.round().clamp(130, 230),
        min: 130,
        max: 230,
      );
      if (h != null && context.mounted) {
        onHeightChanged(h.toDouble());
      }
    }

    Future<void> editWeight() async {
      final w = await showOnboardingWeightInputDialog(
        context,
        title: l.currentWeightDialogTitle,
        initial: weightKg,
        min: 35,
        max: 220,
      );
      if (w != null && context.mounted) {
        onWeightChanged(w);
      }
    }

    return _adaptiveStepScroll(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.heightWeightStepTitle,
            style: _stepTitleStyle(context),
          ),
                  const SizedBox(height: 10),
                  Text(
                    l.heightWeightStepSubtitle,
                    style: TextStyle(
                      fontSize: 15,
                      color: ApriGoalColors.textSecondary,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 22),
                  _card(
                    context: context,
                    label: l.labelHeight,
                    value: heightCm,
                    suffix: l.unitCm,
                    roundDisplay: true,
                    minus: () => onHeightChanged(
                      (heightCm - 1).clamp(130.0, 230.0),
                    ),
                    plus: () => onHeightChanged(
                      (heightCm + 1).clamp(130.0, 230.0),
                    ),
                    onEditValue: editHeight,
                  ),
                  const SizedBox(height: 14),
                  _card(
                    context: context,
                    label: l.labelCurrentWeight,
                    value: weightKg,
                    suffix: l.unitKg,
                    roundDisplay: false,
                    minus: () => onWeightChanged(
                      (weightKg - 0.5).clamp(35.0, 220.0),
                    ),
                    plus: () => onWeightChanged(
                      (weightKg + 0.5).clamp(35.0, 220.0),
                    ),
                    onEditValue: editWeight,
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: onContinue,
                    style: _onboardingDarkButton,
                    child: Text(l.nextShort),
                  ),
                  _backLinkUnderline(onBack, context: context, label: l.back),
        ],
      ),
      topPadding32: true,
    );
  }
}

class TargetWeightStep extends StatelessWidget {
  const TargetWeightStep({
    super.key,
    required this.fromWeightKg,
    required this.targetWeightKg,
    required this.onChanged,
    required this.onContinue,
    required this.onBack,
  });

  final double fromWeightKg;
  final double targetWeightKg;
  final ValueChanged<double> onChanged;
  final VoidCallback onContinue;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    void dec() =>
        onChanged((targetWeightKg - 0.5).clamp(35.0, 220.0));
    void inc() =>
        onChanged((targetWeightKg + 0.5).clamp(35.0, 220.0));

    final diff = targetWeightKg - fromWeightKg;
    final diffFormatted = diff.abs() < 0.05
        ? ''
        : (diff >= 0
            ? l.weightDiffPositive(_fmtWeight(diff))
            : l.weightDiffNegative(_fmtWeight(diff)));

    Future<void> editTarget() async {
      final w = await showOnboardingWeightInputDialog(
        context,
        title: l.targetWeightDialogTitle,
        initial: targetWeightKg,
        min: 35,
        max: 220,
      );
      if (w != null && context.mounted) {
        onChanged(w);
      }
    }

    return _adaptiveStepScroll(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.targetWeightStepTitle,
            style: _stepTitleStyle(context),
          ),
          const SizedBox(height: 10),
          Text(
            l.targetWeightStepSubtitle,
            style: TextStyle(
              fontSize: 15,
              color: ApriGoalColors.textSecondary,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 24),
          Material(
            color: ApriGoalColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: ApriGoalColors.divider),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 22,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _circleBtn(icon: Icons.remove_rounded, onTap: dec),
                  const SizedBox(width: 14),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () async => editTarget(),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _fmtWeight(targetWeightKg),
                              style: const TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.w800,
                                color: ApriGoalColors.textPrimary,
                                decoration: TextDecoration.underline,
                                decorationColor: Color(0xFF9B9B9B),
                              ),
                            ),
                            Text(
                              l.unitKg,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: ApriGoalColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  _circleBtn(icon: Icons.add_rounded, onTap: inc),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l.fromWeight(_fmtWeight(fromWeightKg)),
                style: const TextStyle(
                  fontSize: 15,
                  color: ApriGoalColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (diffFormatted.isNotEmpty)
                Text(
                  diffFormatted,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: ApriGoalColors.primary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: onContinue,
            style: _onboardingDarkButton,
            child: Text(l.nextShort),
          ),
          _backLinkUnderline(onBack, context: context, label: l.back),
        ],
      ),
      topPadding32: true,
    );
  }
}

class ActivityStep extends StatelessWidget {
  const ActivityStep({
    super.key,
    required this.onSelectAndContinue,
    required this.onBack,
  });

  final ValueChanged<ActivityLevelFive> onSelectAndContinue;
  final VoidCallback onBack;

  static List<
      ({
        ActivityLevelFive level,
        IconData icon,
        String title,
        String subtitle,
      })> _items(AppLocalizations l) =>
      [
        (
          level: ActivityLevelFive.sedentary,
          icon: PhosphorIconsLight.officeChair,
          title: l.activitySedentaryTitle,
          subtitle: l.activitySedentarySubtitle,
        ),
        (
          level: ActivityLevelFive.light,
          icon: PhosphorIconsLight.personSimpleWalk,
          title: l.activityLightTitle,
          subtitle: l.activityLightSubtitle,
        ),
        (
          level: ActivityLevelFive.moderate,
          icon: PhosphorIconsLight.personSimpleRun,
          title: l.activityModerateTitle,
          subtitle: l.activityModerateSubtitle,
        ),
        (
          level: ActivityLevelFive.high,
          icon: PhosphorIconsLight.barbell,
          title: l.activityHighTitle,
          subtitle: l.activityHighSubtitle,
        ),
        (
          level: ActivityLevelFive.veryHigh,
          icon: PhosphorIconsLight.flame,
          title: l.activityVeryHighTitle,
          subtitle: l.activityVeryHighSubtitle,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final items = _items(l);
    return _adaptiveStepScroll(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.activityStepTitle,
            style: _stepTitleStyle(context),
          ),
          const SizedBox(height: 10),
          Text(
            l.activityStepSubtitle,
            style: TextStyle(
              fontSize: 15,
              color: ApriGoalColors.textSecondary,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 18),
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            Builder(
              builder: (context) {
                final item = items[i];
                return Material(
                  color: ApriGoalColors.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: ApriGoalColors.divider),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => onSelectAndContinue(item.level),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      child: Row(
                        children: [
                          ApriIconBadge(icon: item.icon),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16,
                                    color: ApriGoalColors.textPrimary,
                                  ),
                                ),
                                if (item.level == ActivityLevelFive.light) ...[
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.transparent,
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: _recommendedChipBorderFg,
                                        width: 1,
                                      ),
                                    ),
                                    child: Text(
                                      l.recommendedOption,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: _recommendedChipBorderFg,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                ] else ...[
                                  const SizedBox(height: 8),
                                ],
                                Text(
                                  item.subtitle,
                                  style: const TextStyle(
                                    color: ApriGoalColors.textSecondary,
                                    height: 1.3,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: ApriGoalColors.textHint,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
          const SizedBox(height: 24),
          _backLinkUnderline(onBack, context: context, label: l.back),
        ],
      ),
    );
  }
}

class CalculatingStep extends StatefulWidget {
  const CalculatingStep({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<CalculatingStep> createState() => _CalculatingStepState();
}

class _CalculatingStepState extends State<CalculatingStep>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..addStatusListener((s) {
        if (s == AnimationStatus.completed) {
          widget.onDone();
        }
      });
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.all(32),
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                l.calculatingTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: ApriGoalColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l.calculatingSubtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: ApriGoalColors.textSecondary,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 40),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: LinearProgressIndicator(
                  value: Curves.easeInOut.transform(_c.value),
                  minHeight: 12,
                  backgroundColor:
                      ApriGoalColors.primary.withValues(alpha: 0.12),
                  color: ApriGoalColors.primary,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class ResultStep extends StatelessWidget {
  const ResultStep({
    super.key,
    required this.data,
    required this.onMeetApri,
    required this.onToJournal,
    required this.onBack,
  });

  final UserSetupData data;
  final VoidCallback onMeetApri;
  final VoidCallback onToJournal;
  final VoidCallback onBack;

  String _goalSubtitle(AppLocalizations l, AppFitnessGoal? g) {
    return switch (g ?? AppFitnessGoal.stayFit) {
      AppFitnessGoal.loseWeight => l.resultGoalLoseSubtitle,
      AppFitnessGoal.stayFit => l.resultGoalMaintainSubtitle,
      AppFitnessGoal.gainMuscle => l.resultGoalGainSubtitle,
    };
  }

  Widget _macroChip({
    required AppLocalizations l,
    required String title,
    required int grams,
    required Color bg,
    required Color fg,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 13,
                color: fg,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l.macroGrams('$grams'),
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 18,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<TextSpan> _dualKcalChunks(int calories) {
    final s = calories.toString();
    final mid = s.length ~/ 2;
    return [
      TextSpan(
        text: s.substring(0, mid),
        style: const TextStyle(
          color: _dualKcalFirst,
          fontSize: 64,
          fontWeight: FontWeight.w800,
        ),
      ),
      TextSpan(
        text: s.substring(mid),
        style: const TextStyle(
          color: _dualKcalSecond,
          fontSize: 64,
          fontWeight: FontWeight.w800,
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final hb = data.computeHarris();
    final m = data.computeMacros();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l.resultEyebrow,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      letterSpacing: 1.6,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: ApriGoalColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    l.resultTitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: ApriGoalColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _goalSubtitle(l, data.goal),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 15,
                      color: ApriGoalColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: ApriGoalColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: ApriGoalColors.divider),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.dailyTargetLabel,
                          style: TextStyle(
                            letterSpacing: 2,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: ApriGoalColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text.rich(
                          TextSpan(
                            children: [
                              ..._dualKcalChunks(hb.dailyCalories),
                              TextSpan(
                                text: l.unitKcal,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: ApriGoalColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),
                        Row(
                          children: [
                            _macroChip(
                              l: l,
                              title: l.macroProtein,
                              grams: m.proteinG,
                              bg: _macroBilBg,
                              fg: _macroBilFg,
                            ),
                            const SizedBox(width: 8),
                            _macroChip(
                              l: l,
                              title: l.macroFat,
                              grams: m.fatG,
                              bg: _macroFatBg,
                              fg: _macroFatFg,
                            ),
                            const SizedBox(width: 8),
                            _macroChip(
                              l: l,
                              title: l.macroCarbs,
                              grams: m.carbsG,
                              bg: _macroCarbBg,
                              fg: _macroCarbFg,
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Text(
                          l.bmrTdeeLine(
                            '${hb.bmr.round()}',
                            '${hb.tdee.round()}',
                          ),
                          style: const TextStyle(
                            fontSize: 12,
                            color: _bmrTdeeColor,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    l.resultFooter,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: ApriGoalColors.textSecondary.withValues(alpha: 0.95),
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: GestureDetector(
                      onTap: onBack,
                      child: Text(
                        l.back,
                        style: TextStyle(
                          decoration: TextDecoration.underline,
                          decorationColor:
                              ApriGoalColors.textSecondary,
                          color: ApriGoalColors.textSecondary,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: onMeetApri,
            style: _onboardingDarkButton,
            child: Text(l.meetApri),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: onToJournal,
            style: _onboardingOutlinedButton,
            child: Text(l.goToJournal),
          ),
          SizedBox(height: MediaQuery.paddingOf(context).bottom + 8),
        ],
      ),
    );
  }
}
