import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/dates.dart';
import '../../l10n/app_localizations.dart';
import '../clients/domain/client.dart';
import '../clients/domain/family_rules.dart';
import '../policies/data/policies_repository.dart';
import 'report_builders.dart';
import 'share_report.dart';
import '../../core/theme/app_icons.dart';

/// The client page's PDF button: this client's report, or — for someone in
/// a family — the choice of just them or the whole family.
Future<void> shareClientReport(
  BuildContext context,
  WidgetRef ref, {
  required Client client,
  required List<Client> all,
}) async {
  final l10n = AppLocalizations.of(context);
  final policies = ref.read(policiesProvider).value ?? const [];
  final today = todayInIndia();
  final family = familyOf(client, all);

  var wholeFamily = false;
  if (family != null) {
    final choice = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(AppIcons.person),
              title: Text(l10n.reportsJustClient(client.name)),
              onTap: () => Navigator.pop(context, false),
            ),
            ListTile(
              leading: const Icon(AppIcons.familyRestroom),
              title: Text(l10n.reportsWholeFamily(family.everyone.length)),
              onTap: () => Navigator.pop(context, true),
            ),
          ],
        ),
      ),
    );
    if (choice == null) return;
    wholeFamily = choice;
  }
  if (!context.mounted) return;
  await openReport(
    context,
    ref,
    wholeFamily
        ? familyReport(l10n, family: family!, policies: policies, today: today)
        : clientReport(l10n, client: client, policies: policies, today: today),
  );
}
