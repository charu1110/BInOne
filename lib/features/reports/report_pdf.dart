import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/utils/formatters.dart';
import 'report_doc.dart';

/// Matches AppColors.brand.
const _brand = PdfColor.fromInt(0xFF1E4FA3);
const _grey = PdfColor.fromInt(0xFF607D8B);
const _stripe = PdfColor.fromInt(0xFFF1F4F9);
const _line = PdfColor.fromInt(0xFFCFD8DC);

/// Long books run to hundreds of pages; the pdf package stops at 20 unless
/// told otherwise.
const _maxPages = 2000;

/// The built-in PDF font (Helvetica) has no ₹ sign and no Indian scripts:
/// rupees print as "Rs." and other unsupported characters as "?". Hindi
/// reports will need a bundled font.
String pdfSafe(String text) {
  final buffer = StringBuffer();
  for (final rune in text.replaceAll('₹', 'Rs. ').runes) {
    final ok =
        rune == 0x0A ||
        (rune >= 0x20 && rune <= 0x7E) ||
        (rune >= 0xA0 && rune <= 0xFF) ||
        const {
          0x2013,
          0x2014,
          0x2018,
          0x2019,
          0x201C,
          0x201D,
          0x2022,
        }.contains(rune);
    buffer.write(
      ok
          ? String.fromCharCode(rune)
          : rune == 0x2248
          ? '~'
          : '?',
    );
  }
  return buffer.toString();
}

/// Words the PDF needs that live in the app's strings.
typedef ReportLabels = ({
  String generatedOn,
  String Function(int page, int total) pageOf,
  String customerNote,
});

/// A4 pages: "BInOne" and the agent's details at the top of every page,
/// title and key facts, then the tables (split across pages as needed),
/// and "page x of y" at the bottom.
Future<Uint8List> buildReportPdf(
  ReportDoc doc, {
  required List<String> agentLines,
  required DateTime generated,
  required ReportLabels labels,
}) {
  final pdf = pw.Document(title: pdfSafe(doc.title), author: 'BInOne');
  final small = const pw.TextStyle(fontSize: 8, color: _grey);

  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(28, 24, 28, 24),
      maxPages: _maxPages,
      header: (context) => pw.Container(
        margin: const pw.EdgeInsets.only(bottom: 12),
        padding: const pw.EdgeInsets.only(bottom: 6),
        decoration: const pw.BoxDecoration(
          border: pw.Border(bottom: pw.BorderSide(color: _brand, width: 1.5)),
        ),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text(
              'BInOne',
              style: pw.TextStyle(
                fontSize: 18,
                fontWeight: pw.FontWeight.bold,
                color: _brand,
              ),
            ),
            pw.Spacer(),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                for (final (i, line) in agentLines.indexed)
                  pw.Text(
                    pdfSafe(line),
                    style: i == 0
                        ? pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                          )
                        : small,
                  ),
              ],
            ),
          ],
        ),
      ),
      footer: (context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          if (doc.forCustomer)
            pw.Text(pdfSafe(labels.customerNote), style: small),
          pw.Row(
            children: [
              pw.Text(
                pdfSafe('${labels.generatedOn} ${formatDate(generated)}'),
                style: small,
              ),
              pw.Spacer(),
              pw.Text(
                pdfSafe(labels.pageOf(context.pageNumber, context.pagesCount)),
                style: small,
              ),
            ],
          ),
        ],
      ),
      build: (context) => [
        pw.Text(
          pdfSafe(doc.title),
          style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
        ),
        if (doc.subtitle != null)
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 2),
            child: pw.Text(
              pdfSafe(doc.subtitle!),
              style: const pw.TextStyle(fontSize: 10, color: _grey),
            ),
          ),
        pw.SizedBox(height: 12),
        if (doc.facts.isNotEmpty)
          pw.Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final fact in doc.facts) _factBox(fact)],
          ),
        if (doc.isEmpty && doc.emptyMessage != null)
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 16),
            child: pw.Text(pdfSafe(doc.emptyMessage!)),
          ),
        for (final table in doc.tables)
          if (table.rows.isNotEmpty) ..._table(table),
      ],
    ),
  );
  return pdf.save();
}

pw.Widget _factBox(ReportFact fact) => pw.Container(
  width: 124,
  padding: const pw.EdgeInsets.all(8),
  decoration: pw.BoxDecoration(
    color: _stripe,
    borderRadius: pw.BorderRadius.circular(6),
  ),
  child: pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text(
        pdfSafe(fact.label),
        style: const pw.TextStyle(fontSize: 8, color: _grey),
      ),
      pw.SizedBox(height: 2),
      pw.Text(
        pdfSafe(fact.value),
        style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
      ),
    ],
  ),
);

List<pw.Widget> _table(ReportTable table) {
  final columns = table.headers.length;
  final widths = {
    for (var i = 0; i < columns; i++)
      i: pw.FlexColumnWidth((table.flex?[i] ?? 1).toDouble()),
  };
  final alignments = {
    for (final i in table.rightAligned) i: pw.Alignment.topRight,
  };
  return [
    pw.SizedBox(height: 16),
    if (table.title != null)
      pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 6),
        child: pw.Text(
          pdfSafe(table.title!),
          style: pw.TextStyle(
            fontSize: 12,
            fontWeight: pw.FontWeight.bold,
            color: _brand,
          ),
        ),
      ),
    pw.TableHelper.fromTextArray(
      headers: [for (final h in table.headers) pdfSafe(h)],
      data: [
        for (final row in table.rows) [for (final cell in row) pdfSafe(cell)],
      ],
      columnWidths: widths,
      cellAlignments: alignments,
      headerAlignments: alignments,
      headerAlignment: pw.Alignment.centerLeft,
      headerStyle: pw.TextStyle(
        fontSize: 8.5,
        fontWeight: pw.FontWeight.bold,
        color: PdfColors.white,
      ),
      headerDecoration: const pw.BoxDecoration(color: _brand),
      cellStyle: const pw.TextStyle(fontSize: 8.5),
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 3),
      oddRowDecoration: const pw.BoxDecoration(color: _stripe),
      border: const pw.TableBorder(
        bottom: pw.BorderSide(color: _line, width: 0.5),
        horizontalInside: pw.BorderSide(color: _line, width: 0.5),
      ),
    ),
    if (table.totals != null)
      pw.Table(
        columnWidths: widths,
        border: const pw.TableBorder(
          top: pw.BorderSide(color: _brand, width: 1),
        ),
        children: [
          pw.TableRow(
            children: [
              for (final (i, cell) in table.totals!.indexed)
                pw.Container(
                  alignment: alignments[i] ?? pw.Alignment.topLeft,
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 4,
                  ),
                  child: pw.Text(
                    pdfSafe(cell),
                    style: pw.TextStyle(
                      fontSize: 9,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
  ];
}
