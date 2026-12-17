import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/auth_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/settings_group.dart';
import '../lock/app_lock_tile.dart';
import '../../core/theme/app_icons.dart';

/// The signed-in number and Sign out.
class AccountSection extends ConsumerWidget {
  const AccountSection({super.key});

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.accountSignOutTitle),
        content: Text(l10n.accountSignOutMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.accountSignOut),
          ),
        ],
      ),
    );
    if (ok ?? false) await ref.read(authRepositoryProvider).signOut();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider).value;
    final phone = session?.phoneNumber;
    final email = session?.email;

    return SettingsGroup(
      title: l10n.accountTitle,
      children: [
        ListTile(
          leading: const Icon(AppIcons.verifiedUser, color: AppColors.success),
          // Who is signed in is shown on the blue strip above.
          title: Text(
            phone == null && email != null
                ? l10n.accountGoogle
                : l10n.accountSignedInPhone,
          ),
          subtitle: Text(l10n.accountSafeShort),
          trailing: TextButton(
            onPressed: () => _signOut(context, ref),
            child: Text(l10n.accountSignOut),
          ),
        ),
        const AppLockTile(),
      ],
    );
  }
}
