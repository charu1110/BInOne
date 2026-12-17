import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/scan_config.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/dates.dart';
import '../../core/utils/formatters.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/name_avatar.dart';
import '../../shared/widgets/search_picker.dart';
import '../../shared/widgets/section_card.dart';
import '../clients/data/clients_repository.dart';
import '../clients/domain/client.dart';
import '../policies/data/policies_repository.dart';
import '../policies/domain/policy.dart';
import 'document_picker.dart';
import 'scan_rules.dart';
import 'scan_service.dart';
import 'scan_update_step.dart';
import '../../core/theme/app_icons.dart';

/// Reads a policy document (PDF or photos of the pages) and opens the policy
/// form filled from it. Nothing is saved until the agent saves that form.
/// With [policyId] it updates that policy instead (e.g. money-backs from a
/// benefit illustration), applying only the changes the agent ticks.
class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({super.key, this.policyId, this.clientId});

  final String? policyId;

  /// Opened from a client's page: the read policy goes straight to their
  /// form.
  final String? clientId;

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen> {
  Uint8List? _pdf;
  final List<Uint8List> _photos = [];
  bool _consent = false;
  bool _reading = false;
  ScanProblem? _problem;

  /// What was read; kept while the agent picks the client, so going back
  /// from the form doesn't need (and pay for) another read.
  Map<String, dynamic>? _fields;

  bool get _hasDocument => _pdf != null || _photos.isNotEmpty;

  DocumentPicker get _picker => ref.read(documentPickerProvider);

  Future<void> _choosePdf() async {
    final pdf = await _picker.pickPdf();
    if (pdf == null) return;
    setState(() {
      _pdf = pdf;
      _photos.clear();
      _problem = null;
    });
  }

  Future<void> _takePhoto() async {
    final photo = await _picker.takePhoto();
    if (photo == null) return;
    setState(() {
      _pdf = null;
      _photos.add(photo);
      _problem = null;
    });
  }

  Future<void> _pickPhotos() async {
    final photos = await _picker.pickPhotos(
      limit: scanMaxPhotos - _photos.length,
    );
    if (photos.isEmpty) return;
    setState(() {
      _pdf = null;
      _photos.addAll(photos.take(scanMaxPhotos - _photos.length));
      _problem = null;
    });
  }

  Future<void> _read() async {
    setState(() {
      _reading = true;
      _problem = null;
    });
    try {
      final ScanDocument document = _pdf != null
          ? (bytes: _pdf!, mediaType: 'application/pdf')
          : _photos.length == 1
          ? (bytes: _photos.single, mediaType: 'image/jpeg')
          : (bytes: await photosToPdf(_photos), mediaType: 'application/pdf');
      final fields = await ref.read(scanServiceProvider).read(document);
      if (!mounted) return;
      setState(() => _fields = fields);
      // From a client's page there's nothing to ask: open their form.
      if (widget.policyId == null && widget.clientId != null) {
        await _openForm(widget.clientId!);
      }
    } on ScanFailure catch (failure) {
      if (mounted) setState(() => _problem = failure.problem);
    } catch (_) {
      if (mounted) setState(() => _problem = ScanProblem.failed);
    } finally {
      if (mounted) setState(() => _reading = false);
    }
  }

  void _startOver() => setState(() {
    _fields = null;
    _pdf = null;
    _photos.clear();
    _consent = false;
    _problem = null;
  });

  Future<void> _openForm(String clientId) async {
    final clients = ref.read(clientsProvider).value ?? const [];
    final draft = buildScanDraft(
      _fields!,
      clientId: clientId,
      clients: clients,
      today: todayInIndia(),
    );
    await context.push(AppRoutes.policyAdd(clientId), extra: draft);
  }

  Future<void> _newClient(ScanSummary summary) async {
    final id = await context.push<String>(
      AppRoutes.clientNewForResult,
      extra: summary.proposer,
    );
    if (id != null && mounted) await _openForm(id);
  }

  Future<void> _otherClient(List<Client> clients) async {
    final l10n = AppLocalizations.of(context);
    final sorted = [...clients]
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    final choice = await showSearchPicker(
      context,
      searchHint: l10n.quickAddWhoseClient,
      items: [for (final c in sorted) (id: c.id!, name: c.name)],
    );
    if (choice != null && mounted) await _openForm(choice.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Watched so the client list is ready when the result is shown.
    final clients = ref.watch(clientsProvider).value ?? const <Client>[];
    final policy = (ref.watch(policiesProvider).value ?? const <Policy>[])
        .where((p) => p.id == widget.policyId)
        .firstOrNull;
    final fields = _fields;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.policyId == null ? l10n.scanTitle : l10n.scanUpdateTitle,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: switch (fields) {
          null => _chooseStep(context),
          final fields when widget.policyId != null && policy != null => [
            ScanUpdateStep(
              policy: policy,
              fields: fields,
              onScanAgain: _startOver,
            ),
          ],
          final fields => _resultStep(context, summarizeScan(fields), clients),
        },
      ),
    );
  }

  List<Widget> _chooseStep(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final canAddPhotos = _photos.length < scanMaxPhotos && !_reading;
    return [
      Text(
        widget.policyId == null ? l10n.scanIntro : l10n.scanUpdateIntro,
        style: theme.textTheme.bodyMedium,
      ),
      const SizedBox(height: 8),
      Card(
        color: Tone.of(context, AppColors.warning).container,
        child: ListTile(
          leading: Icon(
            AppIcons.privacyTipOutlined,
            color: Tone.of(context, AppColors.warning).onContainer,
          ),
          title: Text(
            l10n.scanOnlyPolicyDocs,
            style: TextStyle(
              color: Tone.of(context, AppColors.warning).onContainer,
            ),
          ),
        ),
      ),
      const SizedBox(height: 12),
      SectionCard(
        title: l10n.scanDocumentTitle,
        icon: AppIcons.descriptionOutlined,
        color: AppColors.info,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: canAddPhotos ? _takePhoto : null,
                  icon: const Icon(AppIcons.photoCameraOutlined),
                  label: Text(
                    _photos.isEmpty ? l10n.scanTakePhoto : l10n.scanAddPage,
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: canAddPhotos ? _pickPhotos : null,
                  icon: const Icon(AppIcons.photoLibraryOutlined),
                  label: Text(l10n.scanFromGallery),
                ),
                OutlinedButton.icon(
                  onPressed: _reading ? null : _choosePdf,
                  icon: const Icon(AppIcons.pictureAsPdfOutlined),
                  label: Text(l10n.scanChoosePdf),
                ),
              ],
            ),
            if (_pdf != null)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  AppIcons.pictureAsPdf,
                  color: AppColors.danger,
                ),
                title: Text(l10n.scanPdfChosen),
                subtitle: Text(_size(_pdf!.length)),
                trailing: IconButton(
                  tooltip: l10n.actionRemove,
                  onPressed: _reading
                      ? null
                      : () => setState(() => _pdf = null),
                  icon: const Icon(AppIcons.close),
                ),
              ),
            if (_photos.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                l10n.scanPages(_photos.length),
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 112,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _photos.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, i) => _PageThumb(
                    photo: _photos[i],
                    page: i + 1,
                    onRemove: _reading
                        ? null
                        : () => setState(() => _photos.removeAt(i)),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      CheckboxListTile(
        value: _consent,
        onChanged: _reading ? null : (v) => setState(() => _consent = v!),
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: EdgeInsets.zero,
        title: Text(l10n.scanConsent),
      ),
      if (_problem case final problem?)
        Card(
          color: Tone.of(context, AppColors.danger).container,
          child: ListTile(
            leading: Icon(
              AppIcons.errorOutline,
              color: Tone.of(context, AppColors.danger).onContainer,
            ),
            title: Text(
              _problemText(l10n, problem),
              style: TextStyle(
                color: Tone.of(context, AppColors.danger).onContainer,
              ),
            ),
          ),
        ),
      const SizedBox(height: 8),
      if (_reading) ...[
        const LinearProgressIndicator(),
        const SizedBox(height: 8),
        Text(l10n.scanReading, textAlign: TextAlign.center),
      ] else
        FilledButton.icon(
          onPressed: _hasDocument && _consent ? _read : null,
          icon: const Icon(AppIcons.autoAwesome),
          label: Text(l10n.scanRead),
        ),
    ];
  }

  List<Widget> _resultStep(
    BuildContext context,
    ScanSummary summary,
    List<Client> clients,
  ) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    if (summary.isEmpty) {
      return [
        SectionCard(
          title: l10n.scanNothingTitle,
          icon: AppIcons.searchOff,
          color: AppColors.warning,
          child: Text(l10n.scanNothingHelp),
        ),
        FilledButton(onPressed: _startOver, child: Text(l10n.scanAgain)),
      ];
    }
    final proposer = summary.proposer;
    final matches = likelyClients(proposer, clients);
    final facts = [
      (l10n.scanFactCompany, summary.insurerName),
      (l10n.scanFactPlan, summary.planName),
      (l10n.scanFactNumber, summary.policyNumber),
      (l10n.scanFactProposer, proposer.name),
      (
        l10n.clientFormDob,
        proposer.dateOfBirth == null ? null : formatDate(proposer.dateOfBirth!),
      ),
      (
        l10n.clientFormMobile,
        proposer.mobile == null ? null : formatMobile(proposer.mobile!),
      ),
    ];

    return [
      SectionCard(
        title: l10n.scanFoundTitle,
        icon: AppIcons.factCheckOutlined,
        color: AppColors.success,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (label, value) in facts)
              if (value != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 120,
                        child: Text(label, style: theme.textTheme.bodySmall),
                      ),
                      Expanded(
                        child: Text(
                          value,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
            if (summary.warnings.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(l10n.scanReaderNotes, style: theme.textTheme.labelLarge),
              for (final warning in summary.warnings)
                Text('• $warning', style: theme.textTheme.bodySmall),
            ],
          ],
        ),
      ),
      SectionCard(
        title: l10n.scanWhoseTitle,
        icon: AppIcons.personSearchOutlined,
        color: AppColors.people,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final client in matches)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: NameAvatar(name: client.name),
                title: Text(client.name),
                subtitle: Text(
                  '${formatMobile(client.mobile)} · ${formatDate(client.dateOfBirth)}',
                ),
                trailing: const Icon(AppIcons.chevronRight),
                onTap: () => _openForm(client.id!),
              ),
            if (proposer.name != null)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(AppIcons.personAddAlt),
                title: Text(l10n.scanAddAsClient(proposer.name!)),
                onTap: () => _newClient(summary),
              ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(AppIcons.search),
              title: Text(l10n.scanOtherClient),
              onTap: () => _otherClient(clients),
            ),
          ],
        ),
      ),
      TextButton.icon(
        onPressed: _startOver,
        icon: const Icon(AppIcons.refresh),
        label: Text(l10n.scanAgain),
      ),
    ];
  }

  static String _size(int bytes) => bytes < 1024 * 1024
      ? '${(bytes / 1024).ceil()} KB'
      : '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';

  static String _problemText(AppLocalizations l10n, ScanProblem problem) =>
      switch (problem) {
        ScanProblem.notSetUp => l10n.scanProblemNotSetUp,
        ScanProblem.signInNeeded => l10n.scanProblemSignIn,
        ScanProblem.notAllowed => l10n.scanProblemNotAllowed,
        ScanProblem.tooLarge => l10n.scanProblemTooLarge,
        ScanProblem.dailyLimit => l10n.scanProblemDailyLimit,
        ScanProblem.notReadable => l10n.scanProblemNotReadable,
        ScanProblem.noConnection => l10n.scanProblemNoConnection,
        ScanProblem.failed => l10n.scanProblemFailed,
      };
}

class _PageThumb extends StatelessWidget {
  const _PageThumb({required this.photo, required this.page, this.onRemove});

  final Uint8List photo;
  final int page;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.memory(photo, width: 84, height: 112, fit: BoxFit.cover),
        ),
        Positioned(
          left: 4,
          bottom: 4,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '$page',
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ),
        Positioned(
          right: 0,
          top: 0,
          child: IconButton.filledTonal(
            visualDensity: VisualDensity.compact,
            tooltip: l10n.actionRemove,
            onPressed: onRemove,
            icon: const Icon(AppIcons.close, size: 16),
          ),
        ),
      ],
    );
  }
}
