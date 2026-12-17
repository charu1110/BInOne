import '../../../core/utils/dates.dart';
import '../../clients/domain/client.dart';
import 'health_details.dart';
import 'motor_details.dart';
import 'policy_year.dart';

/// The main kind of cover. Life and health are refined by a plan kind
/// (plan_kinds.dart), e.g. life + pension plan.
enum PolicyType { life, health, motor, other }

/// How long premiums are paid: for the whole term, for fewer years than the
/// term (limited), or once at the start (single).
enum PremiumPayType { regular, limited, single }

/// How often a premium is paid (not used for single-pay policies).
enum PaymentMode { yearly, halfYearly, quarterly, monthly }

/// A maturity amount is either guaranteed (one fixed amount) or not: then
/// the benefit illustration shows it at assumed returns of 4% and 8% a year
/// (IRDAI rule), and the agent copies both.
enum MaturityType { guaranteed, nonGuaranteed }

/// The status the agent sets. [inForce] means "work it out automatically"
/// (in force / in grace / lapsed / matured — see policy_status.dart); the
/// others are decisions that override it. [lapsed] and [matured] are only
/// read from older test data and treated like [inForce].
enum PolicyStatus { inForce, lapsed, paidUp, matured, surrendered, claimed }

enum SourceKind { myCode, online, otherAgent }

/// Who sold the policy: one of the agent's own codes (they earn commission),
/// or online / another agent (the agent only services it).
class PolicySource {
  const PolicySource.myCode(String this.codeId)
    : kind = SourceKind.myCode,
      platform = null,
      agentName = null,
      agentPhone = null,
      agentCode = null;

  /// [platform] e.g. "PolicyBazaar"; optional.
  const PolicySource.online({this.platform})
    : kind = SourceKind.online,
      codeId = null,
      agentName = null,
      agentPhone = null,
      agentCode = null;

  const PolicySource.otherAgent({
    required String this.agentName,
    this.agentPhone,
    this.agentCode,
  }) : kind = SourceKind.otherAgent,
       codeId = null,
       platform = null;

  final SourceKind kind;
  final String? codeId;
  final String? platform;
  final String? agentName;
  final String? agentPhone;
  final String? agentCode;

  Map<String, Object> toMap() => {
    'kind': kind.name,
    'codeId': ?codeId,
    'platform': ?platform,
    'agentName': ?agentName,
    'agentPhone': ?agentPhone,
    'agentCode': ?agentCode,
  };

  factory PolicySource.fromMap(Map<String, dynamic> map) {
    return switch (SourceKind.values.byName(map['kind'] as String)) {
      SourceKind.myCode => PolicySource.myCode(map['codeId'] as String),
      SourceKind.online => PolicySource.online(
        platform: map['platform'] as String?,
      ),
      SourceKind.otherAgent => PolicySource.otherAgent(
        agentName: map['agentName'] as String,
        agentPhone: map['agentPhone'] as String?,
        agentCode: map['agentCode'] as String?,
      ),
    };
  }
}

/// The person whose life/health is covered, when it isn't the proposer:
/// either another client ([clientId]) or someone typed in by name.
class InsuredPerson {
  const InsuredPerson.client(String this.clientId)
    : name = null,
      dateOfBirth = null,
      relation = null;

  const InsuredPerson.other({
    required String this.name,
    required DateTime this.dateOfBirth,
    this.relation,
  }) : clientId = null;

  final String? clientId;
  final String? name;
  final DateTime? dateOfBirth;

  /// Relation to the proposer.
  final FamilyRelation? relation;

  Map<String, Object> toMap() => {
    'clientId': ?clientId,
    'name': ?name,
    if (dateOfBirth != null) 'dateOfBirth': toIsoDate(dateOfBirth!),
    'relation': ?relation?.name,
  };

  factory InsuredPerson.fromMap(Map<String, dynamic> map) {
    final clientId = map['clientId'] as String?;
    if (clientId != null) return InsuredPerson.client(clientId);
    final relation = map['relation'] as String?;
    return InsuredPerson.other(
      name: map['name'] as String,
      dateOfBirth: parseIsoDate(map['dateOfBirth'] as String),
      relation: relation == null
          ? null
          : FamilyRelation.values.byName(relation),
    );
  }
}

class Nominee {
  const Nominee({
    required this.name,
    required this.sharePercent,
    this.relation,
    this.dateOfBirth,
    this.appointeeName,
  });

  final String name;

  /// Whole percent; all nominees of a policy add up to 100.
  final int sharePercent;

  /// Relation to the insured person.
  final FamilyRelation? relation;
  final DateTime? dateOfBirth;

  /// Receives the money for a nominee who is still a minor.
  final String? appointeeName;

  Map<String, Object> toMap() => {
    'name': name,
    'sharePercent': sharePercent,
    'relation': ?relation?.name,
    if (dateOfBirth != null) 'dateOfBirth': toIsoDate(dateOfBirth!),
    'appointeeName': ?appointeeName,
  };

  factory Nominee.fromMap(Map<String, dynamic> map) {
    final relation = map['relation'] as String?;
    final dateOfBirth = map['dateOfBirth'] as String?;
    return Nominee(
      name: map['name'] as String,
      sharePercent: map['sharePercent'] as int,
      relation: relation == null
          ? null
          : FamilyRelation.values.byName(relation),
      dateOfBirth: dateOfBirth == null ? null : parseIsoDate(dateOfBirth),
      appointeeName: map['appointeeName'] as String?,
    );
  }
}

/// An add-on cover, e.g. accidental death benefit.
class Rider {
  const Rider({required this.name, this.coverPaise, this.premiumPaise});

  final String name;
  final int? coverPaise;
  final int? premiumPaise;

  Map<String, Object> toMap() => {
    'name': name,
    'coverPaise': ?coverPaise,
    'premiumPaise': ?premiumPaise,
  };

  factory Rider.fromMap(Map<String, dynamic> map) => Rider(
    name: map['name'] as String,
    coverPaise: map['coverPaise'] as int?,
    premiumPaise: map['premiumPaise'] as int?,
  );
}

/// A money-back payout promised during the policy term.
class SurvivalBenefit {
  const SurvivalBenefit({required this.date, required this.amountPaise});

  final DateTime date;
  final int amountPaise;

  Map<String, Object> toMap() => {
    'date': toIsoDate(date),
    'amountPaise': amountPaise,
  };

  factory SurvivalBenefit.fromMap(Map<String, dynamic> map) => SurvivalBenefit(
    date: parseIsoDate(map['date'] as String),
    amountPaise: map['amountPaise'] as int,
  );
}

/// One insurance policy. [clientId] is the proposer (who pays); [insured]
/// is set only when the covered person is someone else.
class Policy {
  const Policy({
    this.id,
    required this.clientId,
    required this.insurerId,
    required this.insurerName,
    required this.policyNumber,
    required this.type,
    required this.status,
    required this.startDate,
    required this.premiumPaise,
    required this.payType,
    required this.source,
    this.kindId,
    this.kindName,
    this.paymentMode,
    this.premiumPayingTermYears,
    this.policyTermYears,
    this.planName,
    this.planUin,
    this.sumAssuredPaise,
    this.maturityType,
    this.maturityGuaranteedPaise,
    this.maturityAt4Paise,
    this.maturityAt8Paise,
    this.pensionAmountPaise,
    this.pensionFrequency,
    this.pensionStartDate,
    this.bonusAccruedPaise,
    this.loanPaise,
    this.surrenderValuePaise,
    this.valuesAsOn,
    this.insured,
    this.paidUpTo,
    this.firstUnpaidPremium,
    this.nominees = const [],
    this.riders = const [],
    this.survivalBenefits = const [],
    this.health,
    this.motor,
    this.history = const [],
    this.note,
  });

  /// Null until saved.
  final String? id;
  final String clientId;
  final String insurerId;
  final String insurerName;
  final String policyNumber;
  final PolicyType type;

  /// Plan kind id from plan_kinds.dart (e.g. "pension"), or "custom" for a
  /// kind the agent typed. [kindName] is what was shown, so typed kinds and
  /// renamed ones still display correctly.
  final String? kindId;
  final String? kindName;
  final PolicyStatus status;

  /// Calendar date as UTC midnight.
  final DateTime startDate;

  /// Per instalment (or the one-time premium for single pay).
  final int premiumPaise;
  final PremiumPayType payType;

  /// Null for single pay.
  final PaymentMode? paymentMode;

  /// Only for limited pay; regular pay uses [policyTermYears].
  final int? premiumPayingTermYears;
  final int? policyTermYears;
  final String? planName;

  /// IRDAI's unique id for the plan version, e.g. "512N304V02".
  final String? planUin;
  final int? sumAssuredPaise;

  /// Guaranteed: [maturityGuaranteedPaise]. Non-guaranteed: the amounts
  /// illustrated at 4% and 8% a year.
  final MaturityType? maturityType;
  final int? maturityGuaranteedPaise;
  final int? maturityAt4Paise;
  final int? maturityAt8Paise;

  /// Pension plans: how much pension, how often, and from when.
  final int? pensionAmountPaise;
  final PaymentMode? pensionFrequency;
  final DateTime? pensionStartDate;

  /// Current values from the insurer's statement, as on [valuesAsOn]. Not
  /// typed by the agent — to be filled by document scanning (step 10).
  final int? bonusAccruedPaise;
  final int? loanPaise;
  final int? surrenderValuePaise;
  final DateTime? valuesAsOn;

  /// The latest due date whose premium is paid. Later dues are worked out
  /// from here; null means none paid yet.
  final DateTime? paidUpTo;

  /// First unpaid premium (FUP) as the insurer states it, typed when the
  /// policy is marked paid-up. Optional: without it the app uses the due
  /// date after [paidUpTo].
  final DateTime? firstUnpaidPremium;
  final InsuredPerson? insured;
  final List<Nominee> nominees;
  final List<Rider> riders;
  final List<SurvivalBenefit> survivalBenefits;
  final PolicySource source;

  /// Health policies only.
  final HealthDetails? health;

  /// Motor policies only.
  final MotorDetails? motor;

  /// Past years of a renewed (health/motor) policy, oldest first.
  final List<PolicyYear> history;
  final String? note;

  Policy copyWith({
    String? id,
    String? clientId,
    DateTime? paidUpTo,
    String? insurerId,
    String? insurerName,
    String? policyNumber,
    DateTime? startDate,
    int? premiumPaise,
    int? sumAssuredPaise,
    HealthDetails? health,
    MotorDetails? motor,
    List<PolicyYear>? history,
    String? planName,
    String? planUin,
    PremiumPayType? payType,
    int? policyTermYears,
    int? premiumPayingTermYears,
    MaturityType? maturityType,
    int? maturityGuaranteedPaise,
    int? maturityAt4Paise,
    int? maturityAt8Paise,
    List<SurvivalBenefit>? survivalBenefits,
  }) => Policy(
    id: id ?? this.id,
    clientId: clientId ?? this.clientId,
    insurerId: insurerId ?? this.insurerId,
    insurerName: insurerName ?? this.insurerName,
    policyNumber: policyNumber ?? this.policyNumber,
    type: type,
    kindId: kindId,
    kindName: kindName,
    status: status,
    startDate: startDate ?? this.startDate,
    premiumPaise: premiumPaise ?? this.premiumPaise,
    payType: payType ?? this.payType,
    source: source,
    paymentMode: paymentMode,
    premiumPayingTermYears:
        premiumPayingTermYears ?? this.premiumPayingTermYears,
    policyTermYears: policyTermYears ?? this.policyTermYears,
    planName: planName ?? this.planName,
    planUin: planUin ?? this.planUin,
    sumAssuredPaise: sumAssuredPaise ?? this.sumAssuredPaise,
    maturityType: maturityType ?? this.maturityType,
    maturityGuaranteedPaise:
        maturityGuaranteedPaise ?? this.maturityGuaranteedPaise,
    maturityAt4Paise: maturityAt4Paise ?? this.maturityAt4Paise,
    maturityAt8Paise: maturityAt8Paise ?? this.maturityAt8Paise,
    pensionAmountPaise: pensionAmountPaise,
    pensionFrequency: pensionFrequency,
    pensionStartDate: pensionStartDate,
    bonusAccruedPaise: bonusAccruedPaise,
    loanPaise: loanPaise,
    surrenderValuePaise: surrenderValuePaise,
    valuesAsOn: valuesAsOn,
    paidUpTo: paidUpTo ?? this.paidUpTo,
    firstUnpaidPremium: firstUnpaidPremium,
    insured: insured,
    nominees: nominees,
    riders: riders,
    survivalBenefits: survivalBenefits ?? this.survivalBenefits,
    health: health ?? this.health,
    motor: motor ?? this.motor,
    history: history ?? this.history,
    note: note,
  );

  /// Firestore document fields; empty optional fields are left out.
  Map<String, Object> toMap() => {
    'clientId': clientId,
    'insurerId': insurerId,
    'insurerName': insurerName,
    'policyNumber': policyNumber,
    'type': type.name,
    'kindId': ?kindId,
    'kindName': ?kindName,
    'status': status.name,
    'startDate': toIsoDate(startDate),
    'premiumPaise': premiumPaise,
    'payType': payType.name,
    'source': source.toMap(),
    'paymentMode': ?paymentMode?.name,
    'premiumPayingTermYears': ?premiumPayingTermYears,
    'policyTermYears': ?policyTermYears,
    'planName': ?planName,
    'planUin': ?planUin,
    'sumAssuredPaise': ?sumAssuredPaise,
    'maturityType': ?maturityType?.name,
    'maturityGuaranteedPaise': ?maturityGuaranteedPaise,
    'maturityAt4Paise': ?maturityAt4Paise,
    'maturityAt8Paise': ?maturityAt8Paise,
    'pensionAmountPaise': ?pensionAmountPaise,
    'pensionFrequency': ?pensionFrequency?.name,
    if (pensionStartDate != null)
      'pensionStartDate': toIsoDate(pensionStartDate!),
    'bonusAccruedPaise': ?bonusAccruedPaise,
    'loanPaise': ?loanPaise,
    'surrenderValuePaise': ?surrenderValuePaise,
    if (valuesAsOn != null) 'valuesAsOn': toIsoDate(valuesAsOn!),
    if (paidUpTo != null) 'paidUpTo': toIsoDate(paidUpTo!),
    if (firstUnpaidPremium != null)
      'firstUnpaidPremium': toIsoDate(firstUnpaidPremium!),
    if (insured != null) 'insured': insured!.toMap(),
    if (nominees.isNotEmpty) 'nominees': [for (final n in nominees) n.toMap()],
    if (riders.isNotEmpty) 'riders': [for (final r in riders) r.toMap()],
    if (survivalBenefits.isNotEmpty)
      'survivalBenefits': [for (final b in survivalBenefits) b.toMap()],
    if (health != null) 'health': health!.toMap(),
    if (motor != null) 'motor': motor!.toMap(),
    if (history.isNotEmpty) 'history': [for (final y in history) y.toMap()],
    'note': ?note,
  };

  factory Policy.fromMap(String id, Map<String, dynamic> map) {
    List<T> list<T>(String key, T Function(Map<String, dynamic>) read) => [
      for (final item in (map[key] as List?) ?? const [])
        read(Map<String, dynamic>.from(item as Map)),
    ];
    DateTime? date(String key) {
      final value = map[key] as String?;
      return value == null ? null : parseIsoDate(value);
    }

    PaymentMode? mode(String key) {
      final value = map[key] as String?;
      return value == null ? null : PaymentMode.values.byName(value);
    }

    final insured = map['insured'] as Map?;
    final health = map['health'] as Map?;
    final motor = map['motor'] as Map?;
    final maturityType = map['maturityType'] as String?;
    final (type, kindId, kindName) = _readType(map);

    return Policy(
      id: id,
      clientId: map['clientId'] as String,
      insurerId: map['insurerId'] as String,
      insurerName: map['insurerName'] as String,
      policyNumber: map['policyNumber'] as String,
      type: type,
      kindId: kindId,
      kindName: kindName,
      status: PolicyStatus.values.byName(map['status'] as String),
      startDate: parseIsoDate(map['startDate'] as String),
      premiumPaise: map['premiumPaise'] as int,
      payType: PremiumPayType.values.byName(map['payType'] as String),
      source: PolicySource.fromMap(
        Map<String, dynamic>.from(map['source'] as Map),
      ),
      paymentMode: mode('paymentMode'),
      premiumPayingTermYears: map['premiumPayingTermYears'] as int?,
      policyTermYears: map['policyTermYears'] as int?,
      planName: map['planName'] as String?,
      planUin: map['planUin'] as String?,
      sumAssuredPaise: map['sumAssuredPaise'] as int?,
      // Earlier test builds stored a single "maturityAmountPaise".
      maturityGuaranteedPaise:
          (map['maturityGuaranteedPaise'] ?? map['maturityAmountPaise'])
              as int?,
      maturityType: maturityType == null
          ? null
          : MaturityType.values.byName(maturityType),
      maturityAt4Paise: map['maturityAt4Paise'] as int?,
      maturityAt8Paise: map['maturityAt8Paise'] as int?,
      pensionAmountPaise: map['pensionAmountPaise'] as int?,
      pensionFrequency: mode('pensionFrequency'),
      pensionStartDate: date('pensionStartDate'),
      bonusAccruedPaise: map['bonusAccruedPaise'] as int?,
      loanPaise: map['loanPaise'] as int?,
      surrenderValuePaise: map['surrenderValuePaise'] as int?,
      valuesAsOn: date('valuesAsOn'),
      paidUpTo: date('paidUpTo'),
      firstUnpaidPremium: date('firstUnpaidPremium'),
      insured: insured == null
          ? null
          : InsuredPerson.fromMap(Map<String, dynamic>.from(insured)),
      nominees: list('nominees', Nominee.fromMap),
      riders: list('riders', Rider.fromMap),
      survivalBenefits: list('survivalBenefits', SurvivalBenefit.fromMap),
      health: health == null
          ? null
          : HealthDetails.fromMap(Map<String, dynamic>.from(health)),
      motor: motor == null
          ? null
          : MotorDetails.fromMap(Map<String, dynamic>.from(motor)),
      history: list('history', PolicyYear.fromMap),
      note: map['note'] as String?,
    );
  }

  /// Reads the type, mapping types used by earlier test builds: "term" is
  /// now a life plan kind, and "travel"/"home" became "other".
  static (PolicyType, String?, String?) _readType(Map<String, dynamic> map) {
    final kindId = map['kindId'] as String?;
    final kindName = map['kindName'] as String?;
    return switch (map['type'] as String) {
      'term' => (PolicyType.life, kindId ?? 'term', kindName ?? 'Term plan'),
      'travel' || 'home' => (PolicyType.other, kindId, kindName),
      final name => (PolicyType.values.byName(name), kindId, kindName),
    };
  }
}
