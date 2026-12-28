// Owner: M4.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_helpers.dart';

/// "Check your email": shown after sign-up, and whenever someone still has to
/// confirm their email. It can send the link again.
class ConfirmEmailScreen extends ConsumerStatefulWidget {
  /// Creates the screen for [email]. Set [justSent] when a link is on its way.
  const ConfirmEmailScreen({
    super.key,
    this.email = '',
    this.justSent = false,
  });

  final String email;
  final bool justSent;

  /// Supabase sends one email a minute at most to the same person.
  static const waitSeconds = 60;

  @override
  ConsumerState<ConfirmEmailScreen> createState() => _ConfirmEmailScreenState();
}

class _ConfirmEmailScreenState extends ConsumerState<ConfirmEmailScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.email);
  Timer? _timer;
  int _secondsLeft = 0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.justSent) _startWaiting();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _email.dispose();
    super.dispose();
  }

  // Counts down until another email may be sent.
  void _startWaiting() {
    _secondsLeft = ConfirmEmailScreen.waitSeconds;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _secondsLeft--);
      if (_secondsLeft == 0) timer.cancel();
    });
  }

  // Checks the email, then asks for a new link.
  Future<void> _resend() async {
    if (!_formKey.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isLoading = true);
    try {
      await ref.read(authProvider.notifier).resendConfirmation(_email.text);
      messenger.showSnackBar(SnackBar(content: Text(l10n.newLinkSent)));
      if (mounted) setState(_startWaiting);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(authErrorText(l10n, e))));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Draws the explanation, the email box and the two buttons.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final waiting = _secondsLeft > 0;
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
                    AuthHeader(title: l10n.confirmEmailTitle),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      widget.justSent
                          ? l10n.confirmEmailSent
                          : l10n.confirmEmailHelp,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) => validateEmail(l10n, v),
                      decoration: InputDecoration(
                        labelText: l10n.email,
                        prefixIcon: const Icon(Icons.mail_outline),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppButton(
                      label: waiting
                          ? l10n.sendAgainIn(_secondsLeft)
                          : l10n.sendNewLink,
                      isLoading: _isLoading,
                      onPressed: waiting ? null : _resend,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(l10n.backToLogIn),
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
