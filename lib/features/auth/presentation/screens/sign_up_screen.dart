// Owner: M4.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_helpers.dart';
import '../widgets/password_field.dart';
import 'confirm_email_screen.dart';

/// Creates an account. The database trigger makes the profile row from
/// the name and username given here.
class SignUpScreen extends ConsumerStatefulWidget {
  /// Creates the screen.
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullName = TextEditingController();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _fullName.dispose();
    _username.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  // Checks the form, then creates the account. When Supabase asks for an
  // email confirmation first, the "Check your email" screen takes over.
  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isLoading = true);
    try {
      final signedIn = await ref.read(authProvider.notifier).signUp(
            email: _email.text,
            password: _password.text,
            username: _username.text,
            fullName: _fullName.text,
          );
      // When signed in, the router replaces this screen with the app.
      if (!signedIn) {
        navigator.pushReplacement(
          MaterialPageRoute(
            builder: (_) => ConfirmEmailScreen(
              email: _email.text.trim(),
              justSent: true,
            ),
          ),
        );
      }
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(authErrorText(l10n, e))));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // 3 to 20 English letters, numbers or underscores.
  String? _validateUsername(AppLocalizations l10n, String? value) {
    final ok = RegExp(r'^[a-zA-Z0-9_]{3,20}$').hasMatch((value ?? '').trim());
    return ok ? null : l10n.usernameRule;
  }

  /// Draws the header, the five fields and the button.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppSizes.pageWidth),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AuthHeader(title: l10n.joinHobiverse),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _fullName,
                      textInputAction: TextInputAction.next,
                      validator: (v) =>
                          (v ?? '').trim().isEmpty ? l10n.enterYourName : null,
                      decoration: InputDecoration(
                        labelText: l10n.fullName,
                        prefixIcon: const Icon(Icons.badge_outlined),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _username,
                      textInputAction: TextInputAction.next,
                      validator: (v) => _validateUsername(l10n, v),
                      decoration: InputDecoration(
                        labelText: l10n.username,
                        prefixIcon: const Icon(Icons.alternate_email),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: (v) => validateEmail(l10n, v),
                      decoration: InputDecoration(
                        labelText: l10n.email,
                        prefixIcon: const Icon(Icons.mail_outline),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    PasswordField(
                      controller: _password,
                      label: l10n.password,
                      validator: (v) => validatePassword(l10n, v),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    PasswordField(
                      controller: _confirm,
                      label: l10n.confirmPassword,
                      validator: (v) =>
                          v == _password.text ? null : l10n.passwordsDontMatch,
                      onSubmitted: _signUp,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppButton(
                      label: l10n.signUp,
                      isLoading: _isLoading,
                      onPressed: _signUp,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(l10n.haveAccount),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
