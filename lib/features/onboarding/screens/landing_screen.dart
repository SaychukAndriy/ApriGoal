import 'package:flutter/material.dart';

import '../../../core/adaptive_layout.dart';
import '../../../l10n/l10n_ext.dart';

/// Привітальний екран перед квізом онбордингу.
class LandingScreen extends StatelessWidget {
  const LandingScreen({
    super.key,
    required this.onBegin,
  });

  final VoidCallback onBegin;

  static const _hint = Color(0xFF9B9B9B);
  static const _body = Color(0xFF6B6B6B);
  static const _titleDark = Color(0xFF1C1C1E);
  static const _titleGreen = Color(0xFF2D5A27);
  static const _line = Color(0xFFE5E5E5);
  static const _btnBg = Color(0xFF1C1C1E);

  Widget _topRibbon(BuildContext context) {
    final l = context.l10n;
    final line = Expanded(
      child: Container(height: 1, color: _line),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          line,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text(
              l.landingRibbon,
              textAlign: TextAlign.center,
              style: const TextStyle(
                letterSpacing: 1.5,
                color: _hint,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          line,
        ],
      ),
    );
  }

  Widget _benefitBlock({
    required String numLabel,
    required String title,
    required String subtitle,
    bool bottomDivider = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 32,
              child: Text(
                numLabel,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: _hint,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: _titleDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.38,
                      color: _body,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (bottomDivider) ...[
          const SizedBox(height: 22),
          const Divider(height: 1, thickness: 1, color: _line),
          const SizedBox(height: 22),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final bottomPad = MediaQuery.paddingOf(context).bottom;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AdaptiveLayout.gap(context, 22),
        AdaptiveLayout.gap(context, 48),
        AdaptiveLayout.gap(context, 22),
        bottomPad + AdaptiveLayout.gap(context, 20),
      ),
      child: AdaptiveContent(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: AdaptiveLayout.gap(context, 24)),
            _topRibbon(context),
          const SizedBox(height: 32),
          Text(
            l.landingWelcomePrefix,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              color: _body,
              height: 1.3,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text.rich(
            const TextSpan(
              children: [
                TextSpan(
                  text: 'Apri',
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w800,
                    height: 1.05,
                    letterSpacing: -1.2,
                    color: _titleDark,
                  ),
                ),
                TextSpan(
                  text: 'Goal',
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w800,
                    height: 1.05,
                    letterSpacing: -1.2,
                    color: _titleGreen,
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Text(
            l.landingTagline,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              height: 1.45,
              color: _body,
            ),
          ),
          const SizedBox(height: 36),
          _benefitBlock(
            numLabel: '01',
            title: l.landingBenefit1Title,
            subtitle: l.landingBenefit1Subtitle,
            bottomDivider: true,
          ),
          _benefitBlock(
            numLabel: '02',
            title: l.landingBenefit2Title,
            subtitle: l.landingBenefit2Subtitle,
            bottomDivider: true,
          ),
          _benefitBlock(
            numLabel: '03',
            title: l.landingBenefit3Title,
            subtitle: l.landingBenefit3Subtitle,
            bottomDivider: false,
          ),
          const SizedBox(height: 36),
          Center(
            child: FilledButton(
              onPressed: onBegin,
              style: FilledButton.styleFrom(
                elevation: 0,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                backgroundColor: _btnBg,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 36,
                  vertical: 18,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(50),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l.begin,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 20,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 36),
          Text(
            l.landingFooter,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              height: 1.42,
              color: _hint,
            ),
          ),
          SizedBox(height: AdaptiveLayout.gap(context, 20)),
        ],
        ),
      ),
    );
  }
}
