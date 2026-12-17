import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/section_card.dart';
import '../domain/policy.dart';
import '../domain/policy_status.dart';
import 'policy_labels.dart';
import 'status_style.dart';
import '../../../core/theme/app_icons.dart';

/// One policy in a list: the type's coloured icon, company and number, who
/// it's for and the premium, and a coloured status badge. Tapping opens it.
class PolicyTile extends StatelessWidget {
  const PolicyTile({
    super.key,
    required this.policy,
    this.clientName,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
  });

  final Policy policy;

  /// Shown on the Policies tab; left out on a client's own page.
  final String? clientName;

  /// Less inside a card that already has its own padding.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final mode = policy.paymentMode;
    final state = policyState(policy, todayInIndia());
    final due = state.nextDue;
    final tone = Tone.of(context, policy.type.color);
    final premium = mode == null
        ? '${formatRupees(policy.premiumPaise)} · ${l10n.payTypeSingle}'
        : l10n.policyPremiumEvery(
            formatRupees(policy.premiumPaise),
            mode.label(l10n),
          );

    return ListTile(
      contentPadding: padding,
      leading: CircleAvatar(
        backgroundColor: tone.container,
        child: Icon(policy.type.icon, color: tone.onContainer),
      ),
      title: Text(
        l10n.policyTileTitle(policy.insurerName, policy.policyNumber),
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text([?clientName, policy.kindLabel(l10n), premium].join(' · ')),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ToneBadge(
                  label: state.status.label(l10n),
                  color: state.status.color,
                  icon: state.status.icon,
                ),
                if (due != null && state.status == LiveStatus.inForce)
                  Text(
                    l10n.policyNextDue(formatDate(due)),
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: AppColors.neutral),
                  ),
              ],
            ),
          ],
        ),
      ),
      trailing: const Icon(AppIcons.chevronRight),
      onTap: () => context.push(AppRoutes.policyDetails(policy.id!)),
    );
  }
}
