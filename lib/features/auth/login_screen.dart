import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/auth_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../l10n/app_localizations.dart';
import '../clients/domain/client_rules.dart';
import '../../core/theme/app_icons.dart';

/// Sign in with Google (free, the account already on the phone) or with a
/// mobile number and a 6-digit SMS code. The router opens the app once
/// signed in.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phoneForm = GlobalKey<FormState>();
  final _codeForm = GlobalKey<FormState>();
  final _phone = TextEditingController();
  final _code = TextEditingController();

  /// Set once the code has been sent.
  String? _verificationId;
  String? _sentTo;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  String _message(AppLocalizations l10n, Object error) =>
      switch (error is AuthFailure ? error.problem : AuthProblem.other) {
        AuthProblem.wrongCode => l10n.loginWrongCode,
        AuthProblem.tooManyTries => l10n.loginTooManyTries,
        AuthProblem.noConnection => l10n.errorNoConnection,
        AuthProblem.invalidNumber => l10n.clientFormMobileInvalid,
        AuthProblem.notEnabled => l10n.loginNotEnabled,
        AuthProblem.googleNotSetUp => l10n.loginGoogleNotSetUp,
        AuthProblem.other => l10n.loginFailed,
      };

  Future<void> _run(Future<void> Function() action) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } catch (error) {
      if (mounted) setState(() => _error = _message(l10n, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendCode() async {
    if (!_phoneForm.currentState!.validate()) return;
    final phone = normalizeMobile(_phone.text)!;
    await _run(() async {
      final id = await ref.read(authRepositoryProvider).sendCode(phone);
      // Null: the phone read the SMS itself and is already signed in.
      if (id != null && mounted) {
        setState(() {
          _verificationId = id;
          _sentTo = phone;
        });
      }
    });
  }

  Future<void> _google() =>
      _run(() => ref.read(authRepositoryProvider).signInWithGoogle());

  Future<void> _confirm() async {
    if (!_codeForm.currentState!.validate()) return;
    await _run(
      () => ref
          .read(authRepositoryProvider)
          .confirmCode(_verificationId!, _code.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tone = Tone.of(context, AppColors.brand);
    final wasTemporary = ref.watch(sessionProvider).value?.isAnonymous ?? false;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: tone.container,
                  child: Icon(
                    AppIcons.shieldOutlined,
                    size: 40,
                    color: tone.onContainer,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.appTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  wasTemporary ? l10n.loginKeepData : l10n.loginWhy,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                if (_verificationId == null) ...[
                  FilledButton.icon(
                    onPressed: _busy ? null : _google,
                    icon: const Icon(AppIcons.accountCircleOutlined),
                    label: Text(l10n.loginGoogle),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      const Expanded(child: Divider()),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          l10n.loginOrPhone,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                      const Expanded(child: Divider()),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
                if (_verificationId == null)
                  Form(
                    key: _phoneForm,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _phone,
                          decoration: InputDecoration(
                            labelText: l10n.loginPhone,
                            prefixText: '+91 ',
                          ),
                          keyboardType: TextInputType.phone,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(10),
                          ],
                          validator: (value) =>
                              normalizeMobile(value ?? '') == null
                              ? l10n.clientFormMobileInvalid
                              : null,
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton(
                          onPressed: _busy ? null : _sendCode,
                          child: Text(l10n.loginSendCode),
                        ),
                      ],
                    ),
                  )
                else
                  Form(
                    key: _codeForm,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l10n.loginCodeSent(formatMobile(_sentTo!)),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _code,
                          decoration: InputDecoration(
                            labelText: l10n.loginCode,
                          ),
                          keyboardType: TextInputType.number,
                          autofillHints: const [AutofillHints.oneTimeCode],
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(6),
                          ],
                          validator: (value) => (value ?? '').length == 6
                              ? null
                              : l10n.loginCodeInvalid,
                        ),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: _busy ? null : _confirm,
                          child: Text(l10n.loginVerify),
                        ),
                        TextButton(
                          onPressed: _busy
                              ? null
                              : () => setState(() {
                                  _verificationId = null;
                                  _code.clear();
                                }),
                          child: Text(l10n.loginChangeNumber),
                        ),
                      ],
                    ),
                  ),
                if (_busy) ...[
                  const SizedBox(height: 16),
                  const LinearProgressIndicator(),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
