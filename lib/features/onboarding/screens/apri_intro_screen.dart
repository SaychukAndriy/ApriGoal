import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive_layout.dart';
import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n_ext.dart';
import '../apri_intro_gate.dart';

class ApriSlideData {
  const ApriSlideData({
    required this.emoji,
    this.iconBg,
    this.iconGradient,
    required this.title,
    required this.body,
    this.examples = const [],
    this.examplesQuoted = false,
    this.badge,
    this.badgeBg,
    this.badgeFg,
    this.finalCtaLabel,
  });

  final String emoji;
  final Color? iconBg;
  final LinearGradient? iconGradient;
  final String title;
  final String body;
  final List<String> examples;

  /// Показувати символ « зліва (слайди з голосом/текстом).
  final bool examplesQuoted;
  final String? badge;

  /// Фон контейнера бейджа.
  final Color? badgeBg;
  final Color? badgeFg;

  /// Якщо не null — останній слайд із цією CTA замість «Далі».
  final String? finalCtaLabel;
}

class ApriIntroScreen extends StatefulWidget {
  const ApriIntroScreen({
    super.key,
    required this.apriIntroGate,
  });

  final ApriIntroGate apriIntroGate;

  @override
  State<ApriIntroScreen> createState() => _ApriIntroScreenState();
}

class _ApriIntroScreenState extends State<ApriIntroScreen> {
  late final PageController _controller;
  int _page = 0;

  static const _headerLabel = Color(0xFF9B9B9B);
  static const _titleColor = Color(0xFF1C1C1E);
  static const _bodyColor = Color(0xFF6B6B6B);
  static const _exampleBg = Color(0xFFF5F5F5);
  static const _exampleFg = Color(0xFF6B6B6B);
  static const _guillemetColor = Color(0xFFB0B0B0);

  List<ApriSlideData> _slides(AppLocalizations l) => [
        ApriSlideData(
          emoji: '🎤',
          iconBg: const Color(0xFFFFF0E8),
          title: l.apriIntroSlide1Title,
          body: l.apriIntroSlide1Body,
          examplesQuoted: true,
          examples: [
            l.apriIntroSlide1Example1,
            l.apriIntroSlide1Example2,
          ],
        ),
        ApriSlideData(
          emoji: '📷',
          iconBg: const Color(0xFFE3F4FF),
          title: l.apriIntroSlide2Title,
          body: l.apriIntroSlide2Body,
          examples: [
            l.apriIntroSlide2Example1,
            l.apriIntroSlide2Example2,
            l.apriIntroSlide2Example3,
          ],
        ),
        ApriSlideData(
          emoji: '📋',
          iconBg: const Color(0xFFE8F5E9),
          title: l.apriIntroSlide3Title,
          body: l.apriIntroSlide3Body,
          examplesQuoted: true,
          examples: [
            l.apriIntroSlide3Example1,
            l.apriIntroSlide3Example2,
            l.apriIntroSlide3Example3,
          ],
        ),
        ApriSlideData(
          emoji: '🔄',
          iconBg: const Color(0xFFFFE8EE),
          title: l.apriIntroSlide4Title,
          body: l.apriIntroSlide4Body,
          examplesQuoted: true,
          examples: [
            l.apriIntroSlide4Example1,
            l.apriIntroSlide4Example2,
          ],
        ),
        ApriSlideData(
          emoji: '📊',
          iconBg: const Color(0xFFF0EBFF),
          title: l.apriIntroSlide5Title,
          body: l.apriIntroSlide5Body,
          badge: l.apriIntroSlide5Badge,
          badgeBg: ApriGoalColors.accent,
          badgeFg: Colors.white,
          examplesQuoted: true,
          examples: [
            l.apriIntroSlide5Example1,
            l.apriIntroSlide5Example2,
          ],
        ),
        ApriSlideData(
          emoji: '🧠',
          iconBg: const Color(0xFFE8F5E0),
          title: l.apriIntroSlide6Title,
          body: l.apriIntroSlide6Body,
          badge: l.apriIntroSlide6Badge,
          badgeBg: const Color(0xFF7C5CBD),
          badgeFg: Colors.white,
          examplesQuoted: true,
          examples: [
            l.apriIntroSlide6Example1,
            l.apriIntroSlide6Example2,
          ],
        ),
        ApriSlideData(
          emoji: '✨',
          iconGradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              ApriGoalColors.onboardingGradient.colors.first,
              ApriGoalColors.onboardingGradient.colors.last,
            ],
          ),
          title: l.apriIntroSlide7Title,
          body: l.apriIntroSlide7Body,
          finalCtaLabel: l.goToJournal,
        ),
      ];

  @override
  void initState() {
    super.initState();
    _controller = PageController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onPrimaryTap(List<ApriSlideData> slides) async {
    final isLast = _page >= slides.length - 1;
    if (!isLast) {
      await _controller.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
      return;
    }
    await widget.apriIntroGate.completeWithNotificationPermission();
    if (!mounted) return;
    context.go('/');
  }

  Widget _badge(ApriSlideData d) {
    if (d.badge == null) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: d.badgeBg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        d.badge!,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: d.badgeFg,
        ),
      ),
    );
  }

  Widget _iconCircle(ApriSlideData d) {
    return Container(
      width: 48,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: d.iconGradient != null ? null : d.iconBg,
        gradient: d.iconGradient,
      ),
      child: Text(d.emoji, style: const TextStyle(fontSize: 24)),
    );
  }

  Widget _examples(ApriSlideData d) {
    if (d.examples.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 14),
        for (final line in d.examples)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: _exampleBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (d.examplesQuoted) ...[
                    const Text(
                      '«',
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.35,
                        color: _guillemetColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],
                  Expanded(
                    child: Text(
                      line,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.35,
                        color: _exampleFg,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _slideCard(ApriSlideData d) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: _iconCircle(d)),
              const SizedBox(height: 16),
              Text(
                d.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  height: 1.25,
                  color: _titleColor,
                ),
              ),
              SizedBox(height: d.badge != null ? 8 : 10),
              if (d.badge != null) Center(child: _badge(d)),
              if (d.badge != null) const SizedBox(height: 4),
              Text(
                d.body,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.45,
                  color: _bodyColor,
                ),
              ),
              _examples(d),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final slides = _slides(l);
    final kb = MediaQuery.viewInsetsOf(context).bottom;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: ApriGoalColors.onboardingGradient,
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AdaptiveLayout.gap(context, 20),
                  vertical: AdaptiveLayout.gap(context, 10),
                ),
                child: AdaptiveContent(
                  padding: EdgeInsets.zero,
                  child: Text(
                    l.apriIntroHeader(
                      '${_page + 1}',
                      '${slides.length}',
                    ).toUpperCase(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11,
                      letterSpacing: 0.85,
                      fontWeight: FontWeight.w700,
                      color: _headerLabel,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  physics: const BouncingScrollPhysics(),
                  itemCount: slides.length,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemBuilder: (context, i) => LayoutBuilder(
                    builder: (context, constraints) {
                      final maxW = MediaQuery.sizeOf(context).width >
                              AdaptiveLayout.tabletBreakpoint
                          ? AdaptiveLayout.maxContentWidth
                          : 420.0;
                      return Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: maxW,
                            maxHeight: constraints.maxHeight,
                          ),
                          child: _slideCard(slides[i]),
                        ),
                      );
                    },
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  AdaptiveLayout.gap(context, 22),
                  AdaptiveLayout.gap(context, 4),
                  AdaptiveLayout.gap(context, 22),
                  AdaptiveLayout.gap(context, 14) + kb,
                ),
                child: AdaptiveContent(
                  padding: EdgeInsets.zero,
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      onPressed: () => _onPrimaryTap(slides),
                      style: FilledButton.styleFrom(
                        backgroundColor: _titleColor,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        slides[_page].finalCtaLabel ?? l.next,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
