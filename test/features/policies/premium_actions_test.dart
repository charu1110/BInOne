import 'package:binone/core/utils/contact_links.dart';
import 'package:binone/features/policies/domain/policy_status.dart';
import 'package:binone/features/policies/presentation/premium_actions.dart';
import 'package:binone/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/sample_data.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  final client = sampleClient('c1', 'Ravi Test');
  final policy = samplePolicy(policyNumber: '987654321');
  final due = DateTime.utc(2027, 4, 1);

  String message(PolicyState state, ReminderLanguage language) =>
      reminderMessage(
        l10n,
        language,
        client: client,
        policy: policy,
        state: state,
      );

  test('due reminder in English uses first name, amount and date', () {
    final text = message(
      PolicyState(LiveStatus.inForce, nextDue: due),
      ReminderLanguage.english,
    );
    expect(text, contains('Namaste Ravi ji'));
    expect(text, contains('LIC policy 987654321'));
    expect(text, contains('₹25,000'));
    expect(text, contains('due on 01-04-2027'));
  });

  test('overdue reminder mentions the last day of grace', () {
    final text = message(
      PolicyState(
        LiveStatus.inGrace,
        nextDue: due,
        graceEnd: DateTime.utc(2027, 5, 1),
      ),
      ReminderLanguage.english,
    );
    expect(text, contains('was due on 01-04-2027'));
    expect(text, contains('01-05-2027'));
  });

  test('Hindi reminders', () {
    expect(
      message(
        PolicyState(LiveStatus.inForce, nextDue: due),
        ReminderLanguage.hindi,
      ),
      contains('नमस्ते Ravi जी'),
    );
    expect(
      message(
        PolicyState(LiveStatus.lapsed, nextDue: due),
        ReminderLanguage.hindi,
      ),
      contains('लैप्स'),
    );
  });

  test('WhatsApp link carries the message', () {
    final uri = whatsAppUri('+919876543210', message: 'Hello ji');
    expect(uri.toString(), 'https://wa.me/919876543210?text=Hello+ji');
  });
}
