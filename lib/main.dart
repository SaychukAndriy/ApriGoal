import 'package:app_links/app_links.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/app_locale.dart';
import 'core/constants.dart';
import 'core/router.dart';
import 'core/services/notification_service.dart';
import 'core/theme.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/repository/auth_repository.dart';
import 'features/dashboard/bloc/dashboard_bloc.dart';
import 'features/dashboard/repository/dashboard_repository.dart';
import 'features/onboarding/apri_intro_gate.dart';
import 'features/onboarding/onboarding_gate.dart';
import 'features/onboarding/pending_user_setup_storage.dart';
import 'features/onboarding/user_setup_gate.dart';
import 'firebase_options.dart';
import 'l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await NotificationService.instance.init();

  final prefs = await SharedPreferences.getInstance();
  // Розклад без запиту дозволу; діалог — після Apri intro ([ApriIntroGate.completeWithNotificationPermission]).
  await NotificationService.instance.applySavedSchedules(prefs);

  final authRepository = AuthRepository();
  final authBloc = AuthBloc(repository: authRepository);
  final onboardingGate = await OnboardingGate.load();
  final apriIntroGate = await ApriIntroGate.load();
  final userSetupGate = await UserSetupGate.load();
  final localeController = AppLocaleController(prefs);
  final dashboardRepository = DashboardRepository();
  final dashboardBloc = DashboardBloc(repository: dashboardRepository);
  localeController.addListener(() {
    if (FirebaseAuth.instance.currentUser != null) {
      dashboardBloc.add(
        DashboardLoadRequested(locale: localeController.locale),
      );
    }
  });
  final authRefresh = GoRouterRefreshStream(
    authRepository.authStateChanges,
    beforeNotify: () async {
      await PendingUserSetupStorage.flushToFirestoreIfNeeded();
      await userSetupGate.syncFromCurrentUser();
      if (FirebaseAuth.instance.currentUser != null) {
        dashboardBloc.add(
          DashboardLoadRequested(locale: localeController.locale),
        );
      }
    },
  );
  final router = createApriGoalRouter(
    refreshListenable: authRefresh,
    onboardingGate: onboardingGate,
    apriIntroGate: apriIntroGate,
    userSetupGate: userSetupGate,
  );

  await _initDeepLinks(router);

  runApp(ApriGoalApp(
    router: router,
    authBloc: authBloc,
    dashboardBloc: dashboardBloc,
    localeController: localeController,
  ));
}

Future<void> _initDeepLinks(GoRouter router) async {
  final appLinks = AppLinks();

  void handleUri(Uri uri) {
    final oobCode = passwordResetOobCode(uri);
    if (oobCode != null) {
      navigateToPasswordReset(router, oobCode);
    }
  }

  final initialUri = await appLinks.getInitialLink();
  if (initialUri != null) {
    handleUri(initialUri);
  }

  appLinks.uriLinkStream.listen(handleUri);
}

class ApriGoalApp extends StatelessWidget {
  const ApriGoalApp({
    super.key,
    required this.router,
    required this.authBloc,
    required this.dashboardBloc,
    required this.localeController,
  });

  final GoRouter router;
  final AuthBloc authBloc;
  final DashboardBloc dashboardBloc;
  final AppLocaleController localeController;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: localeController,
      builder: (context, _) {
        return AppLocaleScope(
          controller: localeController,
          child: BlocProvider<AuthBloc>.value(
            value: authBloc,
            child: BlocProvider<DashboardBloc>.value(
              value: dashboardBloc,
              child: MaterialApp.router(
                title: AppConstants.appName,
                debugShowCheckedModeBanner: false,
                theme: buildApriGoalTheme(),
                routerConfig: router,
                locale: localeController.locale,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
              ),
            ),
          ),
        );
      },
    );
  }
}
