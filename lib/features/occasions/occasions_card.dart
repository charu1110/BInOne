import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../policies/presentation/premium_actions.dart';
import 'occasions.dart';

/// Ready-to-send greeting for [occasion] in [language].
String greetingMessage(
  AppLocalizations l10n,
  ReminderLanguage language,
  Occasion occasion,
) {
  String first(String name) => name.trim().split(' ').first;
  final hindi = language == ReminderLanguage.hindi;
  final holder = first(occasion.client.name);
  return switch (occasion.kind) {
    // A family member without their own number: wish them through the
    // policyholder.
    OccasionKind.birthday when occasion.personName != null =>
      hindi
          ? l10n.greetFamilyBirthdayHi(holder, first(occasion.personName!))
          : l10n.greetFamilyBirthdayEn(holder, first(occasion.personName!)),
    OccasionKind.birthday =>
      hindi ? l10n.greetBirthdayHi(holder) : l10n.greetBirthdayEn(holder),
    OccasionKind.wedding =>
      hindi ? l10n.greetWeddingHi(holder) : l10n.greetWeddingEn(holder),
  };
}

/// Asks English or Hindi, then opens WhatsApp with the greeting typed in.
Future<void> sendGreeting(BuildContext context, Occasion occasion) async {
  final l10n = AppLocalizations.of(context);
  final language = await pickReminderLanguage(context);
  if (language == null || !context.mounted) return;
  await openWhatsAppMessage(
    context,
    occasion.client.mobile,
    greetingMessage(l10n, language, occasion),
  );
}
