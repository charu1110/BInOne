import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/blue_header.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/error_state.dart';
import '../clients/data/clients_repository.dart';
import 'data/policies_repository.dart';
import 'domain/policy.dart';
import 'domain/policy_rules.dart';
import 'presentation/policy_labels.dart';
import 'presentation/policy_tile.dart';
import 'presentation/status_style.dart';
import '../../shared/widgets/fade_in.dart';
import '../../core/theme/app_icons.dart';

/// Every policy of the agent, across all companies, with search and a type
/// filter. Policies are added from a client's page.
class PoliciesScreen extends ConsumerStatefulWidget {
  const PoliciesScreen({super.key});

  @override
  ConsumerState<PoliciesScreen> createState() => _PoliciesScreenState();
}

class _PoliciesScreenState extends ConsumerState<PoliciesScreen> {
  String _query = '';
  PolicyType? _type;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final policies = ref.watch(policiesProvider);
    final clients = ref.watch(clientsProvider);
    final hasPolicies =
        !clients.isLoading && (policies.value?.isNotEmpty ?? false);

    Widget body;
    if (policies.isLoading || clients.isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (policies.hasError || clients.hasError) {
      body = ErrorState(
        onRetry: () => ref
          ..invalidate(policiesProvider)
          ..invalidate(clientsProvider),
      );
    } else if (policies.requireValue.isEmpty) {
      body = EmptyState(
        icon: AppIcons.descriptionOutlined,
        title: l10n.policiesEmptyTitle,
        message: l10n.policiesEmptyMessage,
        actionLabel: l10n.policiesGoToClients,
        onAction: () => context.go(AppRoutes.clients),
      );
    } else {
      final names = {
        for (final client in clients.requireValue) client.id!: client.name,
      };
      final shown = searchPolicies(
        policies.requireValue,
        clientNames: names,
        query: _query,
        type: _type,
      );
      body = Column(
        children: [
          BlueHeader(
            children: [
              SearchBar(
                hintText: l10n.policiesSearch,
                leading: const Icon(AppIcons.search, color: AppColors.neutral),
                constraints: const BoxConstraints(minHeight: 44),
                elevation: const WidgetStatePropertyAll(0),
                backgroundColor: const WidgetStatePropertyAll(Colors.white),
                onChanged: (value) => setState(() => _query = value),
              ),
            ],
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: [
                _TypeChip(
                  label: l10n.policiesAllTypes,
                  color: AppColors.brand,
                  selected: _type == null,
                  onSelected: () => setState(() => _type = null),
                ),
                for (final type in PolicyType.values) ...[
                  const SizedBox(width: 8),
                  _TypeChip(
                    label:
                        '${type.label(l10n)} · '
                        '${policies.requireValue.where((p) => p.type == type).length}',
                    color: type.color,
                    icon: type.icon,
                    selected: _type == type,
                    onSelected: () => setState(() => _type = type),
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l10n.listShowing(shown.length, policies.requireValue.length),
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          Expanded(
            child: shown.isEmpty
                ? Center(child: Text(l10n.policiesNoMatch))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    itemCount: shown.length,
                    itemBuilder: (context, index) => FadeIn(
                      index: index < 8 ? index : 0,
                      child: Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        clipBehavior: Clip.antiAlias,
                        child: PolicyTile(
                          policy: shown[index],
                          clientName: names[shown[index].clientId],
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        // Square bottom: the blue strip with the search bar continues it.
        shape: hasPolicies ? const RoundedRectangleBorder() : null,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.navPolicies),
            if (hasPolicies)
              Text(
                l10n.policiesHeaderCount(policies.requireValue.length),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.white70,
                ),
              ),
          ],
        ),
      ),
      body: body,
    );
  }
}

/// A filter chip that fills with its own colour when selected.
class _TypeChip extends StatelessWidget {
  const _TypeChip({
    required this.label,
    required this.color,
    required this.selected,
    required this.onSelected,
    this.icon,
  });

  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onSelected;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final tone = Tone.of(context, color);
    final textColor = selected ? Colors.white : tone.onContainer;
    return ChoiceChip(
      avatar: icon == null ? null : Icon(icon, size: 18, color: textColor),
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: tone.color,
      side: BorderSide(color: tone.container),
      labelStyle: TextStyle(color: textColor, fontWeight: FontWeight.w600),
      onSelected: (_) => onSelected(),
    );
  }
}
