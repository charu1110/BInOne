import 'package:binone/features/backup/excel_files.dart';
import 'package:binone/features/backup/import_rules.dart';
import 'package:binone/features/policies/domain/policy.dart';
import 'package:binone/l10n/app_localizations.dart';
import 'package:excel/excel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/sample_data.dart';

final _today = DateTime.utc(2026, 11, 11);
final _header = [for (final c in ImportColumn.values) c.header];

/// A row in template order; only the given columns filled.
List<Object?> _row(Map<ImportColumn, Object?> values) => [
  for (final column in ImportColumn.values) values[column],
];

Map<ImportColumn, Object?> _life({
  String name = 'Asha Verma',
  Object? mobile = '9876500001',
  String number = '111222333',
  String company = 'LIC',
}) => {
  ImportColumn.clientName: name,
  ImportColumn.mobile: mobile,
  ImportColumn.dateOfBirth: '15-08-1980',
  ImportColumn.gender: 'F',
  ImportColumn.company: company,
  ImportColumn.policyNumber: number,
  ImportColumn.type: 'Life',
  ImportColumn.startDate: '10-04-2020',
  ImportColumn.premium: '25,000',
  ImportColumn.mode: 'Yearly',
  ImportColumn.term: 16,
  ImportColumn.cover: 500000,
};

ImportPlan _plan(
  List<List<Object?>> rows, {
  List<Policy> policies = const [],
  PolicySource fallback = const PolicySource.online(),
}) => planImport(
  rows,
  existingClients: [sampleClient('c9', 'Ravi Test', mobile: '+919876500009')],
  existingPolicies: policies,
  codes: const [licCode, hdfcCode],
  fallbackSource: fallback,
  today: _today,
);

void main() {
  test('reads a good row into a client and a policy', () {
    final plan = _plan([_header, _row(_life())]);

    expect(plan.canImport, isTrue);
    expect(plan.issues, isEmpty);
    final client = plan.newClients.single;
    expect(client.mobile, '+919876500001');
    expect(client.dateOfBirth, DateTime.utc(1980, 8, 15));
    final policy = plan.policies.single;
    expect(policy.clientId, 'new:0');
    expect(policy.insurerId, 'lic');
    expect(policy.premiumPaise, 2500000);
    expect(policy.sumAssuredPaise, 50000000);
    expect(policy.policyTermYears, 16);
    // Empty "paid up to" = up to date with the latest due.
    expect(policy.paidUpTo, DateTime.utc(2026, 4, 10));
    // The agent's only LIC code is used.
    expect(policy.source.codeId, licCode.id);
  });

  test('one client for several rows; existing clients are reused', () {
    final plan = _plan([
      _header,
      _row(_life(number: '1')),
      _row(_life(number: '2')),
      _row(_life(name: 'Ravi Test', mobile: '98765 00009', number: '3')),
    ]);
    expect(plan.newClients, hasLength(1));
    expect(plan.policies.map((p) => p.clientId), ['new:0', 'new:0', 'c9']);
  });

  test('motor and health rows get their details', () {
    final plan = _plan([
      _header,
      _row({
        ..._life(company: 'HDFC Ergo', number: 'M1'),
        ImportColumn.type: 'Motor',
        ImportColumn.vehicleNumber: 'pb 10 ab 1234',
      }),
      _row({
        ..._life(company: 'Niva Bupa', number: 'H1'),
        ImportColumn.type: 'health',
      }),
    ]);
    final motor = plan.policies.first;
    expect(motor.type, PolicyType.motor);
    expect(motor.motor!.registrationNumber, 'PB10AB1234');
    expect(motor.sumAssuredPaise, isNull);
    expect(plan.policies.last.health, isNotNull);
    // No code for HDFC Ergo / Niva Bupa: the chosen fallback.
    expect(motor.source.kind, SourceKind.online);
  });

  test('a typed code wins over the company match', () {
    final plan = _plan([
      _header,
      _row({..._life(), ImportColumn.codeNumber: 'p999'}),
    ]);
    expect(plan.policies.single.source.codeId, hdfcCode.id);
  });

  test('bad rows are skipped with the reason; blank rows ignored', () {
    final plan = _plan(
      [
        _header,
        _row({..._life(), ImportColumn.mobile: '12345'}),
        _row({..._life(number: '9'), ImportColumn.startDate: '31-02-2020'}),
        _row({..._life(number: '8'), ImportColumn.type: 'Travel'}),
        _row({..._life(number: '7'), ImportColumn.mode: 'Weekly'}),
        _row({..._life(number: 'DUP')}),
        _row({}),
        _row(_life(number: 'OK')),
      ],
      policies: [samplePolicy(policyNumber: 'DUP')],
    );
    expect(
      {for (final i in plan.issues) i.rowNumber: i.problem},
      {
        2: RowProblem.badMobile,
        3: RowProblem.badStartDate,
        4: RowProblem.badType,
        5: RowProblem.badMode,
        6: RowProblem.duplicateNumber,
      },
    );
    expect(plan.policies.single.policyNumber, 'OK');
  });

  test('missing required columns are reported', () {
    final plan = _plan([
      ['Client name *', 'Mobile *'],
      ['Asha', '9876500001'],
    ]);
    expect(plan.canImport, isFalse);
    expect(plan.missingColumns, contains(ImportColumn.policyNumber));
  });

  test('dates and amounts as Excel sends them', () {
    expect(readDate(DateTime(1980, 8, 15)), DateTime.utc(1980, 8, 15));
    expect(readDate('15/08/1980'), DateTime.utc(1980, 8, 15));
    expect(readDate('15.08.1980'), DateTime.utc(1980, 8, 15));
    expect(readRupees(25000), 2500000);
    expect(readRupees(4962.7), 496270);
    expect(readRupees('₹ 1,00,000'), 10000000);
    expect(readRupees('abc'), isNull);
  });

  test('company names match the list loosely', () {
    expect(matchInsurer('hdfc life').id, 'hdfc-life');
    expect(matchInsurer('Star Health').id, 'star-health');
    expect(matchInsurer('Unknown Mutual'), (
      id: 'other',
      name: 'Unknown Mutual',
    ));
  });

  group('Excel files', () {
    final l10n = lookupAppLocalizations(const Locale('en'));

    test('the template reads back with every column found', () {
      final rows = readExcelRows(buildImportTemplate(l10n));
      expect(rows.first, _header);
      final plan = _plan(rows);
      expect(plan.missingColumns, isEmpty);
      expect(plan.policies, isEmpty);
    });

    test('a filled sheet imports, with numbers and dates as cells', () {
      final excel = Excel.createExcel();
      excel.rename(excel.getDefaultSheet()!, importSheetName);
      final sheet = excel[importSheetName];
      sheet.appendRow([for (final h in _header) TextCellValue(h)]);
      sheet.appendRow([
        for (final column in ImportColumn.values)
          switch (_life()[column]) {
            null => null,
            final int n => IntCellValue(n),
            final value => TextCellValue('$value'),
          },
      ]);
      final plan = _plan(readExcelRows(excel.encode()!));
      expect(plan.policies.single.premiumPaise, 2500000);
      expect(plan.policies.single.sumAssuredPaise, 50000000);
    });

    test('the export has a sheet per kind of record', () {
      final bytes = buildExport(
        l10n,
        clients: [sampleClient('c1', 'Ravi Test')],
        policies: [samplePolicy()],
        payments: const [],
        claims: const [],
        codes: const [licCode],
        today: _today,
      );
      final excel = Excel.decodeBytes(bytes);
      expect(
        excel.tables.keys,
        containsAll(['Clients', 'Policies', 'Payments', 'Claims']),
      );
      expect(excel.tables['Policies']!.rows, hasLength(2));
    });
  });
}
