import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/paid_up_rules.dart';
import '../../../core/theme/app_icons.dart';

/// What a paid-up policy means in plain words: when premiums stopped, how
/// many were paid, the estimated paid-up cover and until when it can be
/// revived. Used on the policy form and the policy page.
class PaidUpSummary extends StatelessWidget {
  const PaidUpSummary({
    super.key,
    required this.facts,
    required this.today,
    this.color,
  });

  final PaidUpFacts facts;
  final DateTime today;

  /// Text colour, e.g. on a coloured banner.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final style = TextStyle(color: color);
    final strong = style.copyWith(fontWeight: FontWeight.w700);
    final payable = facts.premiumsPayable;
    final estimate = facts.paidUpSumAssuredPaise;
    final revivalOver = today.isAfter(facts.revivableUntil);

    Widget line(String text, {TextStyle? textStyle, IconData? icon}) => Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2, right: 8),
            child: Icon(
              icon ?? AppIcons.circle,
              size: icon == null ? 6 : 16,
              color: color,
            ),
          ),
          Expanded(child: Text(text, style: textStyle ?? style)),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        line(
          l10n.paidUpFupLabel(formatDate(facts.firstUnpaid)),
          textStyle: strong,
        ),
        line(
          payable == null
              ? l10n.paidUpPremiumsPaidCount(facts.premiumsPaid)
              : l10n.paidUpPremiumsPaid(facts.premiumsPaid, payable),
        ),
        if (estimate != null) line(l10n.paidUpEstimate(formatRupees(estimate))),
        if (facts.mayHaveNoValue)
          line(
            l10n.paidUpMayHaveNoValue(facts.fullYearsPaid),
            textStyle: strong,
            icon: AppIcons.warningAmberRounded,
          ),
        line(
          revivalOver
              ? l10n.paidUpRevivalOver(formatDate(facts.revivableUntil))
              : l10n.paidUpRevivable(formatDate(facts.revivableUntil)),
          textStyle: revivalOver ? style : strong,
          icon: AppIcons.restartAlt,
        ),
      ],
    );
  }
}
