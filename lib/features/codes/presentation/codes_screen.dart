import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../data/codes_repository.dart';
import '../domain/agency_code.dart';
import '../domain/code_rules.dart';
import 'code_labels.dart';

class CodesScreen extends ConsumerWidget {
  const CodesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final codes = ref.watch(codesProvider);
    final hasCodes = codes.value?.isNotEmpty ?? false;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.moreMyCodes)),
      floatingActionButton: hasCodes
          ? FloatingActionButton.extended(
              onPressed: () => context.push(AppRoutes.codesAdd),
              icon: const Icon(Icons.add),
              label: Text(l10n.codesAdd),
            )
          : null,
      body: codes.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) =>
            ErrorState(onRetry: () => ref.invalidate(codesProvider)),
        data: (codes) => codes.isEmpty
            ? EmptyState(
                icon: Icons.badge_outlined,
                title: l10n.codesEmptyTitle,
                message: l10n.codesEmptyMessage,
                actionLabel: l10n.codesAdd,
                onAction: () => context.push(AppRoutes.codesAdd),
              )
            : _CodesList(groups: groupCodesByCompany(codes)),
      ),
    );
  }
}

class _CodesList extends StatelessWidget {
  const _CodesList({required this.groups});

  final Map<String, List<AgencyCode>> groups;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return ListView(
      // Leaves room so the last card isn't hidden behind the add button.
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        for (final MapEntry(key: company, value: codes) in groups.entries) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
            child: Text(
              company,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                for (final code in codes)
                  ListTile(
                    title: Text(code.title(l10n)),
                    subtitle: Text(
                      [
                        code.holderLabel(l10n),
                        if (code.note != null) code.note!,
                      ].join(' · '),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push(AppRoutes.codeEdit(code.id!)),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
