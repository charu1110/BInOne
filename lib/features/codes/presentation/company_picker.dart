import 'package:flutter/material.dart';

import '../../../core/config/insurers.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/theme/app_icons.dart';

typedef CompanyChoice = ({String id, String name});

/// Opens a searchable list of insurers. If the company isn't listed, the agent
/// can use the name they typed. Returns null if dismissed.
Future<CompanyChoice?> showCompanyPicker(BuildContext context) {
  return showModalBottomSheet<CompanyChoice>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => const _CompanyPicker(),
  );
}

class _CompanyPicker extends StatefulWidget {
  const _CompanyPicker();

  @override
  State<_CompanyPicker> createState() => _CompanyPickerState();
}

class _CompanyPickerState extends State<_CompanyPicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final query = _query.trim();
    final lowerQuery = query.toLowerCase();
    final matches = insurers
        .where((insurer) => insurer.name.toLowerCase().contains(lowerQuery))
        .toList();
    final exactMatch = matches.any(
      (insurer) => insurer.name.toLowerCase() == lowerQuery,
    );

    return Padding(
      // Keeps the search field above the keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              autofocus: true,
              decoration: InputDecoration(
                labelText: l10n.companyPickerSearch,
                prefixIcon: const Icon(AppIcons.search),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                if (matches.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(l10n.companyPickerNoResults),
                  ),
                for (final insurer in matches)
                  ListTile(
                    title: Text(insurer.name),
                    onTap: () => Navigator.pop<CompanyChoice>(context, (
                      id: insurer.id,
                      name: insurer.name,
                    )),
                  ),
                if (query.isNotEmpty && !exactMatch)
                  ListTile(
                    leading: const Icon(AppIcons.add),
                    title: Text(l10n.companyPickerUseTyped(query)),
                    onTap: () => Navigator.pop<CompanyChoice>(context, (
                      id: otherInsurerId,
                      name: query,
                    )),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
