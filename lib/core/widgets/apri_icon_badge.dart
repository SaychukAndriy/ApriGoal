import 'package:flutter/material.dart';

/// Лаконічна іконка ApriGoal: #2D5A27 на фоні #F0F4EF, 36×36.
class ApriIconBadge extends StatelessWidget {
  const ApriIconBadge({super.key, required this.icon});

  final IconData icon;

  static const Color background = Color(0xFFF0F4EF);
  static const Color foreground = Color(0xFF2D5A27);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: foreground, size: 20),
    );
  }
}
