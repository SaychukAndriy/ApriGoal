import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/adaptive_layout.dart';
import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n_ext.dart';
import '../auth_error_l10n.dart';
import '../bloc/auth_bloc.dart';

/// Екран входу / реєстрації у стилі Calorize (градієнт, білі поля, чорна CTA).
class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    this.showPasswordResetSuccess = false,
    this.initialLoginTab = false,
  });

  final bool showPasswordResetSuccess;
  final bool initialLoginTab;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _registerFormKey = GlobalKey<FormState>();
  final _loginFormKey = GlobalKey<FormState>();

  final _registerName = TextEditingController();
  final _registerEmail = TextEditingController();
  final _registerPassword = TextEditingController();
  final _registerConfirm = TextEditingController();

  final _loginEmail = TextEditingController();
  final _loginPassword = TextEditingController();

  bool _obscureRegisterPassword = true;
  bool _obscureRegisterConfirm = true;
  bool _obscureLoginPassword = true;
  bool _rememberMe = false;
  bool _passwordResetBannerVisible = false;

  static const _cTitle = Color(0xFF1C1C1E);
  static const _cSubtitle = Color(0xFF6B6B6B);
  static const _cLabel = Color(0xFF9B9B9B);
  static const _cBorder = Color(0xFFE5E5E5);
  static const _cOrLine = Color(0xFF9B9B9B);

  /// Явний стиль тексту полів — без нього при подвійному inset / темі іноді колір збігається з фоном.
  static const TextStyle _fieldTextStyle = TextStyle(
    fontSize: 16,
    height: 1.25,
    color: _cTitle,
    fontWeight: FontWeight.w500,
  );

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialLoginTab ? 1 : 0,
    );
    if (widget.showPasswordResetSuccess) {
      _passwordResetBannerVisible = true;
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) setState(() => _passwordResetBannerVisible = false);
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _registerName.dispose();
    _registerEmail.dispose();
    _registerPassword.dispose();
    _registerConfirm.dispose();
    _loginEmail.dispose();
    _loginPassword.dispose();
    super.dispose();
  }

  void _submitRegister(BuildContext context) {
    if (!(_registerFormKey.currentState?.validate() ?? false)) return;
    final email = _registerEmail.text.trim();
    final password = _registerPassword.text;
    context.read<AuthBloc>().add(
          AuthSignUpRequested(email: email, password: password),
        );
  }

  void _submitLogin(BuildContext context) {
    if (!(_loginFormKey.currentState?.validate() ?? false)) return;
    final email = _loginEmail.text.trim();
    final password = _loginPassword.text;
    context.read<AuthBloc>().add(
          AuthSignInRequested(email: email, password: password),
        );
  }

  static final _errorBorderSide = BorderSide(
    color: Colors.red.withValues(alpha: 0.5),
    width: 1.5,
  );

  static final _focusedErrorBorderSide = BorderSide(
    color: Colors.red.withValues(alpha: 0.75),
    width: 1.5,
  );

  static final _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  String? _validateName(String? value, AppLocalizations l) {
    if (value == null || value.trim().isEmpty) {
      return l.enterName;
    }
    final trimmed = value.trim();
    if (trimmed.length < 2) {
      return l.nameMinLength;
    }
    if (trimmed.length > 50) {
      return l.nameTooLong;
    }
    return null;
  }

  String? _validateEmail(String? value, AppLocalizations l) {
    if (value == null || value.trim().isEmpty) {
      return l.enterEmail;
    }
    if (!_emailRegex.hasMatch(value.trim())) {
      return l.enterValidEmail;
    }
    return null;
  }

  String? _validatePassword(String? value, AppLocalizations l) {
    if (value == null || value.length < 6) {
      return l.passwordMinLength;
    }
    return null;
  }

  String? _validateConfirmPassword(String? value, AppLocalizations l) {
    if (value != _registerPassword.text) {
      return l.passwordsDoNotMatch;
    }
    return null;
  }

  String? _validateLoginPassword(String? value, AppLocalizations l) {
    if (value == null || value.length < 6) {
      return l.passwordMinLength;
    }
    return null;
  }

  InputDecoration _fieldDecoration({
    required bool obscure,
    VoidCallback? onToggleObscure,
    bool interactive = true,
  }) {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _cBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _cBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: ApriGoalColors.primary,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: _errorBorderSide,
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: _focusedErrorBorderSide,
      ),
      errorStyle: TextStyle(
        fontSize: 12,
        height: 1.2,
        color: Colors.red.withValues(alpha: 0.85),
      ),
      suffixIcon: onToggleObscure == null
          ? null
          : IconButton(
              onPressed: interactive ? onToggleObscure : null,
              splashRadius: 22,
              icon: Icon(
                obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                color: _cLabel.withValues(alpha: interactive ? 1 : 0.38),
                size: 20,
              ),
            ),
    );
  }

  Widget _authInput({
    required TextEditingController controller,
    required String? Function(String?) validator,
    required InputDecoration decoration,
    required bool enabled,
    TextInputType? keyboardType,
    TextCapitalization textCapitalization = TextCapitalization.none,
    bool obscureText = false,
  }) {
    return FormField<String>(
      validator: validator,
      autovalidateMode: AutovalidateMode.disabled,
      builder: (field) {
        final hasError = field.hasError;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: hasError
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.red.withValues(alpha: 0.2),
                      blurRadius: 12,
                      spreadRadius: 0.5,
                      offset: const Offset(0, 2),
                    ),
                  ],
                )
              : null,
          child: TextField(
            controller: controller,
            enabled: enabled,
            style: _fieldTextStyle,
            cursorColor: ApriGoalColors.primary,
            keyboardType: keyboardType,
            textCapitalization: textCapitalization,
            autocorrect: false,
            obscureText: obscureText,
            onChanged: field.didChange,
            decoration: decoration.copyWith(errorText: field.errorText),
          ),
        );
      },
    );
  }

  Widget _label(String text) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
        color: _cLabel,
      ),
    );
  }

  Widget _googleButton(
    BuildContext context, {
    required bool enabled,
    required AppLocalizations l,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: enabled
            ? () => context.read<AuthBloc>().add(GoogleSignInRequested())
            : null,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: _cTitle,
          side: const BorderSide(color: _cBorder),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 22,
              height: 22,
              child: Image.network(
                'https://www.gstatic.com/images/branding/googleg/1x/googleg_standard_color_128dp.png',
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Icon(
                  Icons.g_mobiledata_rounded,
                  size: 26,
                  color: _cTitle.withValues(alpha: 0.85),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              l.signInWithGoogle,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: _cTitle,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dividerOr(AppLocalizations l) {
    return Row(
      children: [
        const Expanded(child: Divider(color: _cBorder, thickness: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            l.orDivider,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.5,
              color: _cOrLine.withValues(alpha: 0.9),
            ),
          ),
        ),
        const Expanded(child: Divider(color: _cBorder, thickness: 1)),
      ],
    );
  }

  Widget _primaryCta({
    required String label,
    required VoidCallback? onPressed,
    bool loading = false,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: loading ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: _cTitle,
          foregroundColor: Colors.white,
          disabledBackgroundColor: _cTitle.withValues(alpha: 0.92),
          disabledForegroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }

  Widget _authTabShell({
    required BuildContext context,
    required GlobalKey<FormState> formKey,
    required String title,
    required String subtitle,
    required List<Widget> formBody,
  }) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final hPad = AdaptiveLayout.gap(context, 24);

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            hPad,
            AdaptiveLayout.gap(context, 8),
            hPad,
            32 + bottomInset,
          ),
          child: AdaptiveContent(
            padding: EdgeInsets.zero,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: AdaptiveLayout.sp(context, 32),
                            fontWeight: FontWeight.bold,
                            color: _cTitle,
                            height: 1.15,
                          ),
                        ),
                        SizedBox(height: AdaptiveLayout.gap(context, 8)),
                        Text(
                          subtitle,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: AdaptiveLayout.sp(context, 15),
                            height: 1.35,
                            color: _cSubtitle,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: formBody,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _registerTab(BuildContext context, bool busy) {
    final l = context.l10n;
    return _authTabShell(
      context: context,
      formKey: _registerFormKey,
      title: l.registerTitle,
      subtitle: l.registerSubtitle,
      formBody: [
        _googleButton(context, enabled: !busy, l: l),
        SizedBox(height: AdaptiveLayout.gap(context, 22)),
        _dividerOr(l),
        SizedBox(height: AdaptiveLayout.gap(context, 22)),
            _label(l.labelName),
            const SizedBox(height: 8),
            _authInput(
              controller: _registerName,
              enabled: !busy,
              validator: (v) => _validateName(v, l),
              textCapitalization: TextCapitalization.words,
              decoration: _fieldDecoration(obscure: false, interactive: !busy),
            ),
            const SizedBox(height: 16),
            _label(l.labelEmail),
            const SizedBox(height: 8),
            _authInput(
              controller: _registerEmail,
              enabled: !busy,
              validator: (v) => _validateEmail(v, l),
              keyboardType: TextInputType.emailAddress,
              decoration: _fieldDecoration(obscure: false, interactive: !busy),
            ),
            const SizedBox(height: 16),
            _label(l.labelPassword),
            const SizedBox(height: 8),
            _authInput(
              controller: _registerPassword,
              enabled: !busy,
              validator: (v) => _validatePassword(v, l),
              obscureText: _obscureRegisterPassword,
              decoration: _fieldDecoration(
                obscure: _obscureRegisterPassword,
                interactive: !busy,
                onToggleObscure: () => setState(
                  () =>
                      _obscureRegisterPassword = !_obscureRegisterPassword,
                ),
              ),
            ),
            const SizedBox(height: 16),
            _label(l.labelConfirmPassword),
            const SizedBox(height: 8),
            _authInput(
              controller: _registerConfirm,
              enabled: !busy,
              validator: (v) => _validateConfirmPassword(v, l),
              obscureText: _obscureRegisterConfirm,
              decoration: _fieldDecoration(
                obscure: _obscureRegisterConfirm,
                interactive: !busy,
                onToggleObscure: () => setState(
                  () => _obscureRegisterConfirm =
                      !_obscureRegisterConfirm,
                ),
              ),
            ),
            const SizedBox(height: 28),
            _primaryCta(
              label: l.signUp,
              loading: busy,
              onPressed: () => _submitRegister(context),
            ),
            const SizedBox(height: 20),
            _footerSwitch(
              leading: l.alreadyRegistered,
              action: l.signIn,
              onTap: busy ? null : () => _tabController.animateTo(1),
            ),
          ],
    );
  }

  Widget _loginTab(BuildContext context, bool busy) {
    final l = context.l10n;
    return _authTabShell(
      context: context,
      formKey: _loginFormKey,
      title: l.loginTitle,
      subtitle: l.loginSubtitle,
      formBody: [
        _googleButton(context, enabled: !busy, l: l),
        SizedBox(height: AdaptiveLayout.gap(context, 22)),
        _dividerOr(l),
        SizedBox(height: AdaptiveLayout.gap(context, 22)),
            _label(l.labelEmail),
            const SizedBox(height: 8),
            _authInput(
              controller: _loginEmail,
              enabled: !busy,
              validator: (v) => _validateEmail(v, l),
              keyboardType: TextInputType.emailAddress,
              decoration: _fieldDecoration(obscure: false, interactive: !busy),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _label(l.labelPassword),
                const Spacer(),
                GestureDetector(
                  onTap: busy ? null : () => context.push('/forgot-password'),
                  child: Text(
                    l.forgotPasswordLink,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: ApriGoalColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _authInput(
              controller: _loginPassword,
              enabled: !busy,
              validator: (v) => _validateLoginPassword(v, l),
              obscureText: _obscureLoginPassword,
              decoration: _fieldDecoration(
                obscure: _obscureLoginPassword,
                interactive: !busy,
                onToggleObscure: () =>
                    setState(() => _obscureLoginPassword =
                        !_obscureLoginPassword),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Theme(
                  data: Theme.of(context).copyWith(
                    checkboxTheme: CheckboxThemeData(
                      fillColor: WidgetStateProperty.resolveWith((states) {
                        if (states.contains(WidgetState.selected)) {
                          return ApriGoalColors.primary;
                        }
                        return Colors.white;
                      }),
                    ),
                  ),
                  child: Transform.scale(
                    scale: 0.9,
                    child: Checkbox(
                      value: _rememberMe,
                      onChanged: busy
                          ? null
                          : (v) => setState(() => _rememberMe = v ?? false),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                      checkColor: Colors.white,
                      side: const BorderSide(color: _cBorder, width: 1.25),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: GestureDetector(
                    onTap: busy
                        ? null
                        : () => setState(() => _rememberMe = !_rememberMe),
                    behavior: HitTestBehavior.opaque,
                    child: Text(
                      l.rememberMe,
                      style: TextStyle(
                        fontSize: 14,
                        color: _cSubtitle,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            _primaryCta(
              label: l.signIn,
              loading: busy,
              onPressed: () => _submitLogin(context),
            ),
            const SizedBox(height: 20),
            _footerSwitch(
              leading: l.noAccount,
              action: l.signUp,
              onTap: busy ? null : () => _tabController.animateTo(0),
            ),
          ],
    );
  }

  Widget _footerSwitch({
    required String leading,
    required String action,
    VoidCallback? onTap,
  }) {
    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            leading,
            style: const TextStyle(
              fontSize: 15,
              height: 1.35,
              color: _cSubtitle,
            ),
          ),
          GestureDetector(
            onTap: onTap,
            child: Text(
              action,
              style: TextStyle(
                fontSize: 15,
                height: 1.35,
                fontWeight: FontWeight.bold,
                color: _cTitle,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _passwordResetBanner(AppLocalizations l) {
    return IgnorePointer(
      ignoring: !_passwordResetBannerVisible,
      child: AnimatedSlide(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeInOut,
        offset: _passwordResetBannerVisible
            ? Offset.zero
            : const Offset(0, -1),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 320),
          opacity: _passwordResetBannerVisible ? 1 : 0,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: ApriGoalColors.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l.passwordResetSuccess,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (previous, current) => current is AuthError,
      listener: (context, state) {
        if (state is AuthError) {
          final l = context.l10n;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                resolveAuthError(
                  l,
                  errorCode: state.errorCode,
                  fallback: state.fallback,
                ),
              ),
            ),
          );
        }
      },
      builder: (context, state) {
        final busy = state is AuthLoading;
        final l = context.l10n;

        return Scaffold(
          resizeToAvoidBottomInset: true,
          body: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: ApriGoalColors.onboardingGradient,
            ),
            child: SafeArea(
              child: Column(
                children: [
                  _passwordResetBanner(l),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _registerTab(context, busy),
                        _loginTab(context, busy),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
