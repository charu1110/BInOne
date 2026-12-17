import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/client_classes.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/name_avatar.dart';
import '../../../shared/widgets/section_card.dart';
import '../../codes/data/codes_repository.dart';
import '../../codes/domain/agency_code.dart';
import '../../codes/presentation/code_labels.dart';
import '../../policies/data/policies_repository.dart';
import '../../policies/domain/policy.dart';
import '../../policies/domain/policy_rules.dart';
import '../data/clients_repository.dart';
import '../domain/client.dart';
import '../domain/client_rules.dart';
import '../domain/family_rules.dart';
import '../../../shared/widgets/fade_in.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/utils/dates.dart';
import '../../policies/domain/policy_status.dart';
import '../../../core/theme/app_icons.dart';

class ClientsScreen extends ConsumerWidget {
  const ClientsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final codes = ref.watch(codesProvider);
    final clients = ref.watch(clientsProvider);
    final policies = ref.watch(policiesProvider);
    final hasClients = clients.value?.isNotEmpty ?? false;

    Widget body;
    if (codes.isLoading || clients.isLoading || policies.isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (codes.hasError || clients.hasError || policies.hasError) {
      body = ErrorState(
        onRetry: () => ref
          ..invalidate(codesProvider)
          ..invalidate(clientsProvider)
          ..invalidate(policiesProvider),
      );
    } else if (!hasClients) {
      body = EmptyState(
        icon: AppIcons.peopleOutline,
        title: l10n.clientsEmptyTitle,
        message: l10n.clientsEmptyMessage,
        actionLabel: l10n.clientsAdd,
        onAction: () => context.push(AppRoutes.clientsAdd),
      );
    } else {
      body = _ClientsList(
        clients: clients.requireValue,
        codes: codes.requireValue,
        policies: policies.requireValue,
      );
    }

    return Scaffold(
      appBar: AppBar(
        // Square bottom: the blue strip with the search bar continues it.
        shape: hasClients ? const RoundedRectangleBorder() : null,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.navClients),
            if (hasClients)
              Text(
                l10n.clientsHeaderCounts(
                  clients.requireValue.length,
                  familyCount(clients.requireValue),
                ),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.white70,
                ),
              ),
          ],
        ),
      ),
      // Adding is done with the app-wide + button.
      body: body,
    );
  }
}

class _ClientsList extends StatefulWidget {
  const _ClientsList({
    required this.clients,
    required this.codes,
    required this.policies,
  });

  final List<Client> clients;
  final List<AgencyCode> codes;

  /// A client's sources (codes / online / other agent) come from these.
  final List<Policy> policies;

  @override
  State<_ClientsList> createState() => _ClientsListState();
}

class _ClientsListState extends State<_ClientsList> {
  String _query = '';

  /// `code:<id>`, `online` or `otherAgent`; null for all sources.
  String? _source;
  String? _clientClass;

  /// Clients with a policy from the selected source, or null for everyone.
  Set<String>? _clientIdsFor(String? source) {
    if (source == null) return null;
    return source.startsWith('code:')
        ? clientIdsWithSource(widget.policies, codeId: source.substring(5))
        : clientIdsWithSource(
            widget.policies,
            kind: SourceKind.values.byName(source),
          );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sources = {
      for (final code in widget.codes) 'code:${code.id}': code.shortLabel(l10n),
      SourceKind.online.name: l10n.sourceOnline,
      SourceKind.otherAgent.name: l10n.sourceOtherAgent,
    };
    // A deleted code can't stay selected as a filter.
    final source = sources.containsKey(_source) ? _source : null;
    final shown = searchClients(
      widget.clients,
      query: _query,
      clientClass: _clientClass,
      onlyIds: _clientIdsFor(source),
    );

    final policyCounts = <String, int>{};
    for (final policy in widget.policies) {
      policyCounts.update(policy.clientId, (n) => n + 1, ifAbsent: () => 1);
    }
    final dueFlags = clientDueFlags(widget.policies, todayInIndia());

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          decoration: const BoxDecoration(
            color: AppColors.brand,
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(AppSizes.barRadius),
            ),
          ),
          child: SearchBar(
            hintText: l10n.clientsSearch,
            leading: const Icon(AppIcons.search, color: AppColors.neutral),
            constraints: const BoxConstraints(minHeight: 44),
            elevation: const WidgetStatePropertyAll(0),
            backgroundColor: const WidgetStatePropertyAll(Colors.white),
            onChanged: (value) => setState(() => _query = value),
          ),
        ),
        _FilterRow(
          icon: AppIcons.starOutline,
          allLabel: l10n.clientsAllClasses,
          options: {for (final c in clientClasses) c.id: c.name},
          colors: {for (final c in clientClasses) c.id: c.color},
          selected: _clientClass,
          onSelected: (id) => setState(() => _clientClass = id),
        ),
        _FilterRow(
          icon: AppIcons.badgeOutlined,
          allLabel: l10n.clientsAllCodes,
          options: sources,
          colors: const {},
          selected: source,
          onSelected: (key) => setState(() => _source = key),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              l10n.listShowing(shown.length, widget.clients.length),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
        Expanded(
          child: shown.isEmpty
              ? Center(child: Text(l10n.clientsNoMatch))
              : ListView.builder(
                  // Leaves room so the last row isn't hidden behind the button.
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  itemCount: shown.length,
                  // Only the first rows are staggered; later ones (while
                  // scrolling) fade in at once.
                  itemBuilder: (context, index) => FadeIn(
                    index: index < 8 ? index : 0,
                    child: _ClientCard(
                      client: shown[index],
                      all: widget.clients,
                      policyCount: policyCounts[shown[index].id] ?? 0,
                      due: dueFlags[shown[index].id],
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

/// A sideways-scrolling row of chips: "All …" plus one chip per option.
/// A selected chip fills with its option's colour (or the brand colour).
class _FilterRow extends StatelessWidget {
  const _FilterRow({
    required this.icon,
    required this.allLabel,
    required this.options,
    required this.colors,
    required this.selected,
    required this.onSelected,
  });

  final IconData icon;
  final String allLabel;

  /// id → label.
  final Map<String, String> options;

  /// id → colour; options without one use the brand colour.
  final Map<String, Color> colors;
  final String? selected;
  final ValueChanged<String?> onSelected;

  Widget _chip(BuildContext context, String label, String? id) {
    final tone = Tone.of(context, colors[id] ?? AppColors.brand);
    final isSelected = selected == id;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      showCheckmark: false,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      backgroundColor: Theme.of(context).colorScheme.surface,
      selectedColor: tone.color,
      labelStyle: TextStyle(
        fontSize: 13,
        color: isSelected ? Colors.white : tone.onContainer,
        fontWeight: FontWeight.w600,
      ),
      side: BorderSide(color: tone.container),
      onSelected: (_) => onSelected(id),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.neutral),
          const SizedBox(width: 8),
          _chip(context, allLabel, null),
          for (final MapEntry(key: id, value: label) in options.entries) ...[
            const SizedBox(width: 8),
            _chip(context, label, id),
          ],
        ],
      ),
    );
  }
}

/// One client in a compact row: initials, name, family and number of
/// policies, and a badge when a premium is due or in grace.
class _ClientCard extends StatelessWidget {
  const _ClientCard({
    required this.client,
    required this.all,
    required this.policyCount,
    this.due,
  });

  final Client client;
  final List<Client> all;
  final int policyCount;
  final ClientDue? due;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final family = familyOf(client, all);
    final clientClass = clientClassById(client.clientClass);
    final isHead = family != null && family.head.id == client.id;
    final line = [
      if (family != null)
        isHead
            ? l10n.clientsFamilyOfCount(family.everyone.length)
            : l10n.clientFamilyOf(family.head.name),
      l10n.clientsPolicyCount(policyCount),
      if (clientClass != null) l10n.clientClassLabel(clientClass.name),
    ].join(' · ');

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () => context.push(AppRoutes.clientDetails(client.id!)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Row(
            children: [
              NameAvatar(name: client.name, radius: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      client.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      line,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (due != null) ...[
                const SizedBox(width: 8),
                ToneBadge(
                  label: due == ClientDue.inGrace
                      ? l10n.clientsBadgeGrace
                      : l10n.clientsBadgeDue,
                  color: due == ClientDue.inGrace
                      ? AppColors.danger
                      : AppColors.warning,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
