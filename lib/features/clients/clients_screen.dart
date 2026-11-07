import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/widgets/empty_state.dart';

class ClientsScreen extends StatelessWidget {
  const ClientsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navClients)),
      body: EmptyState(
        icon: Icons.people_outline,
        title: l10n.clientsEmptyTitle,
        message: l10n.clientsEmptyMessage,
      ),
    );
  }
}
