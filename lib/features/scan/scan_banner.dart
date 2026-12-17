import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import 'scan_rules.dart';
import '../../core/theme/app_icons.dart';

/// Top of the policy form when it was filled from a scan: how much was read,
/// what's missing, and a reminder to check everything before saving.
class ScanDraftBanner extends StatelessWidget {
  const ScanDraftBanner({super.key, required this.draft});

  final ScanDraft draft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tone = Tone.of(context, AppColors.info);
    final text = TextStyle(color: tone.onContainer);
    final missing = [
      for (final gap in ScanGap.values)
        if (draft.gaps.contains(gap))
          switch (gap) {
            ScanGap.company => l10n.scanGapCompany,
            ScanGap.number => l10n.scanGapNumber,
            ScanGap.startDate => l10n.scanGapStart,
            ScanGap.premium => l10n.scanGapPremium,
          },
    ];
    final notes = [
      for (final note in draft.notes)
        switch (note.kind) {
          ScanNoteKind.insuredSkipped => l10n.scanNoteInsuredSkipped(
            note.name ?? '',
          ),
          ScanNoteKind.memberSkipped => l10n.scanNoteMemberSkipped(
            note.name ?? '',
          ),
          ScanNoteKind.sharesSplitEqually => l10n.scanNoteSharesSplit,
          ScanNoteKind.payoutsWithoutStart => l10n.scanNotePayoutsNoStart,
        },
      ...draft.warnings,
    ];

    return Card(
      margin: EdgeInsets.zero,
      color: tone.container,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(AppIcons.autoAwesome, color: tone.onContainer, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.scanBannerTitle(draft.filledCount),
                    style: text.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(l10n.scanBannerCheck, style: text),
            if (missing.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                l10n.scanBannerMissing(missing.join(', ')),
                style: text.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
            for (final note in notes)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('• $note', style: text),
              ),
          ],
        ),
      ),
    );
  }
}
