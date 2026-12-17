import 'package:binone/features/clients/domain/client_rules.dart';
import 'package:binone/features/demo/demo_data.dart';
import 'package:binone/features/policies/domain/health_rules.dart';
import 'package:binone/features/policies/domain/motor_rules.dart';
import 'package:binone/features/policies/domain/policy.dart';
import 'package:binone/features/policies/domain/policy_rules.dart';
import 'package:binone/features/policies/domain/policy_status.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/widget_actions.dart';

void main() {
  // A normal day, a month end and the day after a leap day, so the date
  // maths holds. (On 29 Feb itself no yearly policy started in a
  // non-leap year falls due — it falls due on 28 Feb — so "today" is empty.)
  for (final today in [
    DateTime.utc(2026, 11, 10),
    DateTime.utc(2027, 1, 31),
    DateTime.utc(2028, 3, 1),
  ]) {
    group('demo data on ${today.toIso8601String().substring(0, 10)}', () {
      final data = buildDemoData(today);
      final clientIds = {for (final c in data.clients) c.id};
      final codeIds = {for (final c in data.codes) c.id};

      test('every record is marked demo', () {
        expect(data.codes.every((c) => isDemoId(c.id)), isTrue);
        expect(data.clients.every((c) => isDemoId(c.id)), isTrue);
        expect(data.policies.every((p) => isDemoId(p.id)), isTrue);
      });

      test('clients are valid and families point to listed heads', () {
        final seen = <String?>{};
        for (final client in data.clients) {
          expect(normalizeMobile(client.mobile), client.mobile);
          expect(client.gender, isNotNull);
          if (client.familyHeadId != null) {
            // Heads are saved before their members.
            expect(seen, contains(client.familyHeadId));
          }
          seen.add(client.id);
        }
      });

      test('policies link to existing clients and codes', () {
        for (final policy in data.policies) {
          expect(clientIds, contains(policy.clientId), reason: policy.id);
          if (policy.source.codeId case final codeId?) {
            expect(codeIds, contains(codeId), reason: policy.id);
          }
          if (policy.insured?.clientId case final id?) {
            expect(clientIds, contains(id));
          }
          for (final member in policy.health?.members ?? const []) {
            if (member.person.clientId case final id?) {
              expect(clientIds, contains(id), reason: policy.id);
            }
          }
        }
      });

      test('claims belong to demo policies', () {
        final policyIds = {for (final p in data.policies) p.id};
        for (final claim in data.claims) {
          expect(policyIds, contains(claim.policyId));
          expect(claim.date.isAfter(today), isFalse);
        }
      });

      test('policy numbers are unique per company', () {
        final keys = {
          for (final p in data.policies) '${p.insurerName}|${p.policyNumber}',
        };
        expect(keys, hasLength(data.policies.length));
      });

      test('policies follow the rules the database checks', () {
        for (final policy in data.policies) {
          final loaded = Policy.fromMap(policy.id!, policy.toMap());
          expect(loaded.toMap(), policy.toMap(), reason: policy.id);
          expect(policy.health == null, policy.type != PolicyType.health);
          expect(policy.motor == null, policy.type != PolicyType.motor);
          final health = policy.health;
          if (health != null) {
            for (final months in [
              health.preExistingWaitingMonths,
              health.specificWaitingMonths,
            ]) {
              expect(months ?? 0, lessThanOrEqualTo(maxWaitingMonths));
            }
          }
          final motor = policy.motor;
          if (motor != null) {
            expect(isValidRegistration(motor.registrationNumber!), isTrue);
            if (motor.ncbPercent case final ncb?) {
              expect(ncbSlabs, contains(ncb));
            }
          }
        }
      });

      test('payments end where each policy is paid up to', () {
        for (final policy in data.policies) {
          final dues = [
            for (final p in data.payments)
              if (p.policyId == policy.id) p.dueDate,
          ];
          if (dues.isEmpty) continue;
          expect(dues, orderedEquals([...dues]..sort()));
          expect(dues.last, policy.paidUpTo, reason: policy.id);
        }
      });

      test('shows every status and fills every Dues section', () {
        final statuses = {
          for (final p in data.policies) policyState(p, today).status,
        };
        expect(
          statuses,
          containsAll([
            LiveStatus.inForce,
            LiveStatus.inGrace,
            LiveStatus.lapsed,
            LiveStatus.matured,
            LiveStatus.paidUp,
          ]),
        );
        final buckets = {
          for (final item in collectDues(data.policies, today)) item.bucket,
        };
        expect(buckets, containsAll(DueBucket.values));
      });

      test('the ported floater has its pre-existing cover running', () {
        final floater = data.policies.firstWhere(
          (p) => p.id == 'demo-p-niva-floater',
        );
        final preExisting = waitingMilestones(floater)
            .firstWhere((m) => m.kind == WaitingKind.preExisting);
        expect(preExisting.isReached(today), isTrue);
        expect(totalHealthCoverPaise(floater), 150000000);
      });

      test('the scooter can still save its NCB', () {
        final scooter = data.policies.firstWhere(
          (p) => p.id == 'demo-p-ergo-scooter',
        );
        final expiry = scooter.motor!.parts.values
            .map((c) => c.expiry!)
            .reduce((a, b) => a.isBefore(b) ? a : b);
        expect(today.isAfter(expiry), isTrue);
        expect(today.isAfter(ncbLastDay(expiry)), isFalse);
        expect(premiumPayingYears(scooter), isNull);
      });
    });
  }

  testWidgets('More → load demo data, then remove it', (tester) async {
    final app = await pumpApp(tester);
    await openTab(tester, 'More');

    await tapOn(tester, find.text('Load demo data'));
    await tapOn(
      tester,
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'Load demo data'),
      ),
    );

    expect(app.clients.clients, isNotEmpty);
    expect(app.policies.policies, hasLength(17));
    expect(app.policies.payments, isNotEmpty);
    expect(app.codes.codes, hasLength(4));
    expect(app.policies.claims, hasLength(2));

    // Wait for the "loaded" message to go; it covers the last row.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tapOn(tester, find.text('Remove demo data'));
    await tapOn(
      tester,
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'Remove demo data'),
      ),
    );
    expect(app.policies.policies, isEmpty);
    expect(app.policies.payments, isEmpty);
    expect(app.policies.claims, isEmpty);
    expect(app.clients.clients, isEmpty);
    expect(app.codes.codes, isEmpty);
  });
}
