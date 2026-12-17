import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/widgets/success_snackbar.dart';
import 'share_report.dart';
import '../../core/theme/app_icons.dart';

/// Shows a PDF's pages; tests replace it, since drawing pages needs the
/// phone's PDF renderer.
final reportPagesProvider = Provider<Widget Function(Uint8List bytes)>(
  (ref) =>
      (bytes) => PdfPreview(
        build: (_) async => bytes,
        allowPrinting: false,
        allowSharing: false,
        canChangePageFormat: false,
        canChangeOrientation: false,
        canDebug: false,
        useActions: false,
      ),
);

/// Saves a file where the agent chooses (e.g. Downloads); false if they
/// cancel. Tests replace it.
typedef FileSaver = Future<bool> Function(Uint8List bytes, String fileName);

final fileSaverProvider = Provider<FileSaver>(
  (ref) =>
      (bytes, fileName) async =>
          await FilePicker.saveFile(
            fileName: fileName,
            bytes: bytes,
            mimeType: 'application/pdf',
          ) !=
          null,
);

/// A finished report: read it first, then send it (WhatsApp, email…) or
/// save it on the phone.
class ReportViewerScreen extends ConsumerWidget {
  const ReportViewerScreen({
    super.key,
    required this.bytes,
    required this.fileName,
    required this.title,
  });

  final Uint8List bytes;
  final String fileName;
  final String title;

  Future<void> _send(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = AppLocalizations.of(context).reportFailed;
    try {
      await ref.read(fileSharerProvider)(bytes, fileName, text: title);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
  }

  Future<void> _save(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    try {
      if (await ref.read(fileSaverProvider)(bytes, fileName)) {
        showSuccess(messenger, l10n.reportSaved);
      }
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.reportSaveFailed)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ref.watch(reportPagesProvider)(bytes),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _save(context, ref),
                  icon: const Icon(AppIcons.downloadOutlined),
                  label: Text(l10n.reportSave),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _send(context, ref),
                  icon: const Icon(AppIcons.shareOutlined),
                  label: Text(l10n.reportSend),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
