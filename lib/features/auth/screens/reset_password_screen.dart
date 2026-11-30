import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive_layout.dart';
import '../../../core/theme.dart';
import '../../../l10n/l10n_ext.dart';
import '../auth_error_l10n.dart';

/// Скидання пароля за посиланням з листа (oobCode з deep link).
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key, required this.oobCode});

  final String oobCode;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _saving = false;
  String? _submitError;

  static final _errorBorderSide = BorderSide(
    color: Colors.red.withValues(alpha: 0.5),
    width: 1.5,
  );

  static final _focusedErrorBorderSide = BorderSide(
    color: Colors.red.withValues(alpha: 0.75),
    width: 1.5,
  );

  static const _fieldTextStyle = TextStyle(
    fontSize: 16,
    height: 1.25,
    color: ApriGoalColors.textPrimary,
    fontWeight: FontWeight.w500,
  );

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  String? _validatePassword(String? value) {
    if (value == null || value.length < 6) {
      return context.l10n.passwordMinLength;
    }
    return null;
  }

  String? _validateConfirm(String? value) {
    if (value != _passwordController.text) {
      return context.l10n.passwordsDoNotMatch;
    }
    return null;
  }

  InputDecoration _fieldDecoration({
    required bool obscure,
    required VoidCallback onToggleObscure,
  }) {
    return InputDecoration(
      filled: true,
      fillColor: ApriGoalColors.surface,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: ApriGoalColors.divider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: ApriGoalColors.divider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: ApriGoalColors.primary,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: _errorBorderSide,
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: _focusedErrorBorderSide,
      ),
      errorStyle: TextStyle(
        fontSize: 12,
        height: 1.2,
        color: Colors.red.withValues(alpha: 0.85),
      ),
      suffixIcon: IconButton(
        onPressed: onToggleObscure,
        splashRadius: 22,
        icon: Icon(
          obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          color: ApriGoalColors.textHint,
          size: 20,
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final l = context.l10n;
    if (widget.oobCode.isEmpty) {
      setState(() => _submitError = l.invalidResetLink);
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _saving = true;
      _submitError = null;
    });

    try {
      await FirebaseAuth.instance.confirmPasswordReset(
        code: widget.oobCode,
        newPassword: _passwordController.text,
      );
      if (!mounted) return;
      context.go('/auth?tab=login&passwordReset=1');
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _submitError = localizeChangePasswordError(l, e.code);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _submitError = l.changePasswordFailedRetry;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: ApriGoalColors.onboardingGradient,
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: _saving ? null : () => context.pop(),
                  icon: const Icon(Icons.arrow_back_ios_new_rounded),
                  color: ApriGoalColors.textPrimary,
                  splashRadius: 22,
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.symmetric(
                        horizontal: AdaptiveLayout.gap(context, 24),
                      ),
                      child: AdaptiveContent(
                        padding: EdgeInsets.zero,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                              Center(
                                child: Container(
                                  width: 72,
                                  height: 72,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: ApriGoalColors.primary
                                        .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: const Icon(
                                    Icons.lock_outline_rounded,
                                    size: 36,
                                    color: ApriGoalColors.primary,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 28),
                              Text(
                                l.newPasswordTitle,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: ApriGoalColors.textPrimary,
                                  height: 1.15,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                l.newPasswordSubtitle,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 15,
                                  height: 1.4,
                                  color: ApriGoalColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 28),
                              Text(
                                l.labelNewPassword,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.6,
                                  color: ApriGoalColors.textHint,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _passwordController,
                                enabled: !_saving,
                                style: _fieldTextStyle,
                                obscureText: _obscurePassword,
                                validator: _validatePassword,
                                decoration: _fieldDecoration(
                                  obscure: _obscurePassword,
                                  onToggleObscure: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                l.labelConfirmPassword,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.6,
                                  color: ApriGoalColors.textHint,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _confirmController,
                                enabled: !_saving,
                                style: _fieldTextStyle,
                                obscureText: _obscureConfirm,
                                validator: _validateConfirm,
                                decoration: _fieldDecoration(
                                  obscure: _obscureConfirm,
                                  onToggleObscure: () => setState(
                                    () => _obscureConfirm = !_obscureConfirm,
                                  ),
                                ),
                              ),
                              if (_submitError != null) ...[
                                const SizedBox(height: 10),
                                Text(
                                  _submitError!,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.red.withValues(alpha: 0.9),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 28),
                              SizedBox(
                                width: double.infinity,
                                height: 52,
                                child: FilledButton(
                                  onPressed: _saving ? null : _submit,
                                  style: FilledButton.styleFrom(
                                    backgroundColor: ApriGoalColors.accent,
                                    foregroundColor: Colors.white,
                                    disabledBackgroundColor: ApriGoalColors
                                        .accent
                                        .withValues(alpha: 0.65),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    elevation: 0,
                                  ),
                                  child: _saving
                                      ? const SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.5,
                                            color: Colors.white,
                                          ),
                                        )
                                      : Text(
                                          l.save,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
