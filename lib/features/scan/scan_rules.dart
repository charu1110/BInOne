import '../../core/config/insurers.dart';
import '../../core/utils/money.dart';
import '../backup/import_rules.dart' show matchInsurer;
import '../clients/domain/client.dart';
import '../clients/domain/client_prefill.dart';
import '../clients/domain/client_rules.dart' show normalizeMobile;
import '../codes/domain/code_rules.dart' show cleanOptional;
import '../policies/domain/health_details.dart';
import '../policies/domain/health_rules.dart';
import '../policies/domain/motor_add_ons.dart';
import '../policies/domain/motor_details.dart';
import '../policies/domain/motor_rules.dart';
import '../policies/domain/plan_kinds.dart';
import '../policies/domain/policy.dart';
import '../policies/domain/policy_rules.dart' show addYears;

// Turns what the scan server read (scan-server/src/schema.ts: every field
// present, "" when not printed) into a policy draft for the policy form.
// The agent checks the draft before anything is saved.

/// Required policy fields the document didn't give. The form leaves them
/// empty for the agent instead of guessing.
enum ScanGap { company, number, startDate, premium }

/// Something the agent should know about the draft, besides Claude's own
/// warnings.
enum ScanNoteKind {
  /// The insured person isn't a client and their date of birth wasn't
  /// printed, so they weren't filled in.
  insuredSkipped,

  /// The same for a health member.
  memberSkipped,

  /// The document didn't print nominee shares; they were split equally.
  sharesSplitEqually,

  /// Money-backs were listed by policy year but the start date wasn't
  /// known, so their dates couldn't be worked out.
  payoutsWithoutStart,
}

typedef ScanNote = ({ScanNoteKind kind, String? name});

enum ScanDocumentKind {
  policySchedule,
  benefitIllustration,
  proposalForm,
  premiumReceipt,
  renewalNotice,
  other,
}

/// The first look at a scan: what it is and whose it seems to be.
class ScanSummary {
  const ScanSummary({
    required this.kind,
    required this.proposer,
    this.insurerName,
    this.planName,
    this.policyNumber,
    this.warnings = const [],
  });

  final ScanDocumentKind kind;
  final String? insurerName;
  final String? planName;
  final String? policyNumber;
  final ClientPrefill proposer;

  /// Claude's notes about unclear parts, in English.
  final List<String> warnings;

  /// Nothing useful was read: not an insurance document, or unreadable.
  bool get isEmpty =>
      kind == ScanDocumentKind.other ||
      (insurerName == null && policyNumber == null && proposer.name == null);
}

/// A policy filled from a scan, for the policy form.
class ScanDraft {
  const ScanDraft({
    required this.policy,
    required this.gaps,
    required this.filledCount,
    this.notes = const [],
    this.warnings = const [],
  });

  /// Placeholders stand where [gaps] says a field wasn't found.
  final Policy policy;
  final Set<ScanGap> gaps;

  /// How many details were read from the document.
  final int filledCount;
  final List<ScanNote> notes;
  final List<String> warnings;
}

ScanSummary summarizeScan(Map<String, dynamic> fields) {
  final insurer = _text(fields, 'insurerName');
  return ScanSummary(
    kind:
        _enum(ScanDocumentKind.values, _text(fields, 'documentKind')) ??
        ScanDocumentKind.other,
    insurerName: insurer == null ? null : matchInsurer(insurer).name,
    planName: _text(fields, 'planName'),
    policyNumber: _text(fields, 'policyNumber'),
    proposer: scannedProposer(fields),
    warnings: _warnings(fields),
  );
}

ClientPrefill scannedProposer(Map<String, dynamic> fields) {
  final p = _object(fields, 'proposer');
  final name = _text(p, 'name');
  final mobile = _text(p, 'mobile');
  return ClientPrefill(
    name: name == null ? null : tidyName(name),
    mobile: mobile == null ? null : normalizeMobile(mobile),
    dateOfBirth: _date(p, 'dateOfBirth'),
    gender: _enum(Gender.values, _text(p, 'gender')),
    email: _text(p, 'email'),
    address: _text(p, 'address'),
    city: _text(p, 'city'),
    pinCode: _text(p, 'pinCode'),
  );
}

/// Clients who are probably the scanned proposer: same mobile, or same name
/// (ignoring "Shri", "Smt" and the like) unless the dates of birth differ.
/// Best matches first.
List<Client> likelyClients(ClientPrefill person, List<Client> clients) {
  final name = person.name == null ? null : _nameKey(person.name!);
  final scored = <(Client, int)>[];
  for (final client in clients) {
    var score = 0;
    if (person.mobile != null && client.mobile == person.mobile) score += 2;
    if (name != null && _nameKey(client.name) == name) {
      final dob = person.dateOfBirth;
      if (dob != null && !_sameDay(dob, client.dateOfBirth)) continue;
      score += dob == null ? 2 : 3;
    }
    if (score > 0) scored.add((client, score));
  }
  scored.sort((a, b) => b.$2.compareTo(a.$2));
  return [for (final (client, _) in scored) client];
}

/// The draft policy for [clientId], the client the agent said it belongs to.
ScanDraft buildScanDraft(
  Map<String, dynamic> fields, {
  required String clientId,
  required List<Client> clients,
  required DateTime today,

  /// The policy's start date when updating an existing policy, used when
  /// the document lists money-backs by policy year only.
  DateTime? knownStart,
}) {
  final gaps = <ScanGap>{};
  final notes = <ScanNote>[];
  final proposer = clients.where((c) => c.id == clientId).firstOrNull;

  final insurerText = _text(fields, 'insurerName');
  if (insurerText == null) gaps.add(ScanGap.company);
  final insurer = insurerText == null
      ? (id: otherInsurerId, name: '')
      : matchInsurer(insurerText);

  final number = _text(fields, 'policyNumber');
  if (number == null) gaps.add(ScanGap.number);
  final start = _date(fields, 'startDate');
  if (start == null) gaps.add(ScanGap.startDate);
  final premium = _rupees(fields, 'premium');
  if (premium == null) gaps.add(ScanGap.premium);

  final motorFields = _object(fields, 'motor');
  final healthFields = _object(fields, 'health');
  final type =
      _enum(PolicyType.values, _text(fields, 'policyType')) ??
      (_text(motorFields, 'registrationNumber') != null
          ? PolicyType.motor
          : _objects(healthFields, 'members').isNotEmpty
          ? PolicyType.health
          : PolicyType.life);
  final kind = planKindsFor(type)
      .where((k) => k.id == _text(fields, 'planKind'))
      .firstOrNull;

  final modeText = _text(fields, 'paymentMode');
  final term = _whole(fields, 'policyTermYears');
  final ppt = _whole(fields, 'premiumPayingTermYears');
  final payType = modeText == 'single'
      ? PremiumPayType.single
      : (ppt != null && term != null && ppt < term)
      ? PremiumPayType.limited
      : PremiumPayType.regular;

  final guaranteed = _rupees(fields, 'maturityGuaranteed');
  final at4 = _rupees(fields, 'maturityAt4');
  final at8 = _rupees(fields, 'maturityAt8');
  final maturityType = guaranteed != null
      ? MaturityType.guaranteed
      : (at4 != null || at8 != null)
      ? MaturityType.nonGuaranteed
      : null;

  // Finds the person among the proposer's clients, else a typed person
  // (which needs a date of birth), else null with a note.
  InsuredPerson? person(
    Map<String, dynamic> map, {
    required String relationKey,
    required ScanNoteKind skipped,
  }) {
    final name = _text(map, 'name');
    final relation = _text(map, relationKey);
    if (relation == 'self' ||
        (name != null &&
            proposer != null &&
            _nameKey(name) == _nameKey(proposer.name))) {
      return InsuredPerson.client(clientId);
    }
    if (name == null) return null;
    final known = clients
        .where((c) => _nameKey(c.name) == _nameKey(name))
        .firstOrNull;
    if (known != null) return InsuredPerson.client(known.id!);
    final dob = _date(map, 'dateOfBirth');
    if (dob == null) {
      notes.add((kind: skipped, name: tidyName(name)));
      return null;
    }
    return InsuredPerson.other(
      name: tidyName(name),
      dateOfBirth: dob,
      relation: _relation(relation),
    );
  }

  InsuredPerson? insured;
  if (type == PolicyType.life || type == PolicyType.other) {
    final assured = _object(fields, 'lifeAssured');
    if (_text(assured, 'name') != null) {
      insured = person(
        assured,
        relationKey: 'relationToProposer',
        skipped: ScanNoteKind.insuredSkipped,
      );
      // The proposer themself is stored as "no separate insured".
      if (insured?.clientId == clientId) insured = null;
    }
  }

  return ScanDraft(
    gaps: gaps,
    notes: notes,
    warnings: _warnings(fields),
    filledCount: _countFilled(fields),
    policy: Policy(
      clientId: clientId,
      insurerId: insurer.id,
      insurerName: insurer.name,
      policyNumber: number ?? '',
      type: type,
      kindId: kind?.id,
      kindName: kind?.name,
      status: PolicyStatus.inForce,
      startDate: start ?? today,
      premiumPaise: premium ?? 0,
      payType: payType,
      paymentMode: payType == PremiumPayType.single
          ? null
          : _enum(PaymentMode.values, modeText) ?? PaymentMode.yearly,
      policyTermYears: term,
      premiumPayingTermYears: payType == PremiumPayType.limited ? ppt : null,
      planName: _text(fields, 'planName'),
      planUin: _text(fields, 'planUin')?.toUpperCase(),
      sumAssuredPaise: _rupees(fields, 'sumAssured'),
      maturityType: maturityType,
      maturityGuaranteedPaise: guaranteed,
      maturityAt4Paise: maturityType == MaturityType.nonGuaranteed ? at4 : null,
      maturityAt8Paise: maturityType == MaturityType.nonGuaranteed ? at8 : null,
      insured: insured,
      nominees: _nominees(fields, notes),
      survivalBenefits: _survivalBenefits(fields, start ?? knownStart, notes),
      riders: [
        for (final r in _objects(fields, 'riders'))
          if (_text(r, 'name') case final name?)
            Rider(
              name: name,
              coverPaise: _rupees(r, 'cover'),
              premiumPaise: _rupees(r, 'premium'),
            ),
      ],
      health: type == PolicyType.health
          ? HealthDetails(
              members: [
                for (final m in _objects(healthFields, 'members'))
                  if (person(
                        m,
                        relationKey: 'relation',
                        skipped: ScanNoteKind.memberSkipped,
                      )
                      case final who?)
                    HealthMember(
                      person: who,
                      sumInsuredPaise: _rupees(m, 'sumInsured'),
                      cardId: _text(m, 'cardId'),
                    ),
              ],
              periodYears: switch (_whole(healthFields, 'periodYears')) {
                final years? when years >= 1 && years <= 3 => years,
                _ => 1,
              },
              bonusPaise: _rupees(healthFields, 'cumulativeBonus'),
              coveredSince: _date(healthFields, 'coveredSince'),
              previousInsurer: _text(healthFields, 'previousInsurer'),
              // Rarely printed; the usual values, as for a typed policy.
              initialWaitingDays: usualInitialWaitingDays,
              preExistingWaitingMonths: usualPreExistingWaitingMonths,
              specificWaitingMonths: usualSpecificWaitingMonths,
              coPayPercent: _whole(healthFields, 'coPayPercent'),
              deductiblePaise: _rupees(healthFields, 'deductible'),
              tpaName: _text(healthFields, 'tpaName'),
              tpaHelpline: _text(healthFields, 'tpaHelpline'),
            )
          : null,
      motor: type == PolicyType.motor ? _motor(motorFields) : null,
      source: const PolicySource.online(),
    ),
  );
}

MotorDetails _motor(Map<String, dynamic> fields) {
  final parts = <MotorPart, MotorPartCover>{
    for (final (part, key) in [
      (MotorPart.ownDamage, 'ownDamage'),
      (MotorPart.thirdParty, 'thirdParty'),
      (MotorPart.ownerDriverPa, 'ownerDriverPa'),
    ])
      if (_date(fields, '${key}Expiry') != null ||
          _rupees(fields, '${key}Premium') != null)
        part: MotorPartCover(
          premiumPaise: _rupees(fields, '${key}Premium'),
          expiry: _date(fields, '${key}Expiry'),
        ),
  };
  final plate = _text(fields, 'registrationNumber');
  final ncb = int.tryParse(_text(fields, 'ncbPercent') ?? '');
  final year = int.tryParse(_text(fields, 'manufactureYear') ?? '');
  return MotorDetails(
    registrationNumber: plate == null ? null : normalizeRegistration(plate),
    vehicleType: _enum(VehicleType.values, _text(fields, 'vehicleType')),
    makeModel: _text(fields, 'makeModel'),
    manufactureYear: year,
    fuel: _enum(FuelType.values, _text(fields, 'fuel')),
    // Nothing read about the parts: start like a new policy (the usual
    // three parts on) so the agent only fills in dates.
    parts: parts.isNotEmpty
        ? parts
        : const {
            MotorPart.thirdParty: MotorPartCover(),
            MotorPart.ownerDriverPa: MotorPartCover(),
            MotorPart.ownDamage: MotorPartCover(),
          },
    idvPaise: _rupees(fields, 'idv'),
    ncbPercent: ncb != null && ncbSlabs.contains(ncb) ? ncb : null,
    addOnIds: [
      for (final id in _list<String>(fields, 'addOns'))
        if (motorAddOns.any((a) => a.id == id)) id,
    ],
    financier: _text(fields, 'financier'),
    chassisLast: _text(fields, 'chassisLast'),
    engineLast: _text(fields, 'engineLast'),
  );
}

/// Money-backs from the document: its own dates, else "end of policy year
/// N" counted from [start]. Rows without an amount are skipped.
List<SurvivalBenefit> _survivalBenefits(
  Map<String, dynamic> fields,
  DateTime? start,
  List<ScanNote> notes,
) {
  final benefits = <SurvivalBenefit>[];
  var missedStart = false;
  for (final row in _objects(fields, 'survivalBenefits')) {
    final amount = _rupees(row, 'amount');
    if (amount == null) continue;
    final year = _whole(row, 'policyYear');
    final date =
        _date(row, 'date') ??
        (year == null || start == null ? null : addYears(start, year));
    if (date == null) {
      missedStart = missedStart || year != null;
      continue;
    }
    benefits.add(SurvivalBenefit(date: date, amountPaise: amount));
  }
  if (missedStart) {
    notes.add((kind: ScanNoteKind.payoutsWithoutStart, name: null));
  }
  return benefits..sort((a, b) => a.date.compareTo(b.date));
}

List<Nominee> _nominees(Map<String, dynamic> fields, List<ScanNote> notes) {
  final rows = [
    for (final n in _objects(fields, 'nominees'))
      if (_text(n, 'name') != null) n,
  ];
  if (rows.isEmpty) return const [];
  final noShares = rows.every((n) => _whole(n, 'sharePercent') == null);
  if (noShares && rows.length > 1) {
    notes.add((kind: ScanNoteKind.sharesSplitEqually, name: null));
  }
  // Equal split when none were printed; the first nominee takes the
  // remainder so the shares still add up to 100.
  final equal = 100 ~/ rows.length;
  return [
    for (final (i, n) in rows.indexed)
      Nominee(
        name: tidyName(_text(n, 'name')!),
        sharePercent: noShares
            ? equal + (i == 0 ? 100 - equal * rows.length : 0)
            : _whole(n, 'sharePercent') ?? 0,
        relation: _relation(_text(n, 'relation')),
        dateOfBirth: _date(n, 'dateOfBirth'),
        appointeeName: _text(n, 'appointeeName') == null
            ? null
            : tidyName(_text(n, 'appointeeName')!),
      ),
  ];
}

/// "RAVI KUMAR" (as many documents print names) → "Ravi Kumar". Names
/// already in mixed case are kept as printed.
String tidyName(String name) {
  final trimmed = name.trim().replaceAll(RegExp(r'\s+'), ' ');
  if (trimmed != trimmed.toUpperCase()) return trimmed;
  return trimmed
      .split(' ')
      .map(
        (word) =>
            word.isEmpty ? word : word[0] + word.substring(1).toLowerCase(),
      )
      .join(' ');
}

const _titles = {
  'mr',
  'mrs',
  'ms',
  'miss',
  'shri',
  'sri',
  'smt',
  'kumari',
  'kum',
  'dr',
  'master',
  'baby',
};

/// A name for comparing: lower case, no titles or punctuation.
String _nameKey(String name) => name
    .toLowerCase()
    .replaceAll(RegExp(r'[^a-z\s]'), ' ')
    .split(RegExp(r'\s+'))
    .where((w) => w.isNotEmpty && !_titles.contains(w))
    .join(' ');

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

FamilyRelation? _relation(String? value) => value == null || value == 'self'
    ? null
    : _enum(FamilyRelation.values, value);

List<String> _warnings(Map<String, dynamic> fields) => [
  for (final w in _list<String>(fields, 'warnings'))
    if (w.trim().isNotEmpty) w.trim(),
];

/// Counts the details read: every non-empty value, list items included.
int _countFilled(Object? value) => switch (value) {
  final Map<String, dynamic> map =>
    map.entries
        .where((e) => e.key != 'documentKind' && e.key != 'warnings')
        .fold(0, (sum, e) => sum + _countFilled(e.value)),
  final List<dynamic> list => list.fold(0, (sum, v) => sum + _countFilled(v)),
  final String text => text.trim().isEmpty ? 0 : 1,
  _ => 0,
};

// --- Reading the server's JSON safely: anything unexpected is "not found".

String? _text(Map<String, dynamic> map, String key) {
  final value = map[key];
  return value is String ? cleanOptional(value) : null;
}

Map<String, dynamic> _object(Map<String, dynamic> map, String key) {
  final value = map[key];
  return value is Map<String, dynamic> ? value : const {};
}

List<T> _list<T extends Object>(Map<String, dynamic> map, String key) {
  final value = map[key];
  return value is List ? value.whereType<T>().toList() : const [];
}

List<Map<String, dynamic>> _objects(Map<String, dynamic> map, String key) =>
    _list<Map<String, dynamic>>(map, key);

T? _enum<T extends Enum>(List<T> values, String? name) =>
    name == null ? null : values.asNameMap()[name];

int? _rupees(Map<String, dynamic> map, String key) {
  final text = _text(map, key);
  return text == null ? null : parseRupeesToPaise(text);
}

int? _whole(Map<String, dynamic> map, String key) {
  final value = int.tryParse(_text(map, key) ?? '');
  return value == null || value < 1 ? null : value;
}

/// A "YYYY-MM-DD" date, or null if missing or impossible (e.g. 31 Feb).
DateTime? _date(Map<String, dynamic> map, String key) {
  final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$')
      .firstMatch(_text(map, key) ?? '');
  if (match == null) return null;
  final [year, month, day] = [
    for (var i = 1; i <= 3; i++) int.parse(match.group(i)!),
  ];
  final date = DateTime.utc(year, month, day);
  return date.month == month && date.day == day ? date : null;
}
