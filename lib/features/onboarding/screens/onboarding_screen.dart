import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive_layout.dart';
import '../../../core/theme.dart';
import '../models/user_setup_data.dart';
import '../onboarding_gate.dart';
import '../pending_user_setup_storage.dart';
import '../utils/harris_benedict.dart';
import 'landing_screen.dart';
import 'onboarding_steps.dart';

/// Реєстрація/вхід → квіз → знайомство з Apri (після логіну керує [GoRouter.redirect]).
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onboardingGate});

  final OnboardingGate onboardingGate;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _page = PageController();
  final _data = UserSetupData();

  /// 0: welcome · 1: ціль … 6: активність … 8: результат
  int _index = 0;

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  void _next() {
    FocusScope.of(context).unfocus();
    _page.nextPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  void _back() {
    FocusScope.of(context).unfocus();
    if (_index <= 0) return;
    _page.previousPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  void _backFromResult() {
    FocusScope.of(context).unfocus();
    _page.animateToPage(
      6,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _finishAfterOnboarding() async {
    await PendingUserSetupStorage.save(_data);
    await PendingUserSetupStorage.flushToFirestoreIfNeeded();
    await widget.onboardingGate.setCompleted();
    if (!mounted) return;
    context.go('/apri-intro');
  }

  @override
  Widget build(BuildContext context) {
    final stripStep =
        (_index - 1).clamp(0, onboardingQuizStepCount() - 1);
    final showQuizStrip =
        _index >= 1 && _index <= onboardingQuizStepCount();

    final pageChild = PageView(
      controller: _page,
      physics: const NeverScrollableScrollPhysics(),
      onPageChanged: (i) => setState(() => _index = i),
      children: [
        LandingScreen(onBegin: _next),
        GoalStep(
          data: _data,
          onChanged: (g) => setState(() => _data.goal = g),
          onContinue: _next,
          onBack: _back,
        ),
        GenderStep(
          data: _data,
          onPickFemale: () => setState(() {
            _data.gender = HbGender.female;
            _data.genderPreferNotSay = false;
            _data.genderChosen = true;
          }),
          onPickMale: () => setState(() {
            _data.gender = HbGender.male;
            _data.genderPreferNotSay = false;
            _data.genderChosen = true;
          }),
          onContinue: _next,
          onBack: _back,
        ),
        BirthDateStep(
          birthDate: _data.birthDate,
          onBirthDateChanged: (d) => setState(() {
            _data.birthDate = d;
            if (d != null) _data.birthYear = d.year;
          }),
          onContinue: _next,
          onBack: _back,
        ),
        HeightWeightStep(
          heightCm: _data.heightCm,
          weightKg: _data.weightKg,
          onHeightChanged: (h) =>
              setState(() => _data.heightCm = h.clamp(130.0, 230.0)),
          onWeightChanged: (w) =>
              setState(() => _data.weightKg = w.clamp(35.0, 220.0)),
          onContinue: _next,
          onBack: _back,
        ),
        TargetWeightStep(
          fromWeightKg: _data.weightKg,
          targetWeightKg: _data.targetWeightKg,
          onChanged: (v) => setState(() => _data.targetWeightKg = v),
          onContinue: _next,
          onBack: _back,
        ),
        ActivityStep(
          onSelectAndContinue: (a) {
            setState(() => _data.activity = a);
            _next();
          },
          onBack: _back,
        ),
        CalculatingStep(
          onDone: () {
            if (!mounted) return;
            _page.nextPage(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOut,
            );
          },
        ),
        ResultStep(
          data: _data,
          onMeetApri: _finishAfterOnboarding,
          onToJournal: _finishAfterOnboarding,
          onBack: _backFromResult,
        ),
      ],
    );

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: ApriGoalColors.onboardingGradient,
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showQuizStrip) buildQuizProgressBars(stripStep),
              Expanded(
                child: AdaptiveContent(
                  padding: EdgeInsets.zero,
                  child: pageChild,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
