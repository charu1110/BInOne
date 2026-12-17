import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/widgets/success_snackbar.dart';
import 'app_lock_settings.dart';
import 'device_unlocker.dart';
import '../../core/theme/app_icons.dart';

/// More → Account: turn the app lock on or off. Turning it on (or off)
/// needs one successful unlock first, so it's known to work on this phone
/// and someone else can't simply switch it off.
class AppLockTile extends ConsumerWidget {
  const AppLockTile({super.key});

  Future<void> _change(BuildContext context, WidgetRef ref, bool on) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final unlocker = ref.read(deviceUnlockerProvider);
    if (!await unlocker.isAvailable()) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.lockNotAvailable)));
      return;
    }
    if (!await unlocker.unlock(l10n.lockConfirmReason)) return;
    await ref.read(appLockEnabledProvider.notifier).set(on);
    showSuccess(messenger, on ? l10n.lockTurnedOn : l10n.lockTurnedOff);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final enabled = ref.watch(appLockEnabledProvider).value ?? false;
    return SwitchListTile(
      secondary: const Icon(AppIcons.fingerprint),
      title: Text(l10n.lockSetting),
      subtitle: Text(l10n.lockSettingHelp),
      value: enabled,
      onChanged: (on) => _change(context, ref, on),
    );
  }
}
