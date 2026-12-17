import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/auth_providers.dart';
import '../../core/utils/dates.dart';
import '../../core/utils/formatters.dart';
import '../../l10n/app_localizations.dart';
import '../backup/share_file.dart';
import 'agent_profile.dart';
import 'report_doc.dart';
import 'report_pdf.dart';
import 'report_viewer_screen.dart';

/// Saves and shares a finished file; tests replace it to catch the PDF.
typedef FileSharer = Future<void> Function(
  List<int> bytes,
  String fileName, {
  String? text,
});

final fileSharerProvider = Provider<FileSharer>((ref) => shareFile);

/// The agent's lines at the top of every page: name, firm, phone — whatever
/// is known.
List<String> agentLinesFor(AgentProfile? profile, String? phone) => [
  ?profile?.name,
  ?profile?.firm,
  if (phone != null) formatMobile(phone),
];

/// Makes the PDF on the phone and opens it, to read first and then send
/// (WhatsApp, email…) or save on the phone. Callers must
/// `ref.watch(profileProvider)` in build so the profile is loaded.
Future<void> openReport(
  BuildContext context,
  WidgetRef ref,
  ReportDoc doc,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context, rootNavigator: true);
  final today = todayInIndia();

  showDialog<void>(
    context: context,
    barrierDismissible: false,
    useRootNavigator: true,
    builder: (context) => AlertDialog(
      content: Row(
        children: [
          const CircularProgressIndicator(),
          const SizedBox(width: 20),
          Expanded(child: Text(l10n.reportMaking)),
        ],
      ),
    ),
  );
  Uint8List? bytes;
  try {
    bytes = await buildReportPdf(
      doc,
      agentLines: agentLinesFor(
        ref.read(profileProvider).value,
        ref.read(sessionProvider).value?.phoneNumber,
      ),
      generated: today,
      labels: (
        generatedOn: l10n.reportGeneratedOn,
        pageOf: l10n.reportPageOf,
        customerNote: l10n.reportCustomerNote,
      ),
    );
  } catch (_) {
    bytes = null;
  } finally {
    // Close the "making the PDF" pop-up either way.
    navigator.pop();
  }
  if (bytes == null) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.reportFailed)));
    return;
  }
  final pdf = bytes;
  await navigator.push(
    MaterialPageRoute<void>(
      builder: (_) => ReportViewerScreen(
        bytes: pdf,
        fileName: '${doc.fileName}-${formatDate(today)}.pdf',
        title: doc.title,
      ),
    ),
  );
}
