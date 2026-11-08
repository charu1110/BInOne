import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../l10n/app_localizations.dart';
import '../../codes/data/codes_repository.dart';
import '../data/policies_repository.dart';
import '../domain/policy_rules.dart';
import 'policy_labels.dart';
import 'policy_tile.dart';

/// The policies on a client's page — ones they pay for and ones that cover
/// them — with a button to add a new policy for this client.
class ClientPoliciesCard extends ConsumerWidget {
  const ClientPoliciesCard({super.key, required this.clientId});

  final String clientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final policies = ref.watch(policiesProvider);
    final codes = ref.watch(codesProvider).value ?? const [];

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                l10n.clientPoliciesTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            ...policies.when(
              loading: () => [
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: LinearProgressIndicator(),
                ),
              ],
              error: (error, stackTrace) => [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(l10n.errorNoConnection),
                ),
              ],
              data: (all) {
                final own = policiesOfClient(all, clientId);
                if (own.isEmpty) {
                  return [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      child: Text(l10n.clientPoliciesEmpty),
                    ),
                  ];
                }
                return [
                  // Which codes / online / other agents this client's
                  // policies came from.
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final source in distinctSources(own))
                          Chip(label: Text(source.label(l10n, codes))),
                      ],
                    ),
                  ),
                  for (final policy in own) PolicyTile(policy: policy),
                ];
              },
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: TextButton.icon(
                onPressed: () => context.push(AppRoutes.policyAdd(clientId)),
                icon: const Icon(Icons.add),
                label: Text(l10n.clientAddPolicy),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
