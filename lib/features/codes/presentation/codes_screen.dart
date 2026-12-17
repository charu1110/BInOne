import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/name_avatar.dart';
import '../../../shared/widgets/section_card.dart';
import '../../policies/data/policies_repository.dart';
import '../../policies/domain/policy.dart';
import '../../policies/domain/policy_rules.dart';
import '../data/codes_repository.dart';
import '../domain/agency_code.dart';
import '../domain/code_rules.dart';
import 'code_labels.dart';
import '../../../core/theme/app_icons.dart';

class CodesScreen extends ConsumerWidget {
  const CodesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final codes = ref.watch(codesProvider);
    // Policy counts per code; an empty list until they load.
    final policies = ref.watch(policiesProvider).value ?? const <Policy>[];
    final hasCodes = codes.value?.isNotEmpty ?? false;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.moreMyCodes)),
      floatingActionButton: hasCodes
          ? FloatingActionButton.extended(
              onPressed: () => context.push(AppRoutes.codesAdd),
              icon: const Icon(AppIcons.add),
              label: Text(l10n.codesAdd),
            )
          : null,
      body: codes.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) =>
            ErrorState(onRetry: () => ref.invalidate(codesProvider)),
        data: (codes) => codes.isEmpty
            ? EmptyState(
                icon: AppIcons.badgeOutlined,
                title: l10n.codesEmptyTitle,
                message: l10n.codesEmptyMessage,
                actionLabel: l10n.codesAdd,
                onAction: () => context.push(AppRoutes.codesAdd),
              )
            : _CodesList(
                groups: groupCodesByCompany(codes),
                policies: policies,
              ),
      ),
    );
  }
}

class _CodesList extends StatelessWidget {
  const _CodesList({required this.groups, required this.policies});

  final Map<String, List<AgencyCode>> groups;
  final List<Policy> policies;

  @override
  Widget build(BuildContext context) {
    return ListView(
      // Leaves room so the last card isn't hidden behind the add button.
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        for (final MapEntry(key: company, value: codes) in groups.entries) ...[
          SectionCard(
            title: company,
            icon: AppIcons.business,
            color: avatarColor(company),
            child: Column(
              children: [
                for (final code in codes)
                  _CodeTile(
                    code: code,
                    policyCount: countPoliciesUsingCode(policies, code.id!),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// One code: a coloured icon for its type, the number, whose it is, and how
/// many policies were sold under it.
class _CodeTile extends StatelessWidget {
  const _CodeTile({required this.code, required this.policyCount});

  final AgencyCode code;
  final int policyCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tone = Tone.of(context, code.type.color);

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: tone.container,
        child: Icon(code.type.icon, color: tone.onContainer, size: 20),
      ),
      title: Text(
        code.shortName == null
            ? code.title(l10n)
            : l10n.codeTitleNamed(code.shortName!, code.title(l10n)),
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            [
              code.holderLabel(l10n),
              if (code.note != null) code.note!,
            ].join(' · '),
          ),
          const SizedBox(height: 4),
          ToneBadge(
            label: l10n.clientsPolicyCount(policyCount),
            color: policyCount == 0 ? AppColors.neutral : AppColors.life,
            icon: AppIcons.descriptionOutlined,
          ),
        ],
      ),
      trailing: const Icon(AppIcons.chevronRight),
      onTap: () => context.push(AppRoutes.codeEdit(code.id!)),
    );
  }
}
