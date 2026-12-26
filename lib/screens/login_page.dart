import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../auth/auth_controller.dart';
import '../theme/app_tokens.dart';
import '../widgets/help_now.dart';
import '../widgets/privacy_summary_sheet.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLogin = true;
  bool _obscurePassword = true;

  static final RegExp _emailRegex = RegExp(
    r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@"
    r"[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?"
    r"(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*$",
  );

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final auth = context.read<AuthController>();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final success = _isLogin
        ? await auth.signIn(email: email, password: password)
        : await auth.signUp(email: email, password: password);

    if (!mounted || success) {
      return;
    }

    final message = auth.errorMessage ??
        'We could not complete that request. Please try again.';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _forgotPassword() async {
    final email = _emailController.text.trim();
    final controller = TextEditingController(text: email);
    final submitted = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset password'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'Email address',
            hintText: 'Enter your MindBloom email',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Send reset link'),
          ),
        ],
      ),
    ).whenComplete(controller.dispose);

    if (submitted == null || submitted.isEmpty || !mounted) return;
    final auth = context.read<AuthController>();
    final ok = await auth.sendPasswordResetEmail(submitted);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'If an account exists for $submitted, a reset link has been sent.'
              : auth.errorMessage ?? 'Could not send reset email right now.',
        ),
      ),
    );
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Enter your email';
    if (!_emailRegex.hasMatch(email)) return 'Enter a valid email address';
    return null;
  }

  String? _validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Enter your password';
    final minLength = _isLogin ? 6 : 8;
    if (password.length < minLength) {
      return 'Use at least $minLength characters';
    }
    return null;
  }

  void _toggleMode() {
    setState(() => _isLogin = !_isLogin);
  }

  void _continueGuest() {
    context.read<AuthController>().continueAsGuest();
    if (Navigator.canPop(context)) {
      Navigator.popUntil(context, (route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              scheme.primaryContainer,
              Theme.of(context).scaffoldBackgroundColor,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 10, 8, 0),
                  child: HelpNowButton(),
                ),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppBreakpoints.authMaxWidth,
                      ),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.xl),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Icon(
                                  Icons.local_florist_rounded,
                                  color: scheme.primary,
                                  size: 44,
                                ),
                                const SizedBox(height: AppSpacing.md),
                                Text(
                                  auth.isCloudBacked
                                      ? (_isLogin
                                          ? 'Welcome back'
                                          : 'Create account')
                                      : 'Welcome to MindBloom 🌸',
                                  textAlign: TextAlign.center,
                                  style: textTheme.headlineMedium,
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  auth.isCloudBacked
                                      ? (_isLogin
                                          ? 'Sign in to continue your wellness check-ins.'
                                          : 'Set up your calm space for daily support.')
                                      : 'Your calm student wellness space. Entries stay privately on this device.',
                                  textAlign: TextAlign.center,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xl),
                                if (auth.isCloudBacked) ...[
                                  TextFormField(
                                    controller: _emailController,
                                    autofillHints: const [AutofillHints.email],
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    decoration: const InputDecoration(
                                      labelText: 'Email',
                                      helperText:
                                          'Use the email for your MindBloom account.',
                                      prefixIcon: Icon(Icons.email_outlined),
                                    ),
                                    validator: _validateEmail,
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  TextFormField(
                                    controller: _passwordController,
                                    autofillHints: _isLogin
                                        ? const [AutofillHints.password]
                                        : const [AutofillHints.newPassword],
                                    obscureText: _obscurePassword,
                                    textInputAction: TextInputAction.done,
                                    decoration: InputDecoration(
                                      labelText: 'Password',
                                      helperText: _isLogin
                                          ? 'Use at least 6 characters.'
                                          : 'Use at least 8 characters.',
                                      prefixIcon:
                                          const Icon(Icons.lock_outline),
                                      suffixIcon: IconButton(
                                        tooltip: _obscurePassword
                                            ? 'Show password'
                                            : 'Hide password',
                                        onPressed: () => setState(() {
                                          _obscurePassword = !_obscurePassword;
                                        }),
                                        icon: Icon(
                                          _obscurePassword
                                              ? Icons.visibility_outlined
                                              : Icons.visibility_off_outlined,
                                        ),
                                      ),
                                    ),
                                    validator: _validatePassword,
                                    onFieldSubmitted: (_) => _submit(),
                                  ),
                                  if (_isLogin)
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: TextButton(
                                        onPressed: auth.isSubmitting
                                            ? null
                                            : _forgotPassword,
                                        child: const Text('Forgot password?'),
                                      ),
                                    ),
                                  const SizedBox(height: AppSpacing.sm),
                                  ElevatedButton(
                                    onPressed:
                                        auth.isSubmitting ? null : _submit,
                                    child: auth.isSubmitting
                                        ? SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: scheme.onPrimary,
                                            ),
                                          )
                                        : Text(_isLogin ? 'Login' : 'Sign Up'),
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  OutlinedButton.icon(
                                    onPressed: auth.isSubmitting
                                        ? null
                                        : _continueGuest,
                                    icon: const Icon(Icons.lock_outline),
                                    label: const Text(
                                      'Continue without an account',
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  TextButton(
                                    onPressed: _toggleMode,
                                    child: Text(
                                      _isLogin
                                          ? "Don't have an account? Sign Up"
                                          : 'Already have an account? Login',
                                    ),
                                  ),
                                ] else ...[
                                  Container(
                                    padding:
                                        const EdgeInsets.all(AppSpacing.sm),
                                    decoration: BoxDecoration(
                                      color: scheme.surfaceContainerHigh,
                                      borderRadius: AppRadii.input,
                                    ),
                                    child: Text(
                                      'Cloud sign-in is not configured in this build yet, so email login is disabled to keep your account honest and safe.',
                                      textAlign: TextAlign.center,
                                      style: textTheme.bodySmall,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.lg),
                                  ElevatedButton.icon(
                                    onPressed: _continueGuest,
                                    icon: const Icon(Icons.lock_outline),
                                    label: const Text(
                                      'Continue without an account',
                                    ),
                                  ),
                                ],
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  'Your entries stay on this device. No ads, no selling your data.',
                                  textAlign: TextAlign.center,
                                  style: textTheme.bodySmall,
                                ),
                                TextButton(
                                  onPressed: () =>
                                      showPrivacySummarySheet(context),
                                  child: const Text(
                                    'Privacy & Data Notice (PDPA)',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
