import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../constants/app_colors.dart';
import '../constants/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/app_text_field.dart';
import '../widgets/primary_button.dart';

/// Password reset screen for requesting a Firebase reset email.
class ForgotPasswordScreen extends StatefulWidget {
  final AuthService? authService;
  final String? initialEmail;

  const ForgotPasswordScreen({
    super.key,
    this.authService,
    this.initialEmail,
  });

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  late final AuthService _authService =
      widget.authService ?? AuthService.instance;
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailCtrl;

  bool _loading = false;
  String? _errorMessage;
  String? _sentEmail;

  @override
  void initState() {
    super.initState();
    _emailCtrl = TextEditingController(text: widget.initialEmail ?? '');
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _onSendReset() async {
    if (_loading) return;
    setState(() => _errorMessage = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final email = _emailCtrl.text.trim();
    setState(() => _loading = true);
    try {
      await _authService.sendPasswordResetEmail(email);
      if (!mounted) return;
      setState(() => _sentEmail = email);
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = AuthService.message(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _backToLogin() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context, _sentEmail);
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 448),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _topBar(),
                  _brandAndHeading(),
                  if (_sentEmail != null) _confirmationCard() else _form(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: AppColors.surfaceMuted,
              shape: BoxShape.circle,
              boxShadow: AppShadows.soft,
            ),
            child: IconButton(
              icon: const Icon(
                Icons.arrow_back,
                size: 20,
                color: AppColors.textDark,
              ),
              onPressed: _backToLogin,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.pill,
              borderRadius: BorderRadius.circular(9999),
              boxShadow: AppShadows.soft,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.accent,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  'ALPINE GRID • ACTIVE',
                  style: AppText.style(
                    size: 11,
                    weight: FontWeight.w600,
                    color: AppColors.textBody,
                    letterSpacing: 0.275,
                    lineHeightPx: 16,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _brandAndHeading() {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: AppShadows.soft,
                ),
                child: const Icon(Icons.terrain, size: 20, color: AppColors.white),
              ),
              const SizedBox(width: 8),
              Text(
                'Yak & Trail',
                style: AppText.style(
                  size: 18,
                  weight: FontWeight.w700,
                  color: AppColors.brandText,
                  letterSpacing: -0.45,
                  lineHeightPx: 24,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Forgot Password',
            style: AppText.style(
              size: 26,
              weight: FontWeight.w700,
              color: AppColors.textDark,
              letterSpacing: -0.65,
              lineHeightPx: 34,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Enter the email linked to your Trail Pass and we will send you a password reset link.',
            style: AppText.style(
              size: 14,
              weight: FontWeight.w400,
              color: AppColors.textBody,
              letterSpacing: 0.25,
              lineHeightPx: 22,
            ),
          ),
        ],
      ),
    );
  }

  Widget _form() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppTextField(
            label: 'Email Address',
            controller: _emailCtrl,
            prefixIcon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
            validator: validateEmailAddress,
            hint: 'name@example.com',
          ),
          if (_errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(top: 10, left: 4),
              child: Text(
                _errorMessage!,
                style: AppText.style(
                  size: 12,
                  weight: FontWeight.w500,
                  color: Colors.redAccent,
                ),
              ),
            ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: _loading ? 'Sending...' : 'Send Reset Link',
            trailingIcon: Icons.arrow_forward,
            onPressed: _loading ? null : _onSendReset,
          ),
        ],
      ),
    );
  }

  Widget _confirmationCard() {
    final sentEmail = _sentEmail!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: AppShadows.soft,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.passkeyBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.mark_email_read_outlined,
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Check your email',
                style: AppText.style(
                  size: 20,
                  weight: FontWeight.w700,
                  color: AppColors.textDark,
                  lineHeightPx: 26,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'We sent a password reset link to $sentEmail. '
                    'Open the link in your email to set a new password, then come back to log in.',
                style: AppText.style(
                  size: 14,
                  weight: FontWeight.w400,
                  color: AppColors.textBody,
                  lineHeightPx: 21,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        PrimaryButton(
          label: 'Back to Log In',
          trailingIcon: Icons.arrow_forward,
          onPressed: _backToLogin,
        ),
        const SizedBox(height: 12),
        Center(
          child: TextButton(
            onPressed: () => setState(() {
              _sentEmail = null;
              _errorMessage = null;
            }),
            child: Text(
              'Use a different email',
              style: AppText.style(
                size: 13,
                weight: FontWeight.w600,
                color: AppColors.accent,
              ),
            ),
          ),
        ),
      ],
    );
  }
}