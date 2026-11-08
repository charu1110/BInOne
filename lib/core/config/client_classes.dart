import 'dart:ui' show Color;

import '../theme/app_colors.dart';

/// A ranking the agent gives a client, e.g. "Super" for their best clients.
class ClientClass {
  const ClientClass({
    required this.id,
    required this.name,
    required this.color,
  });

  /// Stored on the client. Keep in sync with `isValidClient` in
  /// firestore.rules when adding or removing classes.
  final String id;
  final String name;

  /// Badge and filter colour.
  final Color color;
}

/// Highest first.
const clientClasses = [
  ClientClass(id: 'super', name: 'Super', color: AppColors.gold),
  ClientClass(id: 'a', name: 'A', color: AppColors.success),
  ClientClass(id: 'b', name: 'B', color: AppColors.info),
  ClientClass(id: 'c', name: 'C', color: AppColors.neutral),
];

ClientClass? clientClassById(String? id) =>
    clientClasses.where((c) => c.id == id).firstOrNull;
