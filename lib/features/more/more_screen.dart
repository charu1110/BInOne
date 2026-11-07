import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/widgets/empty_state.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navMore)),
      body: EmptyState(
        icon: Icons.more_horiz,
        title: l10n.moreEmptyTitle,
        message: l10n.moreEmptyMessage,
      ),
    );
  }
}
