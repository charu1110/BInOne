import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/section_card.dart';
import '../../codes/data/codes_repository.dart';
import '../data/policies_repository.dart';
import '../domain/policy_rules.dart';
import 'policy_labels.dart';
import 'policy_tile.dart';
import '../../../core/theme/app_icons.dart';

/// The policies on a client's page — ones they pay for and ones that cover
/// them — with a button to add a new policy for this client.
class ClientPoliciesCard extends ConsumerWidget {
  const ClientPoliciesCard({super.key, required this.clientId});

  final String clientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final policies = ref.watch(policiesProvider);
    final codes = ref.watch(codesProvider).value ?? const [];

    return SectionCard(
      title: l10n.clientPoliciesTitle,
      icon: AppIcons.descriptionOutlined,
      color: AppColors.life,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(l10n.clientPoliciesEmpty),
                  ),
                ];
              }
              return [
                // Which codes / online / other agents this client's
                // policies came from.
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final source in distinctSources(own))
                        ToneBadge(
                          label: source.label(l10n, codes),
                          color: AppColors.brand,
                          icon: AppIcons.sellOutlined,
                        ),
                    ],
                  ),
                ),
                for (final policy in own)
                  PolicyTile(
                    policy: policy,
                    padding: const EdgeInsets.symmetric(vertical: 2),
                  ),
              ];
            },
          ),
          const SizedBox(height: 8),
          FilledButton.tonalIcon(
            onPressed: () => context.push(AppRoutes.policyAdd(clientId)),
            icon: const Icon(AppIcons.add),
            label: Text(l10n.clientAddPolicy),
          ),
        ],
      ),
    );
  }
}
