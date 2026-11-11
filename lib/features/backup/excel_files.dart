import 'package:excel/excel.dart';

import '../../core/utils/formatters.dart';
import '../../core/utils/money.dart';
import '../../l10n/app_localizations.dart';
import '../clients/domain/client.dart';
import '../clients/domain/client_rules.dart';
import '../clients/presentation/client_labels.dart';
import '../codes/domain/agency_code.dart';
import '../policies/domain/claim.dart';
import '../policies/domain/motor_rules.dart';
import '../policies/domain/policy.dart';
import '../policies/domain/policy_status.dart';
import '../policies/domain/premium_payment.dart';
import '../policies/presentation/policy_labels.dart';
import '../policies/presentation/status_style.dart';
import 'import_rules.dart';

// Reading and writing .xlsx files: the import template, reading a filled
// template back, and the "Export my data" workbook.

/// The import sheet's name in the template.
const importSheetName = 'Policies';

/// Plain Dart values for each cell of the import sheet (or the first sheet
/// if there's none with that name): text, numbers and dates.
List<List<Object?>> readExcelRows(List<int> bytes) {
  final excel = Excel.decodeBytes(bytes);
  final sheet =
      excel.tables[importSheetName] ??
      (excel.tables.isEmpty ? null : excel.tables.values.first);
  if (sheet == null) return const [];
  return [
    for (final row in sheet.rows) [for (final cell in row) _plain(cell?.value)],
  ];
}

Object? _plain(CellValue? value) => switch (value) {
  null => null,
  IntCellValue(:final value) => value,
  DoubleCellValue(:final value) => value,
  DateCellValue(:final year, :final month, :final day) => DateTime.utc(
    year,
    month,
    day,
  ),
  DateTimeCellValue(:final year, :final month, :final day) => DateTime.utc(
    year,
    month,
    day,
  ),
  BoolCellValue(:final value) => value,
  _ => value.toString(),
};

CellValue? _cell(Object? value) => switch (value) {
  null => null,
  int() => IntCellValue(value),
  double() => DoubleCellValue(value),
  _ => TextCellValue('$value'),
};

/// Renames the default sheet to [first] and fills [sheets] in order.
List<int> _workbook(String first, Map<String, List<List<Object?>>> sheets) {
  final excel = Excel.createExcel();
  final defaultSheet = excel.getDefaultSheet() ?? 'Sheet1';
  excel.rename(defaultSheet, first);
  excel.setDefaultSheet(first);
  for (final MapEntry(key: name, value: rows) in sheets.entries) {
    final sheet = excel[name];
    for (final row in rows) {
      sheet.appendRow([for (final value in row) _cell(value)]);
    }
  }
  return excel.encode()!;
}

/// The template to fill: the import sheet with only headers, an example
/// sheet and instructions.
List<int> buildImportTemplate(AppLocalizations l10n) {
  final header = [for (final column in ImportColumn.values) column.header];
  return _workbook(importSheetName, {
    importSheetName: [header],
    l10n.importExampleSheet: [
      header,
      [
        'Ravi Kumar',
        '9876543210',
        '15-08-1980',
        'M',
        'LIC',
        '123456789',
        'Life',
        "LIC's Jeevan Labh",
        '10-04-2020',
        25000,
        'Yearly',
        16,
        500000,
        '',
        '',
        '',
        '',
      ],
      [
        'Ravi Kumar',
        '9876543210',
        '15-08-1980',
        'M',
        'HDFC Ergo',
        '2311200001',
        'Motor',
        '',
        '12-12-2025',
        18500,
        'Yearly',
        '',
        '',
        '',
        '',
        'PB10AB1234',
        '',
      ],
    ],
    l10n.importReadMeSheet: [
      for (final line in l10n.importReadMe.split('\n')) [line],
    ],
  });
}

/// Everything the agent has, as readable sheets — their own copy, to keep
/// or open in Excel. PAN and Aadhaar stay masked.
List<int> buildExport(
  AppLocalizations l10n, {
  required List<Client> clients,
  required List<Policy> policies,
  required List<PremiumPayment> payments,
  required List<Claim> claims,
  required List<AgencyCode> codes,
  required DateTime today,
}) {
  String h(String label) => label.replaceAll(' *', '');
  final names = {for (final c in clients) c.id: c.name};
  String date(DateTime? value) => value == null ? '' : formatDate(value);
  String rupees(int? paise) => paise == null ? '' : paiseToInput(paise);
  Client? byId(String? id) => clients.where((c) => c.id == id).firstOrNull;

  return _workbook(l10n.exportClientsSheet, {
    l10n.exportClientsSheet: [
      [
        h(l10n.clientFormName),
        h(l10n.clientFormMobile),
        h(l10n.clientFormDob),
        h(l10n.clientFormGender),
        l10n.exportFamilyHead,
        l10n.exportRelation,
        l10n.clientFormEmail,
        l10n.clientFormCity,
        l10n.clientFormPinCode,
        l10n.clientFormOccupation,
        l10n.clientFormPan,
        l10n.clientFormAadhaar,
        l10n.exportConsent,
      ],
      for (final c in clients)
        [
          c.name,
          formatMobile(c.mobile),
          date(c.dateOfBirth),
          c.gender?.label(l10n) ?? '',
          byId(c.familyHeadId)?.name ?? '',
          c.relation?.label(l10n) ?? '',
          c.email ?? '',
          c.city ?? '',
          c.pinCode ?? '',
          c.occupation ?? '',
          c.pan == null ? '' : maskPan(c.pan!),
          c.aadhaar == null ? '' : maskAadhaar(c.aadhaar!),
          date(c.consentAt),
        ],
    ],
    l10n.exportPoliciesSheet: [
      [
        h(l10n.clientFormName),
        h(l10n.policyFormCompany),
        h(l10n.policyFormNumber),
        h(l10n.policyFormType),
        l10n.exportKind,
        l10n.policyFormPlan,
        l10n.policyFormUin,
        h(l10n.policyFormStartDate),
        h(l10n.policyFormPremium),
        l10n.policyFormMode,
        l10n.policyFormTerm,
        l10n.exportCover,
        l10n.exportStatus,
        l10n.exportNextDue,
        l10n.policyFormSource,
        l10n.motorRegistration,
        l10n.motorNcb,
        l10n.policyFormNote,
      ],
      for (final p in policies)
        () {
          final state = policyState(p, today);
          return [
            names[p.clientId] ?? '',
            p.insurerName,
            p.policyNumber,
            p.type.label(l10n),
            p.kindName ?? '',
            p.planName ?? '',
            p.planUin ?? '',
            date(p.startDate),
            rupees(p.premiumPaise),
            p.paymentMode?.label(l10n) ?? l10n.payTypeSingle,
            p.policyTermYears?.toString() ?? '',
            rupees(p.motor?.idvPaise ?? p.sumAssuredPaise),
            state.status.label(l10n),
            date(state.nextDue),
            p.source.label(l10n, codes),
            switch (p.motor?.registrationNumber) {
              final plate? => formatRegistration(plate),
              null => '',
            },
            p.motor?.ncbPercent == null ? '' : '${p.motor!.ncbPercent}%',
            p.note ?? '',
          ];
        }(),
    ],
    l10n.exportPaymentsSheet: [
      [
        h(l10n.clientFormName),
        h(l10n.policyFormNumber),
        l10n.exportDueDate,
        l10n.markPaidOn,
        l10n.markPaidAmount,
        l10n.markPaidMethod,
        l10n.markPaidReceipt,
      ],
      for (final pay in payments)
        [
          names[pay.clientId] ?? '',
          policies
                  .where((p) => p.id == pay.policyId)
                  .firstOrNull
                  ?.policyNumber ??
              '',
          date(pay.dueDate),
          date(pay.paidOn),
          rupees(pay.amountPaise),
          pay.method.label(l10n),
          pay.receiptNumber ?? '',
        ],
    ],
    l10n.claimsTitle: [
      [
        h(l10n.clientFormName),
        h(l10n.policyFormNumber),
        l10n.claimDate,
        l10n.claimStatus,
        l10n.claimFor,
        l10n.claimPlace,
        l10n.claimClaimed,
        l10n.claimSettledAmount,
      ],
      for (final claim in claims)
        [
          names[claim.clientId] ?? '',
          policies
                  .where((p) => p.id == claim.policyId)
                  .firstOrNull
                  ?.policyNumber ??
              '',
          date(claim.date),
          claim.status.label(l10n),
          claim.claimFor ?? '',
          claim.place ?? '',
          rupees(claim.claimedPaise),
          rupees(claim.settledPaise),
        ],
    ],
  });
}
