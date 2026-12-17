import 'package:binone/app.dart';
import 'package:binone/features/access/access_repository.dart';
import 'package:binone/core/auth/auth_providers.dart';
import 'package:binone/features/clients/data/clients_repository.dart';
import 'package:binone/features/codes/data/codes_repository.dart';
import 'package:binone/features/followups/follow_ups_repository.dart';
import 'package:binone/features/lock/device_unlocker.dart';
import 'package:binone/features/more/account_deletion.dart';
import 'package:binone/features/reminders/reminder_scheduler.dart';
import 'package:binone/features/reports/agent_profile.dart';
import 'package:binone/features/reports/report_viewer_screen.dart';
import 'package:binone/features/reports/share_report.dart';
import 'package:binone/features/policies/data/policies_repository.dart';
import 'package:binone/features/scan/document_picker.dart';
import 'package:binone/features/scan/scan_service.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_access_repository.dart';
import 'fake_account_deleter.dart';
import 'fake_auth_repository.dart';
import 'fake_clients_repository.dart';
import 'fake_codes_repository.dart';
import 'fake_file_sharer.dart';
import 'fake_follow_ups_repository.dart';
import 'fake_policies_repository.dart';
import 'fake_profile_repository.dart';
import 'fake_unlocker.dart';
import 'fake_scan.dart';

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
  FakeScanService? scan,
  FakeProfileRepository? profile,
  FakeFileSharer? sharer,
  FakeFileSaver? saver,
  FakeUnlocker? unlocker,
  bool appLockOn = false,
  FakeAccountDeleter? deleter,
  FakeAccessRepository? access,
}) async {
  // This phone's settings (app lock on/off) start empty in every test.
  SharedPreferences.setMockInitialValues({'appLockEnabled': appLockOn});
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
        // Never the real server, camera or file picker in tests.
        scanServiceProvider.overrideWithValue(
          scan ?? FakeScanService(failure: ScanProblem.notSetUp),
        ),
        documentPickerProvider.overrideWithValue(FakeDocumentPicker()),
        profileRepositoryProvider.overrideWith(
          (ref) => profile ?? FakeProfileRepository(),
        ),
        fileSharerProvider.overrideWithValue((sharer ?? FakeFileSharer()).call),
        // Drawing PDF pages and the save dialog need the phone.
        reportPagesProvider.overrideWithValue(
          (bytes) => Text('PDF pages: ${bytes.length} bytes'),
        ),
        fileSaverProvider.overrideWithValue(
          (bytes, fileName) async =>
              (saver ?? FakeFileSaver()).save(bytes, fileName),
        ),
        deviceUnlockerProvider.overrideWithValue(unlocker ?? FakeUnlocker()),
        // Approved unless a test passes its own access fake.
        accessRepositoryProvider.overrideWithValue(
          access ?? FakeAccessRepository(),
        ),
        accountDeleterProvider.overrideWithValue(
          deleter ?? FakeAccountDeleter(),
        ),
      ],
      child: const BinOneApp(),
    ),
  );
  await tester.pumpAndSettle();
  return fakes;
}
