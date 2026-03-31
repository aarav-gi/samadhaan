import 'package:flutter/material.dart';

import 'package:flutter/services.dart';

import '../../services/auth_service.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with TickerProviderStateMixin {
  late final TabController _tabController;
  final _authService = AuthService();

  // Login form
  final _loginKey = GlobalKey<FormState>();
  final _loginEmailCtrl = TextEditingController();
  final _loginPasswordCtrl = TextEditingController();
  bool _hideLoginPw = true;

  // Signup form
  final _signupKey = GlobalKey<FormState>();
  final _signNameCtrl = TextEditingController();
  final _signEmailCtrl = TextEditingController();
  final _signPasswordCtrl = TextEditingController();
  final _signConfirmCtrl = TextEditingController();
  bool _hideSignupPw = true;
  bool _hideConfirmPw = true;

  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _loginEmailCtrl.dispose();
    _loginPasswordCtrl.dispose();
    _signNameCtrl.dispose();
    _signEmailCtrl.dispose();
    _signPasswordCtrl.dispose();
    _signConfirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_loginKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    try {
      await _authService.signIn(
        email: _loginEmailCtrl.text.trim(),
        password: _loginPasswordCtrl.text.trim(),
      );
      // FirebaseAuth stream handles navigation
    } catch (e) {
      if (!mounted) return;
      showAppSnack(context, e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _signup() async {
    if (!_signupKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    try {
      await _authService.signUp(
        email: _signEmailCtrl.text.trim(),
        password: _signPasswordCtrl.text.trim(),
        name: _signNameCtrl.text.trim(),
      );
      if (!mounted) return;
      showAppSnack(
        context,
        'Account created! Welcome to Samadhaan 🎉',
        isSuccess: true,
      );
    } catch (e) {
      if (!mounted) return;
      showAppSnack(context, e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _showForgotPassword() async {
    final emailCtrl = TextEditingController(text: _loginEmailCtrl.text);
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: _ForgotPasswordSheet(
          emailCtrl: emailCtrl,
          authService: _authService,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Stack(
          children: [
            // Background gradient
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF1A0A4A),
                    Color(0xFF0D0B1E),
                    Color(0xFF0D0B1E),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),

            // Decorative blobs
            Positioned(
              top: -60,
              right: -40,
              child: _GlowBlob(color: AppColors.primary, size: 200),
            ),
            Positioned(
              top: 100,
              left: -60,
              child: _GlowBlob(color: AppColors.secondary, size: 150),
            ),

            // Content
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(
                      children: [
                        // Logo
                        _buildLogo(context),
                        const SizedBox(height: 40),

                        // Card
                        _buildCard(context),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogo(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: AppColors.gradientPrimary,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            boxShadow: AppShadows.glow(AppColors.primary),
          ),
          child: const Icon(Icons.school_rounded, size: 42, color: Colors.white),
        ),
        const SizedBox(height: 16),
        const Text(
          'Samadhaan',
          style: TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.w800,
            letterSpacing: -1,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Your AI-powered study companion',
          style: TextStyle(
            color: Colors.white60,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF16133A),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(
          color: AppColors.primary.withSafeOpacity(0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withSafeOpacity(0.1),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Tab Bar
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF0D0B1E),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              padding: const EdgeInsets.all(4),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: AppColors.gradientPrimary,
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.sm + 4),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white38,
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
                tabs: const [
                  Tab(text: 'Sign In'),
                  Tab(text: 'Sign Up'),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Forms
            SizedBox(
              height: 380,
              child: TabBarView(
                controller: _tabController,
                children: [
                  _LoginForm(
                    formKey: _loginKey,
                    emailCtrl: _loginEmailCtrl,
                    passwordCtrl: _loginPasswordCtrl,
                    hidePassword: _hideLoginPw,
                    onTogglePassword: () =>
                        setState(() => _hideLoginPw = !_hideLoginPw),
                    onLogin: _loading ? null : _login,
                    onForgotPassword: _showForgotPassword,
                    isLoading: _loading,
                  ),
                  _SignupForm(
                    formKey: _signupKey,
                    nameCtrl: _signNameCtrl,
                    emailCtrl: _signEmailCtrl,
                    passwordCtrl: _signPasswordCtrl,
                    confirmCtrl: _signConfirmCtrl,
                    hidePassword: _hideSignupPw,
                    hideConfirm: _hideConfirmPw,
                    onTogglePassword: () =>
                        setState(() => _hideSignupPw = !_hideSignupPw),
                    onToggleConfirm: () =>
                        setState(() => _hideConfirmPw = !_hideConfirmPw),
                    onSignup: _loading ? null : _signup,
                    isLoading: _loading,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Login Form ───────────────────────────────────────────────────────────────
class _LoginForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController emailCtrl;
  final TextEditingController passwordCtrl;
  final bool hidePassword;
  final VoidCallback onTogglePassword;
  final VoidCallback? onLogin;
  final VoidCallback onForgotPassword;
  final bool isLoading;

  const _LoginForm({
    required this.formKey,
    required this.emailCtrl,
    required this.passwordCtrl,
    required this.hidePassword,
    required this.onTogglePassword,
    required this.onLogin,
    required this.onForgotPassword,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          _DarkTextField(
            controller: emailCtrl,
            label: 'Email Address',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: (v) =>
                (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
          ),
          const SizedBox(height: 14),
          _DarkTextField(
            controller: passwordCtrl,
            label: 'Password',
            icon: Icons.lock_outline,
            obscureText: hidePassword,
            suffixIcon: IconButton(
              onPressed: onTogglePassword,
              icon: Icon(
                hidePassword ? Icons.visibility_off : Icons.visibility,
                color: Colors.white38,
                size: 20,
              ),
            ),
            validator: (v) =>
                (v == null || v.length < 6) ? 'Minimum 6 characters' : null,
            onFieldSubmitted: (_) => onLogin?.call(),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: onForgotPassword,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'Forgot password?',
                style: TextStyle(
                  color: AppColors.primaryLight,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          GradientButton(
            label: 'Sign In',
            onPressed: onLogin,
            isLoading: isLoading,
            icon: Icons.login_rounded,
            colors: AppColors.gradientPrimary,
          ),
        ],
      ),
    );
  }
}

// ─── Signup Form ──────────────────────────────────────────────────────────────
class _SignupForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController nameCtrl;
  final TextEditingController emailCtrl;
  final TextEditingController passwordCtrl;
  final TextEditingController confirmCtrl;
  final bool hidePassword;
  final bool hideConfirm;
  final VoidCallback onTogglePassword;
  final VoidCallback onToggleConfirm;
  final VoidCallback? onSignup;
  final bool isLoading;

  const _SignupForm({
    required this.formKey,
    required this.nameCtrl,
    required this.emailCtrl,
    required this.passwordCtrl,
    required this.confirmCtrl,
    required this.hidePassword,
    required this.hideConfirm,
    required this.onTogglePassword,
    required this.onToggleConfirm,
    required this.onSignup,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          _DarkTextField(
            controller: nameCtrl,
            label: 'Full Name',
            icon: Icons.person_outline,
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Enter your name' : null,
          ),
          const SizedBox(height: 12),
          _DarkTextField(
            controller: emailCtrl,
            label: 'Email Address',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: (v) =>
                (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
          ),
          const SizedBox(height: 12),
          _DarkTextField(
            controller: passwordCtrl,
            label: 'Password',
            icon: Icons.lock_outline,
            obscureText: hidePassword,
            suffixIcon: IconButton(
              onPressed: onTogglePassword,
              icon: Icon(
                hidePassword ? Icons.visibility_off : Icons.visibility,
                color: Colors.white38,
                size: 20,
              ),
            ),
            validator: (v) =>
                (v == null || v.length < 8) ? 'Minimum 8 characters' : null,
          ),
          const SizedBox(height: 12),
          _DarkTextField(
            controller: confirmCtrl,
            label: 'Confirm Password',
            icon: Icons.lock_reset_outlined,
            obscureText: hideConfirm,
            suffixIcon: IconButton(
              onPressed: onToggleConfirm,
              icon: Icon(
                hideConfirm ? Icons.visibility_off : Icons.visibility,
                color: Colors.white38,
                size: 20,
              ),
            ),
            validator: (v) =>
                v != passwordCtrl.text ? 'Passwords do not match' : null,
            onFieldSubmitted: (_) => onSignup?.call(),
          ),
          const SizedBox(height: 20),
          GradientButton(
            label: 'Create Account',
            onPressed: onSignup,
            isLoading: isLoading,
            icon: Icons.person_add_rounded,
            colors: AppColors.gradientSecondary,
          ),
        ],
      ),
    );
  }
}

// ─── Dark Text Field ──────────────────────────────────────────────────────────
class _DarkTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscureText;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final void Function(String)? onFieldSubmitted;

  const _DarkTextField({
    required this.controller,
    required this.label,
    required this.icon,
    this.obscureText = false,
    this.suffixIcon,
    this.keyboardType,
    this.validator,
    this.onFieldSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      onFieldSubmitted: onFieldSubmitted,
      style: const TextStyle(color: Colors.white, fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white38, fontSize: 14),
        prefixIcon: Icon(icon, color: Colors.white38, size: 20),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: const Color(0xFF0D0B1E),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(
            color: AppColors.primary.withSafeOpacity(0.2),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        errorStyle: const TextStyle(color: AppColors.error, fontSize: 12),
      ),
    );
  }
}

// ─── Forgot Password Sheet ────────────────────────────────────────────────────
class _ForgotPasswordSheet extends StatefulWidget {
  final TextEditingController emailCtrl;
  final AuthService authService;

  const _ForgotPasswordSheet({
    required this.emailCtrl,
    required this.authService,
  });

  @override
  State<_ForgotPasswordSheet> createState() => _ForgotPasswordSheetState();
}

class _ForgotPasswordSheetState extends State<_ForgotPasswordSheet> {
  bool _loading = false;
  bool _sent = false;

  Future<void> _send() async {
    if (widget.emailCtrl.text.trim().isEmpty) {
      showAppSnack(context, 'Please enter your email address.', isError: true);
      return;
    }
    setState(() => _loading = true);
    try {
      await widget.authService.sendPasswordReset(widget.emailCtrl.text.trim());
      setState(() => _sent = true);
    } catch (e) {
      if (!mounted) return;
      showAppSnack(context, e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Reset Password',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const Spacer(),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_sent)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.success.withSafeOpacity(0.1),
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: AppColors.success.withSafeOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_outline, color: AppColors.success),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Password reset email sent! Check your inbox.',
                      style: TextStyle(
                        color: AppColors.success,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else ...[
            Text(
              'Enter your email and we\'ll send you a reset link.',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.textMuted),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: widget.emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email Address',
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 20),
            GradientButton(
              label: 'Send Reset Link',
              onPressed: _send,
              isLoading: _loading,
            ),
          ],
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

// ─── Glow Blob ────────────────────────────────────────────────────────────────
class _GlowBlob extends StatelessWidget {
  final Color color;
  final double size;
  const _GlowBlob({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withSafeOpacity(0.3),
            color.withSafeOpacity(0.0),
          ],
        ),
      ),
    );
  }
}