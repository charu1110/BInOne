import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../core/theme/app_icons.dart';

typedef PickerChoice = ({String id, String name});

/// A searchable bottom-sheet list. Returns the chosen item, or null if
/// dismissed.
///
/// [typedId]: when set, a "Use "…"" row lets the agent pick what they typed
/// (returned with this id). [action]: an extra row at the top, e.g. "Add new
/// client", returned as `(id: action.id, name: '')`.
Future<PickerChoice?> showSearchPicker(
  BuildContext context, {
  required String searchHint,
  required List<PickerChoice> items,
  String? typedId,
  ({String id, String label, IconData icon})? action,
}) {
  return showModalBottomSheet<PickerChoice>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => _SearchPicker(
      searchHint: searchHint,
      items: items,
      typedId: typedId,
      action: action,
    ),
  );
}

class _SearchPicker extends StatefulWidget {
  const _SearchPicker({
    required this.searchHint,
    required this.items,
    this.typedId,
    this.action,
  });

  final String searchHint;
  final List<PickerChoice> items;
  final String? typedId;
  final ({String id, String label, IconData icon})? action;

  @override
  State<_SearchPicker> createState() => _SearchPickerState();
}

class _SearchPickerState extends State<_SearchPicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final query = _query.trim();
    final lower = query.toLowerCase();
    final matches = widget.items
        .where((item) => item.name.toLowerCase().contains(lower))
        .toList();
    final exact = matches.any((item) => item.name.toLowerCase() == lower);
    final action = widget.action;

    return Padding(
      // Keeps the search box above the keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              autofocus: action == null,
              decoration: InputDecoration(
                hintText: widget.searchHint,
                prefixIcon: const Icon(AppIcons.search),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                if (action != null)
                  ListTile(
                    leading: Icon(action.icon),
                    title: Text(action.label),
                    onTap: () =>
                        Navigator.pop(context, (id: action.id, name: '')),
                  ),
                if (widget.typedId != null && query.isNotEmpty && !exact)
                  ListTile(
                    leading: const Icon(AppIcons.add),
                    title: Text(l10n.companyPickerUseTyped(query)),
                    onTap: () => Navigator.pop(context, (
                      id: widget.typedId!,
                      name: query,
                    )),
                  ),
                for (final item in matches)
                  ListTile(
                    title: Text(item.name),
                    onTap: () => Navigator.pop(context, item),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
