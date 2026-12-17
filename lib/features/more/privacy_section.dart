import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/auth_providers.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/settings_group.dart';
import '../lock/app_lock_settings.dart';
import 'account_deletion.dart';
import '../../core/theme/app_icons.dart';

/// More → Privacy: the policy, and deleting the account with everything in
/// it.
class PrivacySection extends ConsumerWidget {
  const PrivacySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return SettingsGroup(
      title: l10n.privacyTitle,
      children: [
        ListTile(
          leading: const Icon(AppIcons.privacyTipOutlined),
          title: Text(l10n.privacyPolicy),
          trailing: const Icon(AppIcons.chevronRight),
          onTap: () => context.push(AppRoutes.privacy),
        ),
        ListTile(
          leading: const Icon(
            AppIcons.deleteForeverOutlined,
            color: AppColors.danger,
          ),
          title: Text(
            l10n.deleteAccount,
            style: const TextStyle(color: AppColors.danger),
          ),
          subtitle: Text(l10n.deleteAccountHelp),
          onTap: () => _delete(context, ref),
        ),
      ],
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => const _DeleteDialog(),
    );
    if (sure != true || !context.mounted) return;
    try {
      await ref.read(accountDeleterProvider).deleteEverything();
      await ref.read(appLockEnabledProvider.notifier).set(false);
      // The account is gone: back to the login screen.
      await ref.read(authRepositoryProvider).signOut();
    } on DeletionFailure catch (failure) {
      if (!context.mounted) return;
      if (failure.problem == DeletionProblem.signInAgain) {
        await showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l10n.deleteSignInAgainTitle),
            content: Text(l10n.deleteSignInAgain),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.actionCancel),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.pop(context);
                  ref.read(authRepositoryProvider).signOut();
                },
                child: Text(l10n.accountSignOut),
              ),
            ],
          ),
        );
      } else {
        messenger.showSnackBar(SnackBar(content: Text(l10n.deleteFailed)));
      }
    }
  }
}

/// Explains what goes, suggests exporting first, and needs "DELETE" typed.
class _DeleteDialog extends StatefulWidget {
  const _DeleteDialog();

  @override
  State<_DeleteDialog> createState() => _DeleteDialogState();
}

class _DeleteDialogState extends State<_DeleteDialog> {
  final _typed = TextEditingController();

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final confirmed = _typed.text.trim().toUpperCase() == l10n.deleteWord;
    return AlertDialog(
      title: Text(l10n.deleteAccountTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.deleteAccountMessage),
            const SizedBox(height: 12),
            TextField(
              controller: _typed,
              decoration: InputDecoration(
                labelText: l10n.deleteTypeWord(l10n.deleteWord),
              ),
              textCapitalization: TextCapitalization.characters,
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
          onPressed: confirmed ? () => Navigator.pop(context, true) : null,
          child: Text(l10n.deleteForever),
        ),
      ],
    );
  }
}
