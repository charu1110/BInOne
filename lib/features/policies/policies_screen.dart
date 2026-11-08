import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/error_state.dart';
import '../clients/data/clients_repository.dart';
import 'data/policies_repository.dart';
import 'domain/policy.dart';
import 'domain/policy_rules.dart';
import 'presentation/policy_labels.dart';
import 'presentation/policy_tile.dart';
import 'presentation/status_style.dart';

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
        icon: Icons.description_outlined,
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
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: SearchBar(
              hintText: l10n.policiesSearch,
              leading: const Icon(Icons.search),
              elevation: const WidgetStatePropertyAll(0),
              onChanged: (value) => setState(() => _query = value),
            ),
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
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: shown.length,
                    itemBuilder: (context, index) => Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      clipBehavior: Clip.antiAlias,
                      child: PolicyTile(
                        policy: shown[index],
                        clientName: names[shown[index].clientId],
                      ),
                    ),
                  ),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navPolicies)),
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
