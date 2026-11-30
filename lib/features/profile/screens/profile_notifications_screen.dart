import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../../l10n/l10n_ext.dart';
import '../widgets/notifications_settings_widget.dart';

class ProfileNotificationsScreen extends StatelessWidget {
  const ProfileNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ApriGoalColors.background,
      appBar: AppBar(
        title: Text(context.l10n.profileNotificationsTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Material(
            color: ApriGoalColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: Color(0xFFE5E5E5)),
            ),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: NotificationsSettingsWidget(),
            ),
          ),
        ],
      ),
    );
  }
}
