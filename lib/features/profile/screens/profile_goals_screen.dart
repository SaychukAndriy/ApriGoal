import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n_ext.dart';
import '../../dashboard/bloc/dashboard_bloc.dart';
import '../../onboarding/models/user_setup_data.dart';
import '../../onboarding/screens/onboarding_steps.dart';
import '../../onboarding/utils/harris_benedict.dart';
import '../user_setup_firestore.dart';

const _kProfileSetupCache = 'user_setup_profile_cache';

String _fmtDdMmYyyy(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

String _fmtWeight(double v) => v.truncateToDouble() == v
    ? '${v.toInt()}'
    : v.toStringAsFixed(1);

List<
    ({
      ActivityLevelFive level,
      String emoji,
      String title,
      String subtitle,
    })> _profileActivityLevels(AppLocalizations l10n) =>
    [
      (
        level: ActivityLevelFive.sedentary,
        emoji: '🪑',
        title: l10n.profileActivitySedentaryTitle,
        subtitle: l10n.profileActivitySedentarySubtitle,
      ),
      (
        level: ActivityLevelFive.light,
        emoji: '🚶',
        title: l10n.profileActivityLightTitle,
        subtitle: l10n.profileActivityLightSubtitle,
      ),
      (
        level: ActivityLevelFive.moderate,
        emoji: '🏃',
        title: l10n.profileActivityModerateTitle,
        subtitle: l10n.profileActivityModerateSubtitle,
      ),
      (
        level: ActivityLevelFive.high,
        emoji: '🏋️',
        title: l10n.profileActivityHighTitle,
        subtitle: l10n.profileActivityHighSubtitle,
      ),
      (
        level: ActivityLevelFive.veryHigh,
        emoji: '🔥',
        title: l10n.profileActivityVeryHighTitle,
        subtitle: l10n.profileActivityVeryHighSubtitle,
      ),
    ];

class ProfileGoalsScreen extends StatefulWidget {
  const ProfileGoalsScreen({super.key});

  @override
  State<ProfileGoalsScreen> createState() => _ProfileGoalsScreenState();
}

class _ProfileGoalsScreenState extends State<ProfileGoalsScreen> {
  late UserSetupData _data;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _data = UserSetupData();
    _load();
  }

  Future<void> _load() async {
    final u = FirebaseAuth.instance.currentUser;
    if (u == null) return;
    setState(() => _loading = true);
    try {
      final snap =
          await FirebaseFirestore.instance.collection('users').doc(u.uid).get();
      final d = snap.data() ?? {};
      if (mounted) {
        setState(() {
          _data = userSetupFromFirestoreMap(d);
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _data.birthDate ??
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
      setState(() {
        _data.birthDate = picked;
        _data.birthYear = picked.year;
      });
    }
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final u = FirebaseAuth.instance.currentUser;
    if (u == null) return;
    setState(() => _saving = true);
    try {
      final kcal = _data.computeHarris().dailyCalories;
      final email = u.email;
      final name = u.displayName ?? (email?.split('@').first ?? '');
      await FirebaseFirestore.instance.collection('users').doc(u.uid).set(
        {
          ..._data.toFirestore(email, name),
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
      final p = await SharedPreferences.getInstance();
      await p.setString(_kProfileSetupCache, _data.serialize());
      if (mounted) {
        context.read<DashboardBloc>().add(DashboardLoadRequested());
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.profileGoalsSavedNorm('$kcal')),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (_loading) {
      return Scaffold(
        backgroundColor: ApriGoalColors.background,
        appBar: AppBar(title: Text(l10n.profileGoalsTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final selectedF = _data.genderChosen &&
        !_data.genderPreferNotSay &&
        _data.gender == HbGender.female;
    final selectedM = _data.genderChosen &&
        !_data.genderPreferNotSay &&
        _data.gender == HbGender.male;

    return Scaffold(
      backgroundColor: ApriGoalColors.background,
      appBar: AppBar(
        title: Text(l10n.profileGoalsTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text(
            l10n.profileGoalsGender,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _squareSelect(
                  selected: selectedF,
                  emoji: '🌸',
                  label: l10n.profileGoalsFemale,
                  onTap: () => setState(() {
                    _data.gender = HbGender.female;
                    _data.genderPreferNotSay = false;
                    _data.genderChosen = true;
                  }),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _squareSelect(
                  selected: selectedM,
                  emoji: '🌿',
                  label: l10n.profileGoalsMale,
                  onTap: () => setState(() {
                    _data.gender = HbGender.male;
                    _data.genderPreferNotSay = false;
                    _data.genderChosen = true;
                  }),
                ),
              ),
            ],
          ),
          TextButton(
            onPressed: () => setState(() {
              _data.genderPreferNotSay = true;
              _data.genderChosen = true;
            }),
            child: Text(l10n.profileGoalsPreferNotSay),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.profileGoalsBirthDate,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Material(
            color: ApriGoalColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: Color(0xFFE5E5E5)),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: _pickBirthDate,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _data.birthDate != null
                            ? _fmtDdMmYyyy(_data.birthDate!)
                            : l10n.profileGoalsPickDate,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: _data.birthDate != null
                              ? ApriGoalColors.textPrimary
                              : ApriGoalColors.textHint,
                        ),
                      ),
                    ),
                    const Icon(Icons.calendar_today_rounded, size: 20),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.profileGoalsMainGoal,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 10),
          _goalTile(
            emoji: '🔻',
            title: l10n.profileGoalsLoseWeight,
            selected: _data.goal == AppFitnessGoal.loseWeight,
            onTap: () => setState(() => _data.goal = AppFitnessGoal.loseWeight),
          ),
          const SizedBox(height: 8),
          _goalTile(
            emoji: '➖',
            title: l10n.profileGoalsMaintain,
            selected: _data.goal == AppFitnessGoal.stayFit,
            onTap: () => setState(() => _data.goal = AppFitnessGoal.stayFit),
          ),
          const SizedBox(height: 8),
          _goalTile(
            emoji: '📈',
            title: l10n.profileGoalsGainWeight,
            selected: _data.goal == AppFitnessGoal.gainMuscle,
            onTap: () => setState(() => _data.goal = AppFitnessGoal.gainMuscle),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.profileGoalsHeightWeight,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 10),
          _metricRow(
            label: l10n.profileGoalsHeight,
            value: l10n.profileGoalsHeightValue('${_data.heightCm.round()}'),
            onEdit: () async {
              final h = await showOnboardingIntDialog(
                context,
                title: l10n.profileGoalsHeightDialog,
                initial: _data.heightCm.round().clamp(130, 230),
                min: 130,
                max: 230,
              );
              if (h != null && mounted) {
                setState(() => _data.heightCm = h.toDouble());
              }
            },
          ),
          const SizedBox(height: 8),
          _metricRow(
            label: l10n.profileGoalsCurrentWeight,
            value: l10n.profileGoalsWeightValue(_fmtWeight(_data.weightKg)),
            onEdit: () async {
              final w = await showOnboardingWeightInputDialog(
                context,
                title: l10n.profileGoalsCurrentWeightDialog,
                initial: _data.weightKg,
                min: 35,
                max: 220,
              );
              if (w != null && mounted) {
                setState(() => _data.weightKg = w);
              }
            },
          ),
          const SizedBox(height: 8),
          _metricRow(
            label: l10n.profileGoalsTargetWeight,
            value: l10n.profileGoalsWeightValue(_fmtWeight(_data.targetWeightKg)),
            onEdit: () async {
              final w = await showOnboardingWeightInputDialog(
                context,
                title: l10n.profileGoalsTargetWeightDialog,
                initial: _data.targetWeightKg,
                min: 35,
                max: 220,
              );
              if (w != null && mounted) {
                setState(() => _data.targetWeightKg = w);
              }
            },
          ),
          const SizedBox(height: 24),
          Text(
            l10n.profileGoalsActivityLevel,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 10),
          ..._profileActivityLevels(l10n).map((item) {
            final sel = _data.activity == item.level;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: ApriGoalColors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: sel ? ApriGoalColors.primary : const Color(0xFFE5E5E5),
                    width: sel ? 2 : 1,
                  ),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => setState(() => _data.activity = item.level),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Text(item.emoji, style: const TextStyle(fontSize: 24)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.subtitle,
                                style: const TextStyle(
                                  color: ApriGoalColors.textSecondary,
                                  fontSize: 13,
                                  height: 1.25,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 16),
          Text(
            l10n.profileGoalsEstimatedNorm(
              '${_data.computeHarris().dailyCalories}',
            ),
            style: const TextStyle(
              color: ApriGoalColors.textSecondary,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.profileGoalsSave),
          ),
        ],
      ),
    );
  }

  Widget _squareSelect({
    required bool selected,
    required String emoji,
    required String label,
    required VoidCallback onTap,
  }) {
    return AspectRatio(
      aspectRatio: 1,
      child: Material(
        color: ApriGoalColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: selected ? ApriGoalColors.primary : const Color(0xFFE5E5E5),
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 36)),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _goalTile({
    required String emoji,
    required String title,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: ApriGoalColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? ApriGoalColors.primary : const Color(0xFFE5E5E5),
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _metricRow({
    required String label,
    required String value,
    required Future<void> Function() onEdit,
  }) {
    return Material(
      color: ApriGoalColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE5E5E5)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => onEdit(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              const Icon(Icons.edit_outlined, size: 18, color: ApriGoalColors.textHint),
            ],
          ),
        ),
      ),
    );
  }
}
