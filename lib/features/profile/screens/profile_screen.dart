import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/theme.dart';
import '../../../core/widgets/apri_icon_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/auth_error_l10n.dart';
import '../../auth/bloc/auth_bloc.dart';
import 'profile_app_settings_screen.dart';
import 'profile_custom_settings_screen.dart';
import 'profile_edit_screen.dart';
import 'profile_goals_screen.dart';
import 'profile_notifications_screen.dart';

const Color _cardBorder = Color(0xFFE5E5E5);

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _unreadMessages = 0;

  @override
  void initState() {
    super.initState();
    _loadUnread();
  }

  Future<void> _loadUnread() async {
    final p = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _unreadMessages = p.getInt('profile_inbox_unread') ?? 0;
      });
    }
  }

  void _push(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  void _deleteAccount() {
    context.read<AuthBloc>().add(AuthDeleteAccountRequested());
  }

  void _onDeletePressed() {
    final l10n = AppLocalizations.of(context)!;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteAccountConfirmTitle),
        content: Text(l10n.deleteAccountConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _deleteAccount();
            },
            child: Text(
              l10n.delete,
              style: const TextStyle(color: ApriGoalColors.error),
            ),
          ),
        ],
      ),
    );
  }

  Widget _borderCard({required Widget child}) {
    return Material(
      color: ApriGoalColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: _cardBorder),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          current is AuthError && previous is AuthLoading,
      listener: (context, state) {
        if (state is! AuthError) return;
        final snackL10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${snackL10n.deleteAccountFailedPrefix} ${resolveAuthError(snackL10n, errorCode: state.errorCode, fallback: state.fallback)} ${snackL10n.deleteAccountFailedSuffix}',
            ),
          ),
        );
      },
      child: Scaffold(
      backgroundColor: ApriGoalColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: Text(l10n.settingsTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          Row(
            children: [
              Expanded(
                child: _borderCard(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _push(_ProfileInboxScreen(l10n: l10n)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          ApriIconBadge(icon: PhosphorIconsLight.envelopeSimple),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.messagesCard,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                          if (_unreadMessages > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: ApriGoalColors.error,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '$_unreadMessages',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _borderCard(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _push(_ProfileTipsScreen(l10n: l10n)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          ApriIconBadge(icon: PhosphorIconsLight.chatCircle),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.tipsCard,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: _borderCard(
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  showDialog<void>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text(l10n.supportDialogTitle),
                      content: Text(l10n.supportDialogBody),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: Text(l10n.ok),
                        ),
                      ],
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: Text(
                      l10n.supportServiceFullWidth,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              l10n.sectionSettings,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 13,
                color: ApriGoalColors.textSecondary,
              ),
            ),
          ),
          _borderCard(
            child: Column(
              children: [
                _settingsTile(
                  icon: PhosphorIconsLight.user,
                  title: l10n.tileProfileTitle,
                  subtitle: l10n.tileProfileSubtitle,
                  onTap: () => _push(const ProfileEditScreen()),
                ),
                const Divider(height: 1, color: _cardBorder),
                _settingsTile(
                  icon: PhosphorIconsLight.target,
                  title: l10n.tileGoalsTitle,
                  subtitle: l10n.tileGoalsSubtitle,
                  onTap: () => _push(const ProfileGoalsScreen()),
                ),
                const Divider(height: 1, color: _cardBorder),
                _settingsTile(
                  icon: PhosphorIconsLight.bell,
                  title: l10n.tileNotificationsTitle,
                  subtitle: l10n.tileNotificationsSubtitle,
                  onTap: () => _push(const ProfileNotificationsScreen()),
                ),
                const Divider(height: 1, color: _cardBorder),
                _settingsTile(
                  icon: PhosphorIconsLight.gear,
                  title: l10n.tileCustomSettingsTitle,
                  subtitle: l10n.tileCustomSettingsSubtitle,
                  onTap: () => _push(const ProfileCustomSettingsScreen()),
                ),
                const Divider(height: 1, color: _cardBorder),
                _settingsTile(
                  icon: PhosphorIconsLight.deviceMobile,
                  title: l10n.tileAppTitle,
                  subtitle: l10n.tileAppSubtitle,
                  onTap: () =>
                      _push(const ProfileAppSettingsScreen()),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              l10n.sectionAccount,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 13,
                color: ApriGoalColors.textSecondary,
              ),
            ),
          ),
          TextButton(
            onPressed: () =>
                context.read<AuthBloc>().add(AuthSignOutRequested()),
            child: Text(
              l10n.signOut,
              style: const TextStyle(
                color: ApriGoalColors.error,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
          ),
          TextButton(
            onPressed: _onDeletePressed,
            style: TextButton.styleFrom(
              foregroundColor: ApriGoalColors.textHint,
              textStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            child: Text(l10n.deleteAccount),
          ),
        ],
      ),
    ),
    );
  }

  Widget _settingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            ApriIconBadge(icon: icon),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: ApriGoalColors.textSecondary,
                      fontSize: 13,
                      height: 1.25,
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
    );
  }
}

class _ProfileInboxScreen extends StatelessWidget {
  const _ProfileInboxScreen({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ApriGoalColors.background,
      appBar: AppBar(title: Text(l10n.inboxTitle)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l10n.inboxPlaceholder,
            textAlign: TextAlign.center,
            style: const TextStyle(color: ApriGoalColors.textSecondary),
          ),
        ),
      ),
    );
  }
}

class _ProfileTipsScreen extends StatelessWidget {
  const _ProfileTipsScreen({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ApriGoalColors.background,
      appBar: AppBar(title: Text(l10n.tipsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            l10n.tipsPlaceholder,
            style: const TextStyle(
              fontSize: 15,
              height: 1.45,
              color: ApriGoalColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
