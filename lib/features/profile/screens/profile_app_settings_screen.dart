import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';

import '../../../core/app_locale.dart';
import '../../../core/theme.dart';

/// Налаштування застосунку: мова інтерфейсу (UK/EN).
class ProfileAppSettingsScreen extends StatelessWidget {
  const ProfileAppSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ctrl = AppLocaleScope.of(context);
    final current = ctrl.locale.languageCode;

    return Scaffold(
      backgroundColor: ApriGoalColors.background,
      appBar: AppBar(
        title: Text(l10n.appAppearanceTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Text(
            l10n.languageSectionTitle,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 13,
              color: ApriGoalColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            elevation: 0,
            color: ApriGoalColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: Color(0xFFE5E5E5)),
            ),
            child: Column(
              children: [
                RadioListTile<String>(
                  title: Text(l10n.languageUkrainian),
                  value: 'uk',
                  groupValue: current,
                  onChanged: (v) async {
                    if (v == null) return;
                    await ctrl.setLocale(const Locale('uk'));
                  },
                ),
                const Divider(height: 1),
                RadioListTile<String>(
                  title: Text(l10n.languageEnglish),
                  value: 'en',
                  groupValue: current,
                  onChanged: (v) async {
                    if (v == null) return;
                    await ctrl.setLocale(const Locale('en'));
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
