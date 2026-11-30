import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Застарілий маршрут: профіль із квізу зберігається після входу через
/// [PendingUserSetupStorage]. Екран лишено для сумісності з редіректами.
class UserSetupScreen extends StatelessWidget {
  const UserSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) context.go('/');
    });
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
