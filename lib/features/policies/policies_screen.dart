import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/widgets/empty_state.dart';

class PoliciesScreen extends StatelessWidget {
  const PoliciesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navPolicies)),
      body: EmptyState(
        icon: Icons.description_outlined,
        title: l10n.policiesEmptyTitle,
        message: l10n.policiesEmptyMessage,
      ),
    );
  }
}
