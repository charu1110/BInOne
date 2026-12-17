import 'package:binone/features/policies/domain/motor_details.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_clients_repository.dart';
import '../../helpers/fake_codes_repository.dart';
import '../../helpers/fake_policies_repository.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/sample_data.dart';
import '../../helpers/widget_actions.dart';

/// Opens the Add policy form for Ravi with the basics of a car policy.
Future<FakeData> _startCarPolicy(WidgetTester tester) async {
  final app = await pumpApp(
    tester,
    codes: FakeCodesRepository([licCode]),
    clients: FakeClientsRepository([sampleClient('c1', 'Ravi Test')]),
    policies: FakePoliciesRepository(),
  );
  await openTab(tester, 'Clients');
  await tapOn(tester, find.text('Ravi Test'));
  await tapOn(tester, find.text('Add policy'));
  await chooseCompany(tester, 'LIC', label: 'Company *');
  await enterField(tester, 'Policy number *', 'MO 5501');
  await tapOn(tester, find.widgetWithText(ChoiceChip, 'Motor'));
  await enterField(tester, 'Registration number', 'pb 10 ab 1234');
  await enterField(tester, 'Start date (DOC) *', '11122025');
  await enterField(tester, 'Premium per instalment (₹) *', '10,594');
  return app;
}

void main() {
  testWidgets('adds a car policy with its parts, IDV, NCB and add-ons', (
    tester,
  ) async {
    final app = await _startCarPolicy(tester);

    // Third-party, owner-driver and own damage start switched on; one tap
    // fills an expiry a year after the start.
    await tapOn(tester, find.text('1 year').first);
    await tapOn(tester, find.text('1 year').last);
    await enterField(tester, 'IDV — insured value (₹, optional)', '5,20,000');
    await tapOn(tester, find.widgetWithText(ChoiceChip, '25%'));
    expect(find.text('Next year if no claim: 35%'), findsOneWidget);
    await tapOn(tester, find.widgetWithText(FilterChip, 'Zero depreciation'));

    await tapOn(tester, find.text('Save'));
    await tapOn(tester, find.text('LIC · Agent · TEST123'));

    final motor = app.policies.policies.single.motor!;
    expect(motor.registrationNumber, 'PB10AB1234');
    expect(motor.vehicleType, VehicleType.car);
    expect(motor.parts.keys, {
      MotorPart.thirdParty,
      MotorPart.ownerDriverPa,
      MotorPart.ownDamage,
    });
    expect(
      motor.parts[MotorPart.thirdParty]!.expiry,
      DateTime.utc(2026, 12, 10),
    );
    expect(
      motor.parts[MotorPart.ownDamage]!.expiry,
      DateTime.utc(2026, 12, 10),
    );
    expect(motor.idvPaise, 52000000);
    expect(motor.ncbPercent, 25);
    expect(motor.addOnIds, ['zeroDep']);

    // The policy page shows the number plate and the NCB.
    expect(find.text('PB 10 AB 1234'), findsOneWidget);
    await scrollTo(tester, find.text('Next year if no claim: 35%'));
    expect(find.text('Next year if no claim: 35%'), findsOneWidget);
  });

  testWidgets('owner-driver cover is needed with third-party unless exempt', (
    tester,
  ) async {
    final app = await _startCarPolicy(tester);

    await tapOn(tester, find.text('Owner-driver accident cover'));
    await tapOn(tester, find.text('Save'));
    expect(
      find.textContaining('Owner-driver cover is compulsory'),
      findsOneWidget,
    );
    expect(app.policies.policies, isEmpty);

    await tapOn(tester, find.textContaining('already has ₹15 lakh+'));
    await tapOn(tester, find.text('Save'));
    await tapOn(tester, find.text('LIC · Agent · TEST123'));

    final motor = app.policies.policies.single.motor!;
    expect(motor.parts.containsKey(MotorPart.ownerDriverPa), isFalse);
    expect(motor.ownerPaExempt, isTrue);
  });

  testWidgets('a wrong vehicle number is caught', (tester) async {
    final app = await _startCarPolicy(tester);
    await enterField(tester, 'Registration number', '12345');
    await tapOn(tester, find.text('Save'));
    expect(find.textContaining('Check the number'), findsOneWidget);
    expect(app.policies.policies, isEmpty);
  });
}
