// Owner: M4.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/language_button.dart';
import '../../../../core/widgets/theme_toggle_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/auth_notice_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_helpers.dart';
import '../widgets/auth_notice_card.dart';
import '../widgets/password_field.dart';
import 'confirm_email_screen.dart';
import 'sign_up_screen.dart';

/// Email and password login. The router opens the app once signed in.
class LoginScreen extends ConsumerStatefulWidget {
  /// Creates the screen.
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  // Opens the screen that sends the confirmation link again.
  void _openConfirmEmail() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ConfirmEmailScreen(email: _email.text.trim()),
      ),
    );
  }

  // Checks the form, then signs in. Errors show in a SnackBar.
  Future<void> _logIn() async {
    if (!_formKey.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isLoading = true);
    try {
      await ref.read(authProvider.notifier).signIn(_email.text, _password.text);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(authErrorText(l10n, e))));
      if (mounted && isEmailNotConfirmed(e)) _openConfirmEmail();
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Draws the header, the form and the link to sign up.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final notice = ref.watch(authNoticeProvider);
    return Scaffold(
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
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [LanguageButton(), ThemeToggleButton()],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AuthHeader(title: l10n.welcomeBack),
                    const SizedBox(height: AppSpacing.md),
                    if (notice != null)
                      AuthNoticeCard(
                        notice: notice,
                        onNewLink: _openConfirmEmail,
                      ),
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
                      onSubmitted: _logIn,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppButton(
                      label: l10n.logIn,
                      isLoading: _isLoading,
                      onPressed: _logIn,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SignUpScreen()),
                      ),
                      child: Text(l10n.noAccountYet),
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
