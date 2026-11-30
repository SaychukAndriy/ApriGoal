import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'app_locale.dart';
import '../l10n/app_localizations.dart';

class ShellScaffold extends StatelessWidget {
  const ShellScaffold({
    super.key,
    required this.navigationShell,
    required this.child,
  });

  final StatefulNavigationShell navigationShell;
  final Widget child;

  static const _active = Color(0xFF2D5A27);
  static const _inactive = Color(0xFF9B9B9B);

  void _onTap(int index) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      navigationShell.goBranch(
        index,
        initialLocation: index == navigationShell.currentIndex,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final localeCtrl = AppLocaleScope.of(context);
    return ListenableBuilder(
      listenable: localeCtrl,
      builder: (context, _) {
        final l10n = AppLocalizations.of(context)!;
        return _buildScaffold(context, l10n);
      },
    );
  }

  Widget _buildScaffold(BuildContext context, AppLocalizations l10n) {
    return Scaffold(
      body: child,
      bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        height: 70,
        elevation: 0,
        padding: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _navItem(context, 0, Icons.calendar_today, l10n.navJournal),
            _navItem(context, 1, Icons.bar_chart, l10n.navProgress),
            _apriCenterItem(),
            _navItem(context, 3, Icons.restaurant_menu, l10n.navRecipes),
            _navItem(context, 4, Icons.person, l10n.navProfile),
          ],
        ),
      ),
    );
  }

  Widget _apriCenterItem() {
    final isActive = navigationShell.currentIndex == 2;
    return InkWell(
      onTap: () => _onTap(2),
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: 60,
        height: 56,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Material(
              color: _active,
              elevation: isActive ? 4 : 3,
              shadowColor: _active.withValues(alpha: 0.35),
              shape: const CircleBorder(),
              child: const SizedBox(
                width: 36,
                height: 36,
                child: Center(
                  child: Text(
                    '✦',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      height: 1,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Apri',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 9,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive ? _active : _inactive,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _navItem(
    BuildContext context,
    int index,
    IconData icon,
    String label,
  ) {
    final isActive = navigationShell.currentIndex == index;
    return InkWell(
      onTap: () => _onTap(index),
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: 60,
        height: 56,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isActive ? _active : _inactive,
              size: 22,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 9,
                color: isActive ? _active : _inactive,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
