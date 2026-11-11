import 'package:binone/app.dart';
import 'package:binone/core/auth/auth_providers.dart';
import 'package:binone/features/clients/data/clients_repository.dart';
import 'package:binone/features/codes/data/codes_repository.dart';
import 'package:binone/features/followups/follow_ups_repository.dart';
import 'package:binone/features/reminders/reminder_scheduler.dart';
import 'package:binone/features/policies/data/policies_repository.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_auth_repository.dart';
import 'fake_clients_repository.dart';
import 'fake_codes_repository.dart';
import 'fake_follow_ups_repository.dart';
import 'fake_policies_repository.dart';

typedef FakeData = ({
  FakeCodesRepository codes,
  FakeClientsRepository clients,
  FakePoliciesRepository policies,
});

/// Starts the whole app with fake data sources instead of Firebase.
Future<FakeData> pumpApp(
  WidgetTester tester, {
  FakeCodesRepository? codes,
  FakeClientsRepository? clients,
  FakePoliciesRepository? policies,
  FakeAuthRepository? auth,
  FakeFollowUpsRepository? followUps,
}) async {
  // A real phone-sized screen (Galaxy A34: 1080×2400 px at 2.625x) so long
  // forms lay out the way they do on a device.
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);

  final fakes = (
    codes: codes ?? FakeCodesRepository(),
    clients: clients ?? FakeClientsRepository(),
    policies: policies ?? FakePoliciesRepository(),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        // Signed in unless a test passes a signed-out fake.
        authRepositoryProvider.overrideWithValue(auth ?? FakeAuthRepository()),
        codesRepositoryProvider.overrideWith((ref) => fakes.codes),
        clientsRepositoryProvider.overrideWith((ref) => fakes.clients),
        policiesRepositoryProvider.overrideWith((ref) => fakes.policies),
        reminderSchedulerProvider.overrideWithValue(
          const NoReminderScheduler(),
        ),
        followUpsRepositoryProvider.overrideWith(
          (ref) => followUps ?? FakeFollowUpsRepository(),
        ),
      ],
      child: const BinOneApp(),
    ),
  );
  await tester.pumpAndSettle();
  return fakes;
}
