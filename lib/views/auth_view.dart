import 'package:flutter/material.dart';

import '../config/app_strings.dart';
import '../services/app_state_service.dart';
import '../theme/app_theme_tokens.dart';
import '../utils/snackbar_helper.dart';
import '../widgets/app_logo.dart';
import '../widgets/premium_card.dart';

class AuthView extends StatefulWidget {
  const AuthView({super.key, required this.appState});

  final AppStateService appState;

  @override
  State<AuthView> createState() => _AuthViewState();
}

class _AuthViewState extends State<AuthView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _signInFormKey = GlobalKey<FormState>();
  final _signUpFormKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _registerEmailController = TextEditingController();
  final _registerPasswordController = TextEditingController();
  final _registerPasswordRepeatController = TextEditingController();

  bool _signInObscure = true;
  bool _signUpObscure = true;
  bool _signUpRepeatObscure = true;
  bool _isLoading = false;
  String? _loadingLabel;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _registerEmailController.dispose();
    _registerPasswordController.dispose();
    _registerPasswordRepeatController.dispose();
    super.dispose();
  }

  String? _emailValidator(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty || !email.contains('@') || !email.contains('.')) {
      return AuthStrings.invalidEmail;
    }
    return null;
  }

  String? _passwordValidator(String? value) {
    final password = value ?? '';
    if (password.length < 6) {
      return AuthStrings.invalidPassword;
    }
    return null;
  }

  Future<void> _runAction(
    Future<bool> Function() action, {
    required String loadingLabel,
  }) async {
    if (_isLoading) {
      return;
    }

    setState(() {
      _isLoading = true;
      _loadingLabel = loadingLabel;
    });

    final success = await action();
    if (!mounted) {
      return;
    }

    setState(() {
      _isLoading = false;
      _loadingLabel = null;
    });

    if (!success) {
      showAppSnackBar(
        context,
        widget.appState.errorMessage ?? 'İşlem tamamlanamadı.',
      );
      return;
    }

    showAppSnackBar(context, AuthStrings.success);
    Navigator.of(context).pop();
  }

  Future<void> _signInWithEmail() async {
    final valid = _signInFormKey.currentState?.validate() ?? false;
    if (!valid) {
      return;
    }

    await _runAction(
      () => widget.appState.signInWithEmailPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      ),
      loadingLabel: AuthStrings.loadingSignIn,
    );
  }

  Future<void> _signUpWithEmail() async {
    final valid = _signUpFormKey.currentState?.validate() ?? false;
    if (!valid) {
      return;
    }

    final password = _registerPasswordController.text;
    final repeat = _registerPasswordRepeatController.text;
    if (password != repeat) {
      showAppSnackBar(context, AuthStrings.passwordMismatch);
      return;
    }

    await _runAction(
      () => widget.appState.signUpWithEmailPassword(
        email: _registerEmailController.text.trim(),
        password: password,
      ),
      loadingLabel: AuthStrings.loadingSignUp,
    );
  }

  Future<void> _signInWithGoogle() async {
    await _runAction(
      widget.appState.signInWithGoogle,
      loadingLabel: AuthStrings.loadingGoogle,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.appTokens;
    final textTheme = Theme.of(context).textTheme;
    final mediaQuery = MediaQuery.of(context);
    final textScale = mediaQuery.textScaler.scale(1).clamp(1.0, 1.35);
    final tabViewHeight = (mediaQuery.size.height * 0.40 * textScale).clamp(
      300.0,
      460.0,
    );

    return Scaffold(
      appBar: AppBar(title: const Text(AuthStrings.pageTitle)),
      body: Container(
        decoration: BoxDecoration(gradient: tokens.pageBackground),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
            children: [
              const Center(child: AppLogo(size: 58, padding: 9)),
              const SizedBox(height: 12),
              Text(AuthStrings.pageSubtitle, style: textTheme.bodyLarge),
              const SizedBox(height: 16),
              PremiumCard(
                style: PremiumCardStyle.elevated,
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                child: Column(
                  children: [
                    TabBar(
                      controller: _tabController,
                      tabs: const [
                        Tab(text: AuthStrings.signInTab),
                        Tab(text: AuthStrings.signUpTab),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: tabViewHeight.toDouble(),
                      child: TabBarView(
                        controller: _tabController,
                        children: [_buildSignInForm(), _buildSignUpForm()],
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _isLoading ? null : _signInWithGoogle,
                        icon: const Icon(Icons.account_circle_outlined),
                        label: const Text(AuthStrings.googleButton),
                      ),
                    ),
                    if (_isLoading && _loadingLabel != null) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: Text(_loadingLabel!)),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSignInForm() {
    return Form(
      key: _signInFormKey,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    children: [
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        validator: _emailValidator,
                        decoration: const InputDecoration(
                          labelText: AuthStrings.emailLabel,
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _signInObscure,
                        validator: _passwordValidator,
                        decoration: InputDecoration(
                          labelText: AuthStrings.passwordLabel,
                          prefixIcon: const Icon(Icons.lock_outline_rounded),
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                              () => _signInObscure = !_signInObscure,
                            ),
                            icon: Icon(
                              _signInObscure
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(AuthStrings.forgotHint),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _isLoading ? null : _signInWithEmail,
                      child: const Text(AuthStrings.signInButton),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSignUpForm() {
    return Form(
      key: _signUpFormKey,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    children: [
                      TextFormField(
                        controller: _registerEmailController,
                        keyboardType: TextInputType.emailAddress,
                        validator: _emailValidator,
                        decoration: const InputDecoration(
                          labelText: AuthStrings.emailLabel,
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _registerPasswordController,
                        obscureText: _signUpObscure,
                        validator: _passwordValidator,
                        decoration: InputDecoration(
                          labelText: AuthStrings.passwordLabel,
                          prefixIcon: const Icon(Icons.lock_outline_rounded),
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                              () => _signUpObscure = !_signUpObscure,
                            ),
                            icon: Icon(
                              _signUpObscure
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _registerPasswordRepeatController,
                        obscureText: _signUpRepeatObscure,
                        validator: _passwordValidator,
                        decoration: InputDecoration(
                          labelText: AuthStrings.passwordRepeatLabel,
                          prefixIcon: const Icon(Icons.lock_clock_outlined),
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                              () =>
                                  _signUpRepeatObscure = !_signUpRepeatObscure,
                            ),
                            icon: Icon(
                              _signUpRepeatObscure
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _isLoading ? null : _signUpWithEmail,
                      child: const Text(AuthStrings.signUpButton),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
