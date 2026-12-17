import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/auth_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/dates.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/error_state.dart';
import '../../shared/widgets/search_picker.dart';
import '../../shared/widgets/section_card.dart';
import '../../shared/widgets/success_snackbar.dart';
import '../clients/data/clients_repository.dart';
import '../clients/domain/client.dart';
import '../clients/domain/family_rules.dart';
import '../codes/data/codes_repository.dart';
import '../codes/presentation/code_labels.dart';
import '../dues/due_bucket_style.dart';
import '../policies/data/policies_repository.dart';
import '../policies/domain/policy.dart';
import '../policies/domain/policy_rules.dart';
import '../policies/domain/policy_status.dart';
import '../policies/presentation/policy_labels.dart';
import '../policies/presentation/status_style.dart';
import 'agent_profile.dart';
import 'report_builders.dart';
import 'report_doc.dart';
import 'share_report.dart';
import '../../core/theme/app_icons.dart';

/// Every report in one place, each one tap away: a client's or family's
/// policies (to give the customer), money-backs and maturities, each list,
/// and policies by company / type / code. PDFs are made on the phone.
class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  final Set<String> _insurers = {};
  final Set<PolicyType> _types = {};
  final Set<String> _codeIds = {};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final policies = ref.watch(policiesProvider);
    final clients = ref.watch(clientsProvider);
    final codes = ref.watch(codesProvider).value ?? const [];
    // Loaded for the PDF header.
    final profile = ref.watch(profileProvider).value;
    ref.watch(sessionProvider);

    Widget body;
    if (policies.isLoading || clients.isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (policies.hasError || clients.hasError) {
      body = ErrorState(
        onRetry: () => ref
          ..invalidate(policiesProvider)
          ..invalidate(clientsProvider),
      );
    } else {
      final all = policies.requireValue;
      final people = clients.requireValue;
      final today = todayInIndia();
      final dues = collectDues(all, today);
      final filter = PolicyFilter(
        insurerNames: _insurers,
        types: _types,
        codeIds: _codeIds,
      );
      final filtered = filterPolicies(all, filter);
      final companies = {for (final p in all) p.insurerName}.toList()..sort();
      final types = [
        for (final t in PolicyType.values)
          if (all.any((p) => p.type == t)) t,
      ];
      final usedCodes = [
        for (final c in codes)
          if (all.any((p) => p.source.codeId == c.id)) c,
      ];

      Future<void> make(ReportDoc doc) => openReport(context, ref, doc);

      body = ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(l10n.reportsHelp),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(AppIcons.badgeOutlined),
              title: Text(l10n.reportsNameOnReports),
              subtitle: Text(
                profile == null || profile.isEmpty
                    ? l10n.reportsNameNotSet
                    : [?profile.name, ?profile.firm].join(' · '),
              ),
              trailing: const Icon(AppIcons.editOutlined),
              onTap: () => _editProfile(profile),
            ),
          ),
          SectionCard(
            title: l10n.reportsForClient,
            icon: AppIcons.personOutline,
            color: AppColors.people,
            child: Column(
              children: [
                _ReportTile(
                  icon: AppIcons.person,
                  title: l10n.reportsOneClient,
                  subtitle: l10n.reportsOneClientHelp,
                  onTap: () async {
                    final client = await _pickClient(people);
                    if (client == null) return;
                    await make(
                      clientReport(
                        l10n,
                        client: client,
                        policies: all,
                        today: today,
                      ),
                    );
                  },
                ),
                _ReportTile(
                  icon: AppIcons.familyRestroom,
                  title: l10n.reportsFamily,
                  subtitle: l10n.reportsFamilyHelp,
                  onTap: () async {
                    final client = await _pickClient(people);
                    if (client == null) return;
                    final family = familyOf(client, people);
                    await make(
                      family == null
                          ? clientReport(
                              l10n,
                              client: client,
                              policies: all,
                              today: today,
                            )
                          : familyReport(
                              l10n,
                              family: family,
                              policies: all,
                              today: today,
                            ),
                    );
                  },
                ),
              ],
            ),
          ),
          SectionCard(
            title: l10n.listPayouts,
            icon: AppIcons.savingsOutlined,
            color: AppColors.success,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (label, years) in [
                  (l10n.reportsNext12Months, 1),
                  (l10n.reportsNext5Years, 5),
                  (l10n.reportsAllComing, 100),
                ])
                  ActionChip(
                    avatar: const Icon(AppIcons.pictureAsPdfOutlined, size: 18),
                    label: Text(label),
                    onPressed: () => make(
                      payoutsReport(
                        l10n,
                        policies: all,
                        clients: people,
                        today: today,
                        until: addYears(today, years),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SectionCard(
            title: l10n.reportsLists,
            icon: AppIcons.listAlt,
            color: AppColors.warning,
            child: Column(
              children: [
                for (final bucket in DueBucket.values)
                  _ReportTile(
                    icon: bucket.icon,
                    color: bucket.color,
                    title: bucket.label(l10n),
                    subtitle: l10n.reportsPolicyCount(
                      duesIn(dues, bucket).length,
                    ),
                    onTap: () => make(
                      dueListReport(
                        l10n,
                        title: bucket.label(l10n),
                        items: duesIn(dues, bucket),
                        clients: people,
                        today: today,
                      ),
                    ),
                  ),
                _ReportTile(
                  icon: LiveStatus.paidUp.icon,
                  color: LiveStatus.paidUp.color,
                  title: l10n.reportPaidUpTitle,
                  subtitle: l10n.reportsPolicyCount(
                    all.where((p) => p.status == PolicyStatus.paidUp).length,
                  ),
                  onTap: () => make(
                    paidUpReport(
                      l10n,
                      policies: all,
                      clients: people,
                      today: today,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SectionCard(
            title: l10n.reportsChoosePolicies,
            icon: AppIcons.filterAltOutlined,
            color: AppColors.info,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.reportsChooseHelp),
                if (companies.length > 1)
                  _Chips(
                    label: l10n.reportsCompany,
                    values: companies,
                    selected: _insurers,
                    labelOf: (c) => c,
                    onChanged: () => setState(() {}),
                  ),
                if (types.length > 1)
                  _Chips(
                    label: l10n.reportType,
                    values: types,
                    selected: _types,
                    labelOf: (t) => t.label(l10n),
                    onChanged: () => setState(() {}),
                  ),
                if (usedCodes.length > 1)
                  _Chips(
                    label: l10n.reportsCode,
                    values: [for (final c in usedCodes) c.id!],
                    selected: _codeIds,
                    labelOf: (id) => usedCodes
                        .firstWhere((c) => c.id == id)
                        .shortLabel(l10n),
                    onChanged: () => setState(() {}),
                  ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: filtered.isEmpty
                      ? null
                      : () => make(
                          policiesReport(
                            l10n,
                            policies: filtered,
                            clients: people,
                            today: today,
                            filterText: _filterText(l10n, usedCodes),
                          ),
                        ),
                  icon: const Icon(AppIcons.pictureAsPdfOutlined),
                  label: Text(l10n.reportsMakePdf(filtered.length)),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.reportsTitle)),
      body: body,
    );
  }

  String _filterText(AppLocalizations l10n, List codes) {
    final parts = [
      if (_insurers.isNotEmpty) _insurers.join(', '),
      if (_types.isNotEmpty) [for (final t in _types) t.label(l10n)].join(', '),
      if (_codeIds.isNotEmpty)
        [
          for (final c in codes)
            if (_codeIds.contains(c.id)) c.shortLabel(l10n),
        ].join(', '),
    ];
    return parts.isEmpty ? l10n.reportsAllPolicies : parts.join(' · ');
  }

  Future<Client?> _pickClient(List<Client> clients) async {
    final l10n = AppLocalizations.of(context);
    final sorted = [...clients]
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    final choice = await showSearchPicker(
      context,
      searchHint: l10n.quickAddWhoseClient,
      items: [for (final c in sorted) (id: c.id!, name: c.name)],
    );
    return choice == null
        ? null
        : clients.where((c) => c.id == choice.id).firstOrNull;
  }

  Future<void> _editProfile(AgentProfile? profile) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final name = TextEditingController(text: profile?.name);
    final firm = TextEditingController(text: profile?.firm);
    final save = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.reportsNameOnReports),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.reportsNameHelp),
            const SizedBox(height: 12),
            TextField(
              controller: name,
              decoration: InputDecoration(labelText: l10n.reportsYourName),
              textCapitalization: TextCapitalization.words,
              maxLength: 100,
            ),
            TextField(
              controller: firm,
              decoration: InputDecoration(labelText: l10n.reportsFirm),
              textCapitalization: TextCapitalization.words,
              maxLength: 100,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.actionSave),
          ),
        ],
      ),
    );
    final updated = AgentProfile(
      name: name.text.trim().isEmpty ? null : name.text.trim(),
      firm: firm.text.trim().isEmpty ? null : firm.text.trim(),
    );
    name.dispose();
    firm.dispose();
    if (save != true) return;
    try {
      final repository = await ref.read(profileRepositoryProvider.future);
      await repository.save(updated);
      showSuccess(messenger, l10n.reportsNameSaved);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.errorNoConnection)));
    }
  }
}

class _ReportTile extends StatelessWidget {
  const _ReportTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon, color: color),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
    subtitle: Text(subtitle),
    trailing: const Icon(AppIcons.pictureAsPdfOutlined),
    onTap: onTap,
  );
}

/// One row of filter chips; none ticked = all.
class _Chips<T> extends StatelessWidget {
  const _Chips({
    required this.label,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onChanged,
  });

  final String label;
  final List<T> values;
  final Set<T> selected;
  final String Function(T) labelOf;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 4),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final value in values)
              FilterChip(
                label: Text(labelOf(value)),
                selected: selected.contains(value),
                onSelected: (on) {
                  on ? selected.add(value) : selected.remove(value);
                  onChanged();
                },
              ),
          ],
        ),
      ],
    ),
  );
}
