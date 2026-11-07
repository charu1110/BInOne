import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/widgets/empty_state.dart';

class DuesScreen extends StatelessWidget {
  const DuesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navDues)),
      body: EmptyState(
        icon: Icons.event_outlined,
        title: l10n.duesEmptyTitle,
        message: l10n.duesEmptyMessage,
      ),
    );
  }
}
