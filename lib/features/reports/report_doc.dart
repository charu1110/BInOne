/// A report as plain data — title, key facts, tables — so its content can be
/// tested without drawing a PDF. `report_pdf.dart` turns it into pages.
library;

class ReportFact {
  const ReportFact(this.label, this.value);
  final String label;
  final String value;
}

class ReportTable {
  const ReportTable({
    required this.headers,
    required this.rows,
    this.title,
    this.flex,
    this.rightAligned = const {},
    this.totals,
  });

  final String? title;
  final List<String> headers;
  final List<List<String>> rows;

  /// Relative column widths; equal when null.
  final List<int>? flex;

  /// Columns with amounts, aligned right.
  final Set<int> rightAligned;

  /// A bold last row, e.g. totals.
  final List<String>? totals;
}

class ReportDoc {
  const ReportDoc({
    required this.title,
    required this.fileName,
    required this.forCustomer,
    this.subtitle,
    this.facts = const [],
    this.tables = const [],
    this.emptyMessage,
  });

  final String title;
  final String? subtitle;

  /// Without extension or date, e.g. "Ravi-Kumar-policies".
  final String fileName;

  /// Given to a client: shows only their own data, never agent-only notes.
  final bool forCustomer;
  final List<ReportFact> facts;
  final List<ReportTable> tables;

  /// Shown instead of tables when there is nothing to list.
  final String? emptyMessage;

  bool get isEmpty => tables.every((t) => t.rows.isEmpty);
}
