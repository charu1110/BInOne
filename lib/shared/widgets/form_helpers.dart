import 'package:flutter/widgets.dart';

/// Checks every field of the form and, if any is wrong, scrolls to the first
/// one so the agent sees the error even when it's above the Save button.
///
/// Forms using this must keep all fields built (a scrolling Column, not a
/// lazy ListView): fields that aren't built aren't checked at all.
bool validateAndShowFirstError(GlobalKey<FormState> formKey) {
  final invalid = formKey.currentState!.validateGranularly();
  if (invalid.isEmpty) return true;

  Scrollable.ensureVisible(
    invalid.first.context,
    duration: const Duration(milliseconds: 300),
    alignment: 0.1,
  );
  return false;
}
