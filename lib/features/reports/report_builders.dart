import '../../core/utils/formatters.dart';
import '../../l10n/app_localizations.dart';
import '../clients/domain/client.dart';
import '../clients/domain/family_rules.dart';
import '../clients/presentation/client_labels.dart';
import '../policies/domain/health_rules.dart';
import '../policies/domain/money_rules.dart';
import '../policies/domain/paid_up_rules.dart';
import '../policies/domain/policy.dart';
import '../policies/domain/policy_rules.dart';
import '../policies/domain/policy_status.dart';
import '../policies/presentation/policy_labels.dart';
import '../policies/presentation/status_style.dart';
import 'report_doc.dart';

// Builds each report's content. Customer reports (client, family) show only
// that client's or family's own policies and never agent-only data (private
// remarks, client class, which code it was sold under, commissions).

/// Policies that still matter: not surrendered or claimed.
bool _running(Policy p, DateTime today) =>
    switch (policyState(p, today).status) {
      LiveStatus.surrendered || LiveStatus.claimed => false,
      _ => true,
    };

/// Premium for one year of this policy (0 for single premium).
int yearlyPremiumPaise(Policy p) =>
    p.paymentMode == null ? 0 : p.premiumPaise * 12 ~/ monthsBetweenDues(p);

/// "In force · next due 01-04-2027", "Lapsed · was due …", "Paid-up".
String statusText(AppLocalizations l10n, Policy p, DateTime today) {
  final state = policyState(p, today);
  final due = state.nextDue;
  return switch (state.status) {
    LiveStatus.inForce when due != null =>
      '${state.status.label(l10n)} · ${l10n.reportNextDue(formatDate(due))}',
    LiveStatus.inGrace || LiveStatus.lapsed || LiveStatus.expired
        when due != null =>
      '${state.status.label(l10n)} · ${l10n.duesWasDue(formatDate(due))}',
    _ => state.status.label(l10n),
  };
}

String _policyName(AppLocalizations l10n, Policy p) => [
  l10n.policyTileTitle(p.insurerName, p.policyNumber),
  ?p.planName,
].join('\n');

String _premiumText(AppLocalizations l10n, Policy p) => [
  formatRupees(p.premiumPaise),
  p.paymentMode?.label(l10n) ?? p.payType.label(l10n),
].join('\n');

String _coverText(Policy p) {
  final cover = p.type == PolicyType.health
      ? totalHealthCoverPaise(p)
      : p.sumAssuredPaise;
  return cover == null ? '—' : formatRupees(cover);
}

List<ReportFact> _coverFacts(
  AppLocalizations l10n,
  List<Policy> policies,
  DateTime today,
) {
  final running = policies.where((p) => _running(p, today)).toList();
  int sum(Iterable<int?> values) =>
      values.whereType<int>().fold(0, (a, b) => a + b);
  final life = sum([
    for (final p in running)
      if (p.type == PolicyType.life) p.sumAssuredPaise,
  ]);
  final health = sum([
    for (final p in running)
      if (p.type == PolicyType.health) totalHealthCoverPaise(p),
  ]);
  final motor = running.where((p) => p.type == PolicyType.motor).length;
  final yearly = sum(running.map(yearlyPremiumPaise));
  final paid = sum([for (final p in running) premiumProgress(p)?.paidPaise]);
  final toCome = sum(
    upcomingPayouts(running, today).map((p) => p.countedPaise),
  );
  return [
    ReportFact(l10n.reportPolicies, '${policies.length}'),
    if (life > 0) ReportFact(l10n.reportLifeCover, formatRupees(life)),
    if (health > 0) ReportFact(l10n.reportHealthCover, formatRupees(health)),
    if (motor > 0) ReportFact(l10n.reportVehicles, '$motor'),
    if (yearly > 0) ReportFact(l10n.reportYearlyPremium, formatRupees(yearly)),
    if (paid > 0) ReportFact(l10n.reportPaidSoFar, formatRupees(paid)),
    if (toCome > 0) ReportFact(l10n.reportMoneyToCome, formatRupees(toCome)),
  ];
}

ReportTable _policiesTable(
  AppLocalizations l10n,
  List<Policy> policies,
  DateTime today, {
  String Function(Policy)? whose,
}) => ReportTable(
  title: l10n.reportPoliciesTitle,
  headers: [
    if (whose != null) l10n.reportMember,
    l10n.reportPolicy,
    l10n.reportType,
    l10n.reportStart,
    l10n.reportPremium,
    l10n.reportCover,
    l10n.reportStatus,
  ],
  flex: [if (whose != null) 3, 4, 3, 2, 3, 3, 4],
  rightAligned: {if (whose != null) 4 else 3, if (whose != null) 5 else 4},
  rows: [
    for (final p in policies)
      [
        if (whose != null) whose(p),
        _policyName(l10n, p),
        p.kindLabel(l10n),
        formatDate(p.startDate),
        _premiumText(l10n, p),
        _coverText(p),
        statusText(l10n, p, today),
      ],
  ],
);

ReportTable _payoutsTable(
  AppLocalizations l10n,
  List<Policy> policies,
  DateTime today, {
  String Function(Policy)? whose,
}) {
  final payouts = [for (final p in policies) ...payoutsOf(p)]
    ..sort((a, b) => a.date.compareTo(b.date));
  return ReportTable(
    title: l10n.reportPayoutsTitle,
    headers: [
      l10n.reportDate,
      if (whose != null) l10n.reportMember,
      l10n.reportPolicy,
      l10n.reportWhat,
      l10n.reportAmount,
    ],
    flex: [2, if (whose != null) 3, 4, 3, 3],
    rightAligned: {whose != null ? 4 : 3},
    rows: [
      for (final payout in payouts)
        [
          formatDate(payout.date),
          if (whose != null) whose(payout.policy),
          l10n.policyTileTitle(
            payout.policy.insurerName,
            payout.policy.policyNumber,
          ),
          [
            payout.kind == PayoutKind.maturity
                ? l10n.moneyMaturity
                : l10n.moneyMoneyBack,
            if (payout.date.isBefore(today)) l10n.moneyReceived,
          ].join(' · '),
          _payoutAmount(payout),
        ],
    ],
    totals: payouts.isEmpty
        ? null
        : [
            l10n.reportStillToCome,
            if (whose != null) '',
            '',
            '',
            formatRupees(
              payouts
                  .where((p) => !p.date.isBefore(today))
                  .fold(0, (sum, p) => sum + p.countedPaise),
            ),
          ],
  );
}

String _payoutAmount(Payout payout) {
  if (payout.amountPaise case final amount?) return formatRupees(amount);
  final low = payout.lowPaise;
  final high = payout.highPaise;
  if (low != null && high != null) {
    return '${formatRupees(low)} (4%)\n${formatRupees(high)} (8%)';
  }
  return formatRupees(low ?? high ?? 0);
}

ReportTable? _nomineesTable(AppLocalizations l10n, List<Policy> policies) {
  final rows = [
    for (final p in policies)
      for (final n in p.nominees)
        [
          l10n.policyTileTitle(p.insurerName, p.policyNumber),
          n.name,
          n.relation?.label(l10n) ?? '—',
          '${n.sharePercent}%',
        ],
  ];
  return rows.isEmpty
      ? null
      : ReportTable(
          title: l10n.reportNomineesTitle,
          headers: [
            l10n.reportPolicy,
            l10n.reportNominee,
            l10n.reportRelation,
            l10n.reportShare,
          ],
          flex: const [4, 4, 3, 2],
          rightAligned: const {3},
          rows: rows,
        );
}

String _slug(String text) => text
    .trim()
    .replaceAll(RegExp(r'[^A-Za-z0-9]+'), '-')
    .replaceAll(RegExp(r'^-|-$'), '');

/// One client's own policies, cover, premiums and money coming back.
ReportDoc clientReport(
  AppLocalizations l10n, {
  required Client client,
  required List<Policy> policies,
  required DateTime today,
}) {
  final own = [
    for (final p in policies)
      if (p.clientId == client.id) p,
  ]..sort((a, b) => a.startDate.compareTo(b.startDate));
  return ReportDoc(
    title: client.name,
    subtitle: l10n.reportClientSubtitle,
    fileName: '${_slug(client.name)}-policies',
    forCustomer: true,
    facts: _coverFacts(l10n, own, today),
    tables: [
      _policiesTable(l10n, own, today),
      if (own.any((p) => payoutsOf(p).isNotEmpty))
        _payoutsTable(l10n, own, today),
      ?_nomineesTable(l10n, own),
    ],
    emptyMessage: l10n.reportNoPolicies,
  );
}

/// Every member of a family, their policies and the family's payouts.
ReportDoc familyReport(
  AppLocalizations l10n, {
  required Family family,
  required List<Policy> policies,
  required DateTime today,
}) {
  final names = {for (final c in family.everyone) c.id: c.name};
  final own =
      [
        for (final p in policies)
          if (names.containsKey(p.clientId)) p,
      ]..sort((a, b) {
        final byPerson = family.everyone
            .indexWhere((c) => c.id == a.clientId)
            .compareTo(family.everyone.indexWhere((c) => c.id == b.clientId));
        return byPerson != 0 ? byPerson : a.startDate.compareTo(b.startDate);
      });
  String whose(Policy p) => names[p.clientId] ?? '—';
  return ReportDoc(
    title: l10n.reportFamilyTitle(family.head.name),
    subtitle: l10n.reportFamilySubtitle(family.everyone.length),
    fileName: '${_slug(family.head.name)}-family-policies',
    forCustomer: true,
    facts: _coverFacts(l10n, own, today),
    tables: [
      _policiesTable(l10n, own, today, whose: whose),
      if (own.any((p) => payoutsOf(p).isNotEmpty))
        _payoutsTable(l10n, own, today, whose: whose),
      ?_nomineesTable(l10n, own),
    ],
    emptyMessage: l10n.reportNoPolicies,
  );
}

/// The agent's book: money-backs and maturities between [today] and [until],
/// with the client's phone to call, and a total per year.
ReportDoc payoutsReport(
  AppLocalizations l10n, {
  required List<Policy> policies,
  required List<Client> clients,
  required DateTime today,
  required DateTime until,
}) {
  final byId = {for (final c in clients) c.id: c};
  final payouts = upcomingPayouts(policies, today, until: until);
  final years = {for (final p in payouts) p.date.year}.toList()..sort();
  final total = payouts.fold(0, (sum, p) => sum + p.countedPaise);
  return ReportDoc(
    title: l10n.listPayouts,
    subtitle: l10n.reportPeriod(formatDate(today), formatDate(until)),
    fileName: 'money-backs-and-maturities',
    forCustomer: false,
    facts: [
      ReportFact(l10n.reportPayoutsCount, '${payouts.length}'),
      ReportFact(l10n.reportTotal, formatRupees(total)),
    ],
    tables: [
      ReportTable(
        headers: [
          l10n.reportDate,
          l10n.reportClient,
          l10n.reportPhone,
          l10n.reportPolicy,
          l10n.reportWhat,
          l10n.reportAmount,
        ],
        flex: const [2, 3, 3, 4, 2, 3],
        rightAligned: const {5},
        rows: [
          for (final payout in payouts)
            [
              formatDate(payout.date),
              byId[payout.policy.clientId]?.name ?? '—',
              _phone(byId[payout.policy.clientId]),
              l10n.policyTileTitle(
                payout.policy.insurerName,
                payout.policy.policyNumber,
              ),
              payout.kind == PayoutKind.maturity
                  ? l10n.moneyMaturity
                  : l10n.moneyMoneyBack,
              _payoutAmount(payout),
            ],
        ],
      ),
      if (years.length > 1)
        ReportTable(
          title: l10n.reportByYear,
          headers: [l10n.reportYear, l10n.reportPayoutsCount, l10n.reportTotal],
          flex: const [2, 2, 3],
          rightAligned: const {1, 2},
          rows: [
            for (final year in years)
              [
                '$year',
                '${payouts.where((p) => p.date.year == year).length}',
                formatRupees(
                  payouts
                      .where((p) => p.date.year == year)
                      .fold(0, (sum, p) => sum + p.countedPaise),
                ),
              ],
          ],
        ),
    ],
    emptyMessage: l10n.payoutsEmptyTitle,
  );
}

String _phone(Client? client) =>
    client == null ? '—' : formatMobile(client.mobile);

/// One of the lists (in grace, due in 30 days, lapsed, expired), for the
/// agent to work through: who, phone, policy, amount, date.
ReportDoc dueListReport(
  AppLocalizations l10n, {
  required String title,
  required List<DueItem> items,
  required List<Client> clients,
  required DateTime today,
}) {
  final byId = {for (final c in clients) c.id: c};
  final total = items.fold(0, (sum, i) => sum + i.policy.premiumPaise);
  return ReportDoc(
    title: title,
    subtitle: l10n.reportAsOn(formatDate(today)),
    fileName: _slug(title).toLowerCase(),
    forCustomer: false,
    facts: [
      ReportFact(l10n.reportPolicies, '${items.length}'),
      ReportFact(l10n.reportPremiumTotal, formatRupees(total)),
    ],
    tables: [
      ReportTable(
        headers: [
          l10n.reportClient,
          l10n.reportPhone,
          l10n.reportPolicy,
          l10n.reportPremium,
          l10n.reportDueDate,
        ],
        flex: const [3, 3, 4, 3, 2],
        rightAligned: const {3},
        rows: [
          for (final item in items)
            [
              byId[item.policy.clientId]?.name ?? '—',
              _phone(byId[item.policy.clientId]),
              _policyName(l10n, item.policy),
              _premiumText(l10n, item.policy),
              formatDate(item.state.nextDue!),
            ],
        ],
        totals: items.isEmpty
            ? null
            : [l10n.reportTotal, '', '', formatRupees(total), ''],
      ),
    ],
    emptyMessage: l10n.reportNothingInList,
  );
}

/// Paid-up policies: when premiums stopped, estimated paid-up cover and
/// until when they can usually be revived — to win them back.
ReportDoc paidUpReport(
  AppLocalizations l10n, {
  required List<Policy> policies,
  required List<Client> clients,
  required DateTime today,
}) {
  final byId = {for (final c in clients) c.id: c};
  final paidUp = [
    for (final p in policies)
      if (p.status == PolicyStatus.paidUp) p,
  ];
  return ReportDoc(
    title: l10n.reportPaidUpTitle,
    subtitle: l10n.reportAsOn(formatDate(today)),
    fileName: 'paid-up-policies',
    forCustomer: false,
    facts: [ReportFact(l10n.reportPolicies, '${paidUp.length}')],
    tables: [
      ReportTable(
        headers: [
          l10n.reportClient,
          l10n.reportPhone,
          l10n.reportPolicy,
          l10n.reportFup,
          l10n.reportPaidUpCover,
          l10n.reportRevivableUntil,
        ],
        flex: const [3, 3, 4, 2, 3, 2],
        rightAligned: const {4},
        rows: [
          for (final p in paidUp)
            if (paidUpFacts(p) case final facts)
              [
                byId[p.clientId]?.name ?? '—',
                _phone(byId[p.clientId]),
                _policyName(l10n, p),
                facts == null ? '—' : formatDate(facts.firstUnpaid),
                facts?.paidUpSumAssuredPaise == null
                    ? '—'
                    : '≈ ${formatRupees(facts!.paidUpSumAssuredPaise!)}',
                facts == null ? '—' : formatDate(facts.revivableUntil),
              ],
        ],
      ),
    ],
    emptyMessage: l10n.reportNothingInList,
  );
}

/// Filters for the "Policies" report; empty sets mean "all".
class PolicyFilter {
  const PolicyFilter({
    this.insurerNames = const {},
    this.types = const {},
    this.codeIds = const {},
  });

  final Set<String> insurerNames;
  final Set<PolicyType> types;
  final Set<String> codeIds;

  bool matches(Policy p) =>
      (insurerNames.isEmpty || insurerNames.contains(p.insurerName)) &&
      (types.isEmpty || types.contains(p.type)) &&
      (codeIds.isEmpty || codeIds.contains(p.source.codeId));
}

List<Policy> filterPolicies(List<Policy> policies, PolicyFilter filter) => [
  for (final p in policies)
    if (filter.matches(p)) p,
];

/// Policies matching a filter (company / type / code), grouped by client.
ReportDoc policiesReport(
  AppLocalizations l10n, {
  required List<Policy> policies,
  required List<Client> clients,
  required DateTime today,
  required String filterText,
}) {
  final byId = {for (final c in clients) c.id: c};
  final sorted = [...policies]
    ..sort((a, b) {
      final byName = (byId[a.clientId]?.name ?? '').toLowerCase().compareTo(
        (byId[b.clientId]?.name ?? '').toLowerCase(),
      );
      return byName != 0 ? byName : a.startDate.compareTo(b.startDate);
    });
  final yearly = sorted
      .where((p) => _running(p, today))
      .fold(0, (sum, p) => sum + yearlyPremiumPaise(p));
  return ReportDoc(
    title: l10n.reportPoliciesTitle,
    subtitle: filterText,
    fileName: 'policies',
    forCustomer: false,
    facts: [
      ReportFact(l10n.reportPolicies, '${sorted.length}'),
      ReportFact(
        l10n.reportClients,
        '${{for (final p in sorted) p.clientId}.length}',
      ),
      ReportFact(l10n.reportYearlyPremium, formatRupees(yearly)),
    ],
    tables: [
      ReportTable(
        headers: [
          l10n.reportClient,
          l10n.reportPhone,
          l10n.reportPolicy,
          l10n.reportType,
          l10n.reportPremium,
          l10n.reportCover,
          l10n.reportStatus,
        ],
        flex: const [3, 3, 4, 3, 3, 3, 4],
        rightAligned: const {4, 5},
        rows: [
          for (final p in sorted)
            [
              byId[p.clientId]?.name ?? '—',
              _phone(byId[p.clientId]),
              _policyName(l10n, p),
              p.kindLabel(l10n),
              _premiumText(l10n, p),
              _coverText(p),
              statusText(l10n, p, today),
            ],
        ],
      ),
    ],
    emptyMessage: l10n.reportNoPolicies,
  );
}
