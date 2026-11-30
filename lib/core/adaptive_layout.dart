import 'package:flutter/material.dart';

/// Адаптивні відступи та ширина для auth / onboarding.
abstract final class AdaptiveLayout {
  static const tabletBreakpoint = 600.0;
  static const maxContentWidth = 480.0;

  static double scaleOf(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final shortest = size.height < size.width ? size.height : size.width;
    return (shortest / 390).clamp(0.85, 1.15);
  }

  static double sp(BuildContext context, double size) =>
      size * scaleOf(context);

  static double gap(BuildContext context, double value) =>
      value * scaleOf(context);
}

/// Центрує контент і обмежує ширину на планшетах (>600px).
class AdaptiveContent extends StatelessWidget {
  const AdaptiveContent({
    super.key,
    required this.child,
    this.padding,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    Widget content = child;
    if (padding != null) {
      content = Padding(padding: padding!, child: content);
    }
    if (width <= AdaptiveLayout.tabletBreakpoint) return content;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AdaptiveLayout.maxContentWidth,
        ),
        child: content,
      ),
    );
  }
}
