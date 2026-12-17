import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/auth_providers.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import 'access_repository.dart';
import '../../core/theme/app_icons.dart';

/// BInOne is invite-only for now: someone signed in but not yet approved
/// sees this, asks to be let in, and the app opens by itself once approved.
class WaitingScreen extends ConsumerStatefulWidget {
  const WaitingScreen({super.key});

  @override
  ConsumerState<WaitingScreen> createState() => _WaitingScreenState();
}

class _WaitingScreenState extends ConsumerState<WaitingScreen> {
  final _name = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _request(AuthSession session) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _sending = true);
    try {
      final name = _name.text.trim();
      await ref
          .read(accessRepositoryProvider)
          .requestAccess(session, name: name.isEmpty ? null : name);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.errorNoConnection)));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final session = ref.watch(sessionProvider).value;
    final requested = ref.watch(accessProvider).value?.requested ?? false;
    final tone = Tone.of(context, AppColors.brand);
    final who = session?.inviteId;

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
                    requested
                        ? AppIcons.hourglassTop
                        : AppIcons.lockPersonOutlined,
                    size: 40,
                    color: tone.onContainer,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  requested ? l10n.waitingSentTitle : l10n.waitingTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  requested ? l10n.waitingSentHelp : l10n.waitingHelp,
                  textAlign: TextAlign.center,
                ),
                if (who != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    l10n.waitingSignedInAs(who),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
                const SizedBox(height: 24),
                if (!requested && session != null && who != null) ...[
                  TextField(
                    controller: _name,
                    decoration: InputDecoration(labelText: l10n.waitingName),
                    textCapitalization: TextCapitalization.words,
                    maxLength: 100,
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: _sending ? null : () => _request(session),
                    child: Text(l10n.waitingRequest),
                  ),
                ],
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => context.push(AppRoutes.privacy),
                  child: Text(l10n.privacyPolicy),
                ),
                TextButton(
                  onPressed: () => ref.read(authRepositoryProvider).signOut(),
                  child: Text(l10n.accountSignOut),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
