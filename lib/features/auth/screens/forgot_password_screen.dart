import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive_layout.dart';
import '../../../core/theme.dart';
import '../../../l10n/l10n_ext.dart';
import '../auth_error_l10n.dart';

/// Відновлення пароля — окремий екран замість діалогу.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, this.initialEmail});

  final String? initialEmail;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  static const _resendCooldownSeconds = 60;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;

  bool _sending = false;
  bool _resending = false;
  String? _submitError;
  String? _resendError;
  String? _sentToEmail;
  int _resendSecondsLeft = 0;
  Timer? _resendTimer;

  static final _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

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

  bool get _success => _sentToEmail != null;
  bool get _resendLocked => _resendSecondsLeft > 0;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail ?? '');
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _emailController.dispose();
    super.dispose();
  }

  void _startResendCooldown() {
    _resendTimer?.cancel();
    setState(() => _resendSecondsLeft = _resendCooldownSeconds);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendSecondsLeft <= 1) {
        timer.cancel();
        setState(() => _resendSecondsLeft = 0);
      } else {
        setState(() => _resendSecondsLeft -= 1);
      }
    });
  }

  String? _validateEmail(String? value) {
    final l = context.l10n;
    if (value == null || value.trim().isEmpty) {
      return l.enterEmail;
    }
    if (!_emailRegex.hasMatch(value.trim())) {
      return l.enterValidEmail;
    }
    return null;
  }

  InputDecoration _fieldDecoration() {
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
    );
  }

  Future<void> _sendResetEmail(String email, {required bool isResend}) async {
    if (isResend) {
      setState(() {
        _resending = true;
        _resendError = null;
      });
    } else {
      setState(() {
        _sending = true;
        _submitError = null;
      });
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (!mounted) return;
      setState(() {
        _sending = false;
        _resending = false;
        _sentToEmail = email;
      });
      _startResendCooldown();
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      final message = localizeSendEmailError(context.l10n, e.code);
      setState(() {
        _sending = false;
        _resending = false;
        if (isResend) {
          _resendError = message;
        } else {
          _submitError = message;
        }
      });
    } catch (_) {
      if (!mounted) return;
      final message = context.l10n.sendEmailFailedRetry;
      setState(() {
        _sending = false;
        _resending = false;
        if (isResend) {
          _resendError = message;
        } else {
          _submitError = message;
        }
      });
    }
  }

  Future<void> _submit() async {
    if (_success) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await _sendResetEmail(_emailController.text.trim(), isResend: false);
  }

  Future<void> _resend() async {
    final email = _sentToEmail;
    if (email == null || _resendLocked || _resending) return;
    await _sendResetEmail(email, isResend: true);
  }

  Widget _mailIcon({required double size, required double iconSize}) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: ApriGoalColors.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(size * 0.22),
      ),
      child: Icon(
        Icons.mail_outline_rounded,
        size: iconSize,
        color: ApriGoalColors.primary,
      ),
    );
  }

  Widget _formContent() {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: _mailIcon(size: 72, iconSize: 36)),
        const SizedBox(height: 28),
        Text(
          l.forgotPasswordTitle,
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
          l.forgotPasswordSubtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 15,
            height: 1.4,
            color: ApriGoalColors.textSecondary,
          ),
        ),
        const SizedBox(height: 28),
        Text(
          l.labelEmail,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.6,
            color: ApriGoalColors.textHint,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _emailController,
          enabled: !_sending,
          style: _fieldTextStyle,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          validator: _validateEmail,
          decoration: _fieldDecoration(),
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
            onPressed: _sending ? null : _submit,
            style: FilledButton.styleFrom(
              backgroundColor: ApriGoalColors.accent,
              foregroundColor: Colors.white,
              disabledBackgroundColor:
                  ApriGoalColors.accent.withValues(alpha: 0.65),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: _sending
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    l.send,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: _sending ? null : () => context.pop(),
          child: Text(
            l.backToSignIn,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: ApriGoalColors.primary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _successContent() {
    final l = context.l10n;
    final email = _sentToEmail!;
    final resendLabel = _resendLocked
        ? l.resendWithCooldown('$_resendSecondsLeft')
        : l.resend;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: _mailIcon(size: 96, iconSize: 48)),
        const SizedBox(height: 32),
        Text(
          l.emailSentTitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: ApriGoalColors.textPrimary,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          l.emailSentBody(email),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 15,
            height: 1.45,
            color: ApriGoalColors.textSecondary,
          ),
        ),
        if (_resendError != null) ...[
          const SizedBox(height: 16),
          Text(
            _resendError!,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: Colors.red.withValues(alpha: 0.9),
            ),
          ),
        ],
        const SizedBox(height: 36),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: OutlinedButton(
            onPressed: (_resendLocked || _resending) ? null : _resend,
            style: OutlinedButton.styleFrom(
              foregroundColor: ApriGoalColors.primary,
              disabledForegroundColor:
                  ApriGoalColors.primary.withValues(alpha: 0.45),
              side: BorderSide(
                color: (_resendLocked || _resending)
                    ? ApriGoalColors.primary.withValues(alpha: 0.35)
                    : ApriGoalColors.primary,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _resending
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: ApriGoalColors.primary,
                    ),
                  )
                : Text(
                    resendLabel,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton(
            onPressed: _resending ? null : () => context.pop(),
            style: FilledButton.styleFrom(
              backgroundColor: ApriGoalColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: Text(
              l.backToSignIn,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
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
                  onPressed: () => context.pop(),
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
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 280),
                                  switchInCurve: Curves.easeOutCubic,
                                  switchOutCurve: Curves.easeInCubic,
                                  child: _success
                                      ? KeyedSubtree(
                                          key: const ValueKey('success'),
                                          child: _successContent(),
                                        )
                                      : KeyedSubtree(
                                          key: const ValueKey('form'),
                                          child: _formContent(),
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
