import 'package:binone/app.dart';
import 'package:binone/features/clients/data/clients_repository.dart';
import 'package:binone/features/codes/data/codes_repository.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_clients_repository.dart';
import 'fake_codes_repository.dart';

/// Starts the whole app with fake data sources instead of Firebase.
Future<({FakeCodesRepository codes, FakeClientsRepository clients})> pumpApp(
  WidgetTester tester, {
  FakeCodesRepository? codes,
  FakeClientsRepository? clients,
}) async {
  // A real phone-sized screen (Galaxy A34: 1080×2400 px at 2.625x) so long
  // forms lay out the way they do on a device.
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);

  final fakes = (
    codes: codes ?? FakeCodesRepository(),
    clients: clients ?? FakeClientsRepository(),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        codesRepositoryProvider.overrideWith((ref) => fakes.codes),
        clientsRepositoryProvider.overrideWith((ref) => fakes.clients),
      ],
      child: const BinOneApp(),
    ),
  );
  await tester.pumpAndSettle();
  return fakes;
}
