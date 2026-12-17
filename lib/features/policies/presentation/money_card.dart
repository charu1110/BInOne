import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/section_card.dart';
import '../domain/money_rules.dart';
import '../domain/policy.dart';
import 'policy_labels.dart';
import '../../../core/theme/app_icons.dart';

/// The policy's money at a glance: premiums paid and still to pay, then
/// every money-back and the maturity — received, next, upcoming — and the
/// total coming back.
class MoneyCard extends StatelessWidget {
  const MoneyCard({super.key, required this.policy, required this.today});

  final Policy policy;
  final DateTime today;

  /// Whether there is anything to show for this policy.
  static bool hasContent(Policy policy) =>
      policy.type == PolicyType.life &&
      (policy.paymentMode != null ||
          payoutsOf(policy).isNotEmpty ||
          policy.pensionAmountPaise != null);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final progress = premiumProgress(policy);
    final payouts = payoutsOf(policy);
    final total = payouts.fold(0, (sum, p) => sum + p.countedPaise);
    final anyEstimate = payouts.any((p) => p.amountPaise == null);

    Widget fact(String label, String value, {String? detail}) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.labelMedium),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          if (detail != null) Text(detail, style: theme.textTheme.bodySmall),
        ],
      ),
    );

    return SectionCard(
      title: l10n.moneyTitle,
      icon: AppIcons.savingsOutlined,
      color: AppColors.success,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (progress != null)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                fact(
                  l10n.moneyPaid,
                  l10n.moneyAbout(formatRupees(progress.paidPaise)),
                  detail: progress.payableCount == null
                      ? l10n.moneyPremiumsCount(progress.paidCount)
                      : l10n.moneyPremiumsOf(
                          progress.paidCount,
                          progress.payableCount!,
                        ),
                ),
                if (progress.remainingCount != null)
                  fact(
                    l10n.moneyToPay,
                    progress.remainingCount == 0
                        ? l10n.moneyAllPaid
                        : l10n.moneyAbout(
                            formatRupees(
                              progress.remainingPaise(policy.premiumPaise)!,
                            ),
                          ),
                    detail: progress.remainingCount == 0
                        ? null
                        : l10n.moneyPremiumsCount(progress.remainingCount!),
                  ),
              ],
            ),
          if (payouts.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              l10n.moneyComingBack,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            for (final payout in payouts)
              PayoutRow(
                payout: payout,
                state: payoutState(payout, payouts, today),
              ),
            const Divider(),
            Row(
              children: [
                Expanded(
                  child: Text(
                    anyEstimate ? l10n.moneyTotalAtLeast : l10n.moneyTotal,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                Text(
                  formatRupees(total),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.success,
                  ),
                ),
              ],
            ),
          ],
          if (policy.pensionAmountPaise != null) ...[
            const SizedBox(height: 10),
            Text(
              [
                l10n.policyDetailsPension,
                formatRupees(policy.pensionAmountPaise!),
                ?policy.pensionFrequency?.label(l10n),
                if (policy.pensionStartDate != null)
                  l10n.moneyPensionFrom(formatDate(policy.pensionStartDate!)),
              ].join(' · '),
            ),
          ],
        ],
      ),
    );
  }
}

/// One money-back or maturity: date, what, how much, and a mark for
/// received / next / upcoming.
class PayoutRow extends StatelessWidget {
  const PayoutRow({
    super.key,
    required this.payout,
    required this.state,
    this.title,
    this.onTap,
  });

  final Payout payout;
  final PayoutState state;

  /// Shown above the date, e.g. the client's name on a family list.
  final String? title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final color = switch (state) {
      PayoutState.received => theme.disabledColor,
      PayoutState.next => AppColors.success,
      PayoutState.upcoming => AppColors.money,
    };
    final what = payout.kind == PayoutKind.maturity
        ? l10n.moneyMaturity
        : l10n.moneyMoneyBack;
    final amount = payoutAmountText(l10n, payout);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Icon(
              switch (state) {
                PayoutState.received => AppIcons.checkCircle,
                PayoutState.next => AppIcons.starRounded,
                PayoutState.upcoming => AppIcons.schedule,
              },
              size: 20,
              color: color,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null)
                    Text(
                      title!,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  Text(
                    [
                      formatDate(payout.date),
                      what,
                      if (state == PayoutState.next) l10n.moneyNext,
                      if (state == PayoutState.received) l10n.moneyReceived,
                    ].join(' · '),
                    style: TextStyle(
                      color: state == PayoutState.received ? color : null,
                      fontWeight: state == PayoutState.next
                          ? FontWeight.w700
                          : null,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              amount,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: state == PayoutState.received ? color : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "₹1,10,000", or "₹8,10,000 – ₹9,50,000" for a non-guaranteed maturity
/// (4%–8% illustration).
String payoutAmountText(AppLocalizations l10n, Payout payout) {
  if (payout.amountPaise case final amount?) return formatRupees(amount);
  final low = payout.lowPaise;
  final high = payout.highPaise;
  if (low != null && high != null) {
    return '${formatRupees(low)} – ${formatRupees(high)}';
  }
  return formatRupees(low ?? high ?? 0);
}
