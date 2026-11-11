import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/name_avatar.dart';
import '../../shared/widgets/section_card.dart';
import '../clients/domain/client.dart';
import '../policies/domain/policy.dart';
import '../policies/presentation/premium_actions.dart';
import 'occasions.dart';

/// Ready-to-send greeting for [occasion] in [language].
String greetingMessage(
  AppLocalizations l10n,
  ReminderLanguage language,
  Occasion occasion,
) {
  final name = occasion.client.name.split(' ').first;
  final hindi = language == ReminderLanguage.hindi;
  final policy = occasion.policy;
  if (policy == null) {
    return hindi ? l10n.greetBirthdayHi(name) : l10n.greetBirthdayEn(name);
  }
  return hindi
      ? l10n.greetAnniversaryHi(
          name,
          policy.insurerName,
          policy.policyNumber,
          occasion.years,
        )
      : l10n.greetAnniversaryEn(
          name,
          policy.insurerName,
          policy.policyNumber,
          occasion.years,
        );
}

/// "This week": birthdays and policy anniversaries, each with a WhatsApp
/// greeting ready to send. Hidden when there are none.
class OccasionsCard extends StatelessWidget {
  const OccasionsCard({
    super.key,
    required this.clients,
    required this.policies,
    required this.today,
  });

  final List<Client> clients;
  final List<Policy> policies;
  final DateTime today;

  Future<void> _greet(BuildContext context, Occasion occasion) async {
    final l10n = AppLocalizations.of(context);
    final language = await pickReminderLanguage(context);
    if (language == null || !context.mounted) return;
    await openWhatsAppMessage(
      context,
      occasion.client.mobile,
      greetingMessage(l10n, language, occasion),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final occasions = upcomingOccasions(clients, policies, today);
    if (occasions.isEmpty) return const SizedBox.shrink();

    return SectionCard(
      title: l10n.occasionsTitle,
      icon: Icons.cake_outlined,
      color: AppColors.family,
      child: Column(
        children: [
          for (final occasion in occasions)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: occasion.policy == null
                  ? NameAvatar(name: occasion.client.name, radius: 18)
                  : CircleAvatar(
                      radius: 18,
                      backgroundColor: Tone.of(
                        context,
                        AppColors.gold,
                      ).container,
                      child: const Icon(Icons.workspace_premium, size: 18),
                    ),
              title: Text(
                occasion.policy == null
                    ? l10n.occasionBirthday(
                        occasion.client.name,
                        occasion.years,
                      )
                    : l10n.occasionAnniversary(
                        occasion.client.name,
                        occasion.years,
                      ),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                [
                  l10n.duesInDays(occasion.date.difference(today).inDays),
                  formatDate(occasion.date),
                  if (occasion.policy case final policy?)
                    l10n.policyTileTitle(
                      policy.insurerName,
                      policy.policyNumber,
                    ),
                ].join(' · '),
              ),
              trailing: IconButton(
                tooltip: l10n.occasionGreet,
                icon: const Icon(Icons.chat, color: AppColors.whatsapp),
                onPressed: () => _greet(context, occasion),
              ),
            ),
        ],
      ),
    );
  }
}
