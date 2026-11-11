import '../../core/config/insurers.dart';
import '../../core/utils/dates.dart';
import '../../core/utils/money.dart';
import '../clients/domain/client.dart';
import '../clients/domain/client_rules.dart';
import '../codes/domain/agency_code.dart';
import '../codes/domain/code_rules.dart';
import '../policies/domain/health_details.dart';
import '../policies/domain/motor_details.dart';
import '../policies/domain/motor_rules.dart';
import '../policies/domain/policy.dart';
import '../policies/domain/policy_rules.dart';
import '../policies/domain/policy_status.dart';

// Importing an agent's existing book from the BInOne Excel template: one
// row per policy, with the client's details repeated on each row. Clients
// are matched by mobile + name so a family's rows don't create duplicates.

/// Template columns, in order. Headers are matched loosely (case and
/// spaces ignored), so a re-typed header still works.
enum ImportColumn {
  clientName('Client name *'),
  mobile('Mobile *'),
  dateOfBirth('Date of birth * (DD-MM-YYYY)'),
  gender('Gender (M / F / O)'),
  company('Company *'),
  policyNumber('Policy number *'),
  type('Type * (Life / Health / Motor / Other)'),
  planName('Plan name'),
  startDate('Start date * (DD-MM-YYYY)'),
  premium('Premium * (₹)'),
  mode('Mode (Yearly / Half-yearly / Quarterly / Monthly / Single)'),
  term('Term (years)'),
  cover('Sum assured / insured (₹)'),
  paidUpTo('Premiums paid up to (DD-MM-YYYY)'),
  codeNumber('Sold under code'),
  vehicleNumber('Vehicle number'),
  note('Note');

  const ImportColumn(this.header);

  final String header;
}

/// Why a row can't be imported.
enum RowProblem {
  missingName,
  badMobile,
  badDateOfBirth,
  missingCompany,
  missingNumber,
  badType,
  badStartDate,
  badPremium,
  badMode,
  badTerm,
  badCover,
  badPaidUpTo,
  badVehicleNumber,
  duplicateNumber,
}

class RowIssue {
  const RowIssue(this.rowNumber, this.problem);

  /// As shown in Excel (the header is row 1).
  final int rowNumber;
  final RowProblem problem;
}

/// What the import would add.
class ImportPlan {
  const ImportPlan({
    required this.newClients,
    required this.policies,
    required this.issues,
    required this.missingColumns,
  });

  /// Clients that don't exist yet (ids are filled in when saved).
  final List<Client> newClients;

  /// Policies; [Policy.clientId] is an existing client's id, or
  /// `new:<index>` pointing into [newClients].
  final List<Policy> policies;
  final List<RowIssue> issues;
  final List<ImportColumn> missingColumns;

  bool get canImport => missingColumns.isEmpty && policies.isNotEmpty;
}

const newClientPrefix = 'new:';

String _key(String header) =>
    header.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

/// The header without its hints: "Premium * (₹)" → "premium".
String _base(String header) => _key(header.split(RegExp(r' \*| \(')).first);

/// Column positions found in [header]. Exact headers are matched first
/// (so "Premiums paid up to" is never taken for "Premium"); then a header
/// that starts with a column's name, if no other column claimed it.
Map<ImportColumn, int> _columns(List<Object?> header) {
  final keys = [for (final cell in header) _key('${cell ?? ''}')];
  final found = <ImportColumn, int>{};
  for (final column in ImportColumn.values) {
    final index = keys.indexWhere(
      (k) =>
          k.isNotEmpty &&
          (k == _key(column.header) || k == _base(column.header)),
    );
    if (index >= 0) found[column] = index;
  }
  for (final column in ImportColumn.values) {
    if (found.containsKey(column)) continue;
    for (var index = 0; index < keys.length; index++) {
      if (found.containsValue(index) || keys[index].isEmpty) continue;
      if (keys[index].startsWith(_base(column.header))) {
        found[column] = index;
        break;
      }
    }
  }
  return found;
}

const _required = [
  ImportColumn.clientName,
  ImportColumn.mobile,
  ImportColumn.dateOfBirth,
  ImportColumn.company,
  ImportColumn.policyNumber,
  ImportColumn.type,
  ImportColumn.startDate,
  ImportColumn.premium,
];

/// A date typed as DD-MM-YYYY (or with / or .), or a real Excel date.
DateTime? readDate(Object? cell) {
  if (cell is DateTime) return DateTime.utc(cell.year, cell.month, cell.day);
  final text = '${cell ?? ''}'.trim().replaceAll(RegExp(r'[/.]'), '-');
  return parseIndianDate(text);
}

/// Rupees as a number or text ("25,000", "₹ 1,00,000.50").
int? readRupees(Object? cell) {
  if (cell is int) return cell * 100;
  // Excel keeps numbers as decimals; go through text so money never
  // passes through floating-point arithmetic.
  if (cell is double) return parseRupeesToPaise(cell.toStringAsFixed(2));
  return parseRupeesToPaise('${cell ?? ''}'.replaceAll('₹', '').trim());
}

String _text(Object? cell) {
  if (cell is double && cell == cell.roundToDouble()) {
    return cell.toInt().toString();
  }
  return '${cell ?? ''}'.trim();
}

PolicyType? _type(String text) => switch (text.toLowerCase()) {
  'life' || 'l' || 'term' || 'endowment' || 'ulip' => PolicyType.life,
  'health' || 'h' || 'mediclaim' => PolicyType.health,
  'motor' || 'm' || 'car' || 'bike' || 'vehicle' => PolicyType.motor,
  'other' || 'o' => PolicyType.other,
  _ => null,
};

/// (pay type, mode) — "Single" means one premium.
(PremiumPayType, PaymentMode?)? _mode(String text) => switch (text
    .toLowerCase()
    .replaceAll(RegExp(r'[^a-z]'), '')) {
  '' ||
  'yearly' ||
  'annual' ||
  'y' => (PremiumPayType.regular, PaymentMode.yearly),
  'halfyearly' ||
  'hly' ||
  'h' => (PremiumPayType.regular, PaymentMode.halfYearly),
  'quarterly' ||
  'qly' ||
  'q' => (PremiumPayType.regular, PaymentMode.quarterly),
  'monthly' || 'mly' || 'm' => (PremiumPayType.regular, PaymentMode.monthly),
  'single' || 'sp' || 's' => (PremiumPayType.single, null),
  _ => null,
};

Gender? _gender(String text) => switch (text.toLowerCase()) {
  'm' || 'male' => Gender.male,
  'f' || 'female' => Gender.female,
  'o' || 'other' => Gender.other,
  _ => null,
};

/// The listed insurer whose name matches [name], or "Other" with the name
/// as typed.
({String id, String name}) matchInsurer(String name) {
  final key = _key(name);
  for (final insurer in insurers) {
    if (_key(insurer.name) == key) return (id: insurer.id, name: insurer.name);
  }
  for (final insurer in insurers) {
    final listed = _key(insurer.name);
    if (key.isNotEmpty && (listed.startsWith(key) || key.startsWith(listed))) {
      return (id: insurer.id, name: insurer.name);
    }
  }
  return (id: otherInsurerId, name: name.trim());
}

/// Who sold a policy: the code typed in the row, else the agent's only code
/// with that company, else [fallback].
PolicySource _source(
  String codeNumber,
  String insurerId,
  List<AgencyCode> codes,
  PolicySource fallback,
) {
  final typed = normalizeCodeNumber(codeNumber);
  if (typed.isNotEmpty) {
    for (final code in codes) {
      if (code.codeNumber == typed) return PolicySource.myCode(code.id!);
    }
  }
  final sameCompany = codes.where((c) => c.insurerId == insurerId).toList();
  if (sameCompany.length == 1) {
    return PolicySource.myCode(sameCompany.single.id!);
  }
  return fallback;
}

/// Works out what importing [rows] (header first) would add, given the
/// agent's existing records. Nothing is saved here.
ImportPlan planImport(
  List<List<Object?>> rows, {
  required List<Client> existingClients,
  required List<Policy> existingPolicies,
  required List<AgencyCode> codes,
  required PolicySource fallbackSource,
  required DateTime today,
}) {
  if (rows.isEmpty) {
    return const ImportPlan(
      newClients: [],
      policies: [],
      issues: [],
      missingColumns: _required,
    );
  }
  final columns = _columns(rows.first);
  final missing = [
    for (final column in _required)
      if (!columns.containsKey(column)) column,
  ];
  if (missing.isNotEmpty) {
    return ImportPlan(
      newClients: const [],
      policies: const [],
      issues: const [],
      missingColumns: missing,
    );
  }

  final newClients = <Client>[];
  final policies = <Policy>[];
  final issues = <RowIssue>[];
  // Client ids by "mobile|name", for existing and new clients alike.
  final clientIds = {
    for (final c in existingClients)
      '${c.mobile}|${c.name.toLowerCase()}': c.id!,
  };

  for (var i = 1; i < rows.length; i++) {
    final row = rows[i];
    final rowNumber = i + 1;
    Object? cell(ImportColumn column) {
      final index = columns[column];
      return index == null || index >= row.length ? null : row[index];
    }

    String text(ImportColumn column) => _text(cell(column));

    // Blank lines (common at the end of a sheet) are skipped quietly.
    if (row.every((c) => _text(c).isEmpty)) continue;

    RowProblem? problem;
    final name = text(ImportColumn.clientName);
    final mobile = normalizeMobile(text(ImportColumn.mobile));
    final dob = readDate(cell(ImportColumn.dateOfBirth));
    final company = text(ImportColumn.company);
    final number = normalizeCodeNumber(text(ImportColumn.policyNumber));
    final type = _type(text(ImportColumn.type));
    final start = readDate(cell(ImportColumn.startDate));
    final premium = readRupees(cell(ImportColumn.premium));
    final mode = _mode(text(ImportColumn.mode));
    final termText = text(ImportColumn.term);
    final term = termText.isEmpty ? null : int.tryParse(termText);
    final coverText = text(ImportColumn.cover);
    final cover = coverText.isEmpty
        ? null
        : readRupees(cell(ImportColumn.cover));
    final paidUpToText = text(ImportColumn.paidUpTo);
    final paidUpTo = paidUpToText.isEmpty
        ? null
        : readDate(cell(ImportColumn.paidUpTo));
    final plate = normalizeRegistration(text(ImportColumn.vehicleNumber));

    if (name.isEmpty) {
      problem = RowProblem.missingName;
    } else if (mobile == null) {
      problem = RowProblem.badMobile;
    } else if (dob == null || dob.isAfter(today)) {
      problem = RowProblem.badDateOfBirth;
    } else if (company.isEmpty) {
      problem = RowProblem.missingCompany;
    } else if (number.isEmpty) {
      problem = RowProblem.missingNumber;
    } else if (type == null) {
      problem = RowProblem.badType;
    } else if (start == null) {
      problem = RowProblem.badStartDate;
    } else if (premium == null) {
      problem = RowProblem.badPremium;
    } else if (mode == null) {
      problem = RowProblem.badMode;
    } else if (termText.isNotEmpty &&
        (term == null || term < 1 || term > 100)) {
      problem = RowProblem.badTerm;
    } else if (coverText.isNotEmpty && cover == null) {
      problem = RowProblem.badCover;
    } else if (paidUpToText.isNotEmpty && paidUpTo == null) {
      problem = RowProblem.badPaidUpTo;
    } else if (plate.isNotEmpty && !isValidRegistration(plate)) {
      problem = RowProblem.badVehicleNumber;
    }
    final insurer = matchInsurer(company);
    if (problem == null &&
        (isDuplicatePolicyNumber(
              existing: existingPolicies,
              insurerName: insurer.name,
              policyNumber: number,
            ) ||
            isDuplicatePolicyNumber(
              existing: policies,
              insurerName: insurer.name,
              policyNumber: number,
            ))) {
      problem = RowProblem.duplicateNumber;
    }
    if (problem != null) {
      issues.add(RowIssue(rowNumber, problem));
      continue;
    }

    final clientKey = '$mobile|${name.toLowerCase()}';
    final clientId = clientIds.putIfAbsent(clientKey, () {
      newClients.add(
        Client(
          name: name,
          mobile: mobile!,
          dateOfBirth: dob!,
          gender: _gender(text(ImportColumn.gender)),
          // The agent confirms consent for imported clients on the import
          // screen; this records when.
          consentAt: today,
        ),
      );
      return '$newClientPrefix${newClients.length - 1}';
    });

    final (payType, paymentMode) = mode!;
    var policy = Policy(
      clientId: clientId,
      insurerId: insurer.id,
      insurerName: insurer.name,
      policyNumber: number,
      type: type!,
      status: PolicyStatus.inForce,
      startDate: start!,
      premiumPaise: premium!,
      payType: payType,
      paymentMode: paymentMode,
      policyTermYears: type == PolicyType.life || type == PolicyType.other
          ? term
          : null,
      planName: text(ImportColumn.planName).isEmpty
          ? null
          : text(ImportColumn.planName),
      sumAssuredPaise: type == PolicyType.motor ? null : cover,
      health: type == PolicyType.health ? const HealthDetails() : null,
      motor: type == PolicyType.motor
          ? MotorDetails(registrationNumber: plate.isEmpty ? null : plate)
          : null,
      source: _source(
        text(ImportColumn.codeNumber),
        insurer.id,
        codes,
        fallbackSource,
      ),
      note: text(ImportColumn.note).isEmpty ? null : text(ImportColumn.note),
    );
    // Like the form: empty "paid up to" means up to date.
    if (paymentMode != null) {
      final paid = paidUpTo ?? latestDueOnOrBefore(policy, today);
      if (paid != null) policy = policy.copyWith(paidUpTo: paid);
    }
    policies.add(policy);
  }

  return ImportPlan(
    newClients: newClients,
    policies: policies,
    issues: issues,
    missingColumns: const [],
  );
}
