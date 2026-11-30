import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../l10n/l10n_ext.dart';
import 'shell_scaffold.dart';
import '../features/auth/screens/auth_screen.dart';
import '../features/auth/screens/forgot_password_screen.dart';
import '../features/auth/screens/reset_password_screen.dart';
import '../features/auth/screens/verify_email_screen.dart';
import '../features/dashboard/screens/dashboard_screen.dart';
import '../features/goals/screens/create_goal_screen.dart';
import '../features/goals/screens/goals_screen.dart';
import '../features/recipes/models/food_item_model.dart';
import '../features/recipes/screens/food_detail_screen.dart';
import '../features/recipes/screens/recipes_screen.dart';
import '../features/nutrition/screens/create_dish_screen.dart';
import '../features/nutrition/screens/manual_entry_screen.dart';
import '../features/nutrition/screens/recipe_detail_screen.dart';
import '../features/onboarding/apri_intro_gate.dart';
import '../features/onboarding/onboarding_gate.dart';
import '../features/onboarding/screens/apri_intro_screen.dart';
import '../features/onboarding/screens/onboarding_screen.dart';
import '../features/onboarding/screens/user_setup_screen.dart';
import '../features/onboarding/user_setup_gate.dart';
import '../features/profile/screens/profile_screen.dart';
import '../features/progress/screens/progress_screen.dart';
import '../features/vision/screens/vision_screen.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

/// Deep link Firebase Auth: скидання пароля.
bool isPasswordResetDeepLink(Uri uri) {
  return uri.path.contains('__/auth/action') &&
      uri.queryParameters['mode'] == 'resetPassword';
}

String? passwordResetOobCode(Uri uri) {
  if (!isPasswordResetDeepLink(uri)) return null;
  final code = uri.queryParameters['oobCode'];
  return code != null && code.isNotEmpty ? code : null;
}

void navigateToPasswordReset(GoRouter router, String oobCode) {
  router.push('/reset-password', extra: oobCode);
}

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(
    Stream<dynamic> stream, {
    this.beforeNotify,
  }) {
    _subscription = stream.listen((_) async {
      if (beforeNotify != null) await beforeNotify!();
      notifyListeners();
    });
  }

  final Future<void> Function()? beforeNotify;
  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

GoRouter createApriGoalRouter({
  required GoRouterRefreshStream refreshListenable,
  required OnboardingGate onboardingGate,
  required ApriIntroGate apriIntroGate,
  required UserSetupGate userSetupGate,
}) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    refreshListenable: refreshListenable,
    initialLocation: '/',
    redirect: (context, state) async {
      final loc = state.matchedLocation;
      final user = FirebaseAuth.instance.currentUser;

      /// Немає сесії (вихід / видалення акаунту) — показуємо лише авторизацію.
      if (user == null) {
        if (loc != '/auth' &&
            loc != '/forgot-password' &&
            loc != '/reset-password') {
          return '/auth';
        }
        return null;
      }

      if (!user.emailVerified) {
        if (loc != '/verify-email' && loc != '/reset-password') {
          return '/verify-email';
        }
        return null;
      }

      if (onboardingGate.needsOnboarding) {
        if (loc != '/onboarding') return '/onboarding';
        return null;
      }

      await userSetupGate.syncFromCurrentUser();
      if (userSetupGate.needsSetup) {
        if (loc != '/user-setup') return '/user-setup';
        return null;
      }

      if (!apriIntroGate.completed) {
        if (loc != '/apri-intro') return '/apri-intro';
        return null;
      }

      if (loc == '/apri-intro') {
        return '/';
      }
      if (loc == '/auth' ||
          loc == '/forgot-password' ||
          loc == '/verify-email' ||
          loc == '/onboarding' ||
          loc == '/user-setup') {
        return '/dashboard';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/dashboard',
        redirect: (context, state) => '/',
      ),
      GoRoute(
        path: '/auth',
        builder: (context, state) {
          final showSuccess =
              state.uri.queryParameters['passwordReset'] == '1';
          final initialLoginTab =
              state.uri.queryParameters['tab'] == 'login';
          return AuthScreen(
            showPasswordResetSuccess: showSuccess,
            initialLoginTab: initialLoginTab,
          );
        },
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) {
          final email = state.uri.queryParameters['email'];
          return ForgotPasswordScreen(
            initialEmail: email?.trim().isNotEmpty == true ? email!.trim() : null,
          );
        },
      ),
      GoRoute(
        path: '/reset-password',
        builder: (context, state) {
          final oobCode = state.extra is String ? state.extra! as String : '';
          return ResetPasswordScreen(oobCode: oobCode);
        },
      ),
      GoRoute(
        path: '/verify-email',
        builder: (context, state) => const VerifyEmailScreen(),
      ),
      GoRoute(
        path: '/apri-intro',
        builder: (context, state) =>
            ApriIntroScreen(apriIntroGate: apriIntroGate),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) =>
            OnboardingScreen(onboardingGate: onboardingGate),
      ),
      GoRoute(
        path: '/user-setup',
        builder: (context, state) => const UserSetupScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return ShellScaffold(
            navigationShell: navigationShell,
            child: navigationShell,
          );
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/progress',
                builder: (context, state) => const ProgressScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/vision',
                builder: (context, state) => const VisionScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/nutrition',
                builder: (context, state) => const RecipesScreen(),
                routes: [
                  GoRoute(
                    path: 'create-dish',
                    builder: (context, state) {
                      final extra = state.extra;
                      if (extra is CreateDishScreenArgs) {
                        return CreateDishScreen(args: extra);
                      }
                      return const CreateDishScreen();
                    },
                  ),
                  GoRoute(
                    path: 'manual-entry',
                    builder: (context, state) {
                      final extra = state.extra;
                      if (extra is ManualEntryScreenArgs) {
                        return ManualEntryScreen(args: extra);
                      }
                      return Scaffold(
                        body: Center(child: Text(context.l10n.noArguments)),
                      );
                    },
                  ),
                  GoRoute(
                    path: 'food',
                    builder: (context, state) {
                      final extra = state.extra;
                      if (extra is FoodDetailScreenExtra) {
                        return FoodDetailScreen(
                          food: extra.food,
                          initialMealType: extra.initialMealType,
                        );
                      }
                      final food = extra as FoodItemModel?;
                      if (food == null) {
                        return Scaffold(
                          body: Center(
                            child: Text(context.l10n.noProductData),
                          ),
                        );
                      }
                      return FoodDetailScreen(food: food);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/goals',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const GoalsScreen(),
        routes: [
          GoRoute(
            path: 'create',
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const CreateGoalScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/recipe/:rid',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final rid = state.pathParameters['rid'] ?? '';
          return RecipeDetailScreen(recipeId: rid);
        },
      ),
    ],
  );
}
