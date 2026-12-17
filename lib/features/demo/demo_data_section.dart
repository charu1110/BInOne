import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/dates.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/settings_group.dart';
import '../../shared/widgets/success_snackbar.dart';
import '../clients/data/clients_repository.dart';
import '../codes/data/codes_repository.dart';
import '../policies/data/policies_repository.dart';
import 'demo_data.dart';
import '../../core/theme/app_icons.dart';

/// "Demo data" on the More screen (debug builds only): fills the agent's
/// account with made-up clients and policies to try every screen, and
/// removes them again without touching real records.
class DemoDataSection extends ConsumerStatefulWidget {
  const DemoDataSection({super.key});

  @override
  ConsumerState<DemoDataSection> createState() => _DemoDataSectionState();
}

class _DemoDataSectionState extends ConsumerState<DemoDataSection> {
  bool _busy = false;

  Future<bool> _confirm(String title, String message, String action) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  /// Deletes every record whose id starts with "demo-". Deleting a policy
  /// also deletes its payments.
  Future<void> _removeDemo() async {
    final policies = await ref.read(policiesRepositoryProvider.future);
    final clients = await ref.read(clientsRepositoryProvider.future);
    final codes = await ref.read(codesRepositoryProvider.future);
    for (final policy in ref.read(policiesProvider).value ?? const []) {
      if (isDemoId(policy.id)) await policies.delete(policy.id!);
    }
    for (final client in ref.read(clientsProvider).value ?? const []) {
      if (isDemoId(client.id)) await clients.delete(client.id!);
    }
    for (final code in ref.read(codesProvider).value ?? const []) {
      if (isDemoId(code.id)) await codes.delete(code.id!);
    }
  }

  Future<void> _loadDemo() async {
    final data = buildDemoData(todayInIndia());
    // Loading twice would double the payments, so start clean.
    await _removeDemo();
    final policies = await ref.read(policiesRepositoryProvider.future);
    final clients = await ref.read(clientsRepositoryProvider.future);
    final codes = await ref.read(codesRepositoryProvider.future);
    for (final code in data.codes) {
      await codes.save(code);
    }
    await clients.saveAll(data.clients);
    for (final policy in data.policies) {
      await policies.save(policy);
    }
    for (final payment in data.payments) {
      await policies.recordPayment(payment);
    }
    for (final claim in data.claims) {
      await policies.saveClaim(claim);
    }
  }

  Future<void> _run(Future<void> Function() action, String done) async {
    final messenger = ScaffoldMessenger.of(context);
    final error = AppLocalizations.of(context).errorNoConnection;
    setState(() => _busy = true);
    try {
      await action();
      showSuccess(messenger, done);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Watched so their lists are ready when "Remove" needs them.
    final policies = ref.watch(policiesProvider).value ?? const [];
    ref
      ..watch(clientsProvider)
      ..watch(codesProvider);
    final hasDemo = policies.any((p) => isDemoId(p.id));
    final sample = buildDemoData(todayInIndia());

    return SettingsGroup(
      title: l10n.demoTitle,
      children: [
        ListTile(
          leading: const Icon(
            AppIcons.scienceOutlined,
            color: AppColors.family,
          ),
          title: Text(hasDemo ? l10n.demoReload : l10n.demoLoad),
          subtitle: Text(
            l10n.demoHelp(sample.clients.length, sample.policies.length),
          ),
          trailing: _busy
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : null,
          onTap: _busy
              ? null
              : () async {
                  if (!await _confirm(
                    l10n.demoLoadTitle,
                    l10n.demoLoadMessage,
                    l10n.demoLoad,
                  )) {
                    return;
                  }
                  await _run(_loadDemo, l10n.demoLoaded);
                },
        ),
        if (hasDemo)
          ListTile(
            leading: const Icon(AppIcons.deleteSweepOutlined),
            title: Text(l10n.demoRemove),
            onTap: _busy
                ? null
                : () async {
                    if (!await _confirm(
                      l10n.demoRemove,
                      l10n.demoRemoveMessage,
                      l10n.demoRemove,
                    )) {
                      return;
                    }
                    await _run(_removeDemo, l10n.demoRemoved);
                  },
          ),
      ],
    );
  }
}
