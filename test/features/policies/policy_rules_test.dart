import 'package:binone/features/clients/domain/client.dart';
import 'package:binone/features/policies/domain/plan_kinds.dart';
import 'package:binone/features/policies/domain/policy.dart';
import 'package:binone/features/policies/domain/policy_rules.dart';
import 'package:binone/features/policies/domain/policy_type_fields.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/sample_data.dart';

void main() {
  group('addMonths', () {
    test('keeps the day of the month', () {
      expect(
        addMonths(DateTime.utc(2026, 1, 15), 1),
        DateTime.utc(2026, 2, 15),
      );
      expect(
        addMonths(DateTime.utc(2026, 11, 15), 3),
        DateTime.utc(2027, 2, 15),
      );
    });

    test('uses the last day when the month is shorter', () {
      expect(
        addMonths(DateTime.utc(2026, 1, 31), 1),
        DateTime.utc(2026, 2, 28),
      );
      expect(
        addMonths(DateTime.utc(2024, 1, 31), 1),
        DateTime.utc(2024, 2, 29),
      );
    });

    test('29 Feb plus a year is 28 Feb', () {
      expect(addYears(DateTime.utc(2024, 2, 29), 1), DateTime.utc(2025, 2, 28));
    });
  });

  group('survivalBenefitsByPattern', () {
    test('every 5 years, 15% of sum assured, before maturity', () {
      final payouts = survivalBenefitsByPattern(
        startDate: DateTime.utc(2020, 4, 1),
        termYears: 20,
        firstAfterYears: 5,
        everyYears: 5,
        percentOfSumAssured: 15,
        sumAssuredPaise: 100000000, // ₹10,00,000
      );
      expect(
        [for (final p in payouts) p.date],
        [
          DateTime.utc(2025, 4, 1),
          DateTime.utc(2030, 4, 1),
          DateTime.utc(2035, 4, 1),
        ],
      );
      // 15% of ₹10,00,000 = ₹1,50,000.
      expect(payouts.every((p) => p.amountPaise == 15000000), isTrue);
    });

    test('a different first payout year, then yearly', () {
      final payouts = survivalBenefitsByPattern(
        startDate: DateTime.utc(2020, 1, 15),
        termYears: 25,
        firstAfterYears: 20,
        everyYears: 1,
        percentOfSumAssured: 5,
        sumAssuredPaise: 50000000,
      );
      expect(payouts, hasLength(5)); // years 20, 21, 22, 23, 24
      expect(payouts.first.date, DateTime.utc(2040, 1, 15));
      expect(payouts.first.amountPaise, 2500000);
    });

    test('nothing for an invalid pattern', () {
      expect(
        survivalBenefitsByPattern(
          startDate: DateTime.utc(2020),
          termYears: 20,
          firstAfterYears: 0,
          everyYears: 5,
          percentOfSumAssured: 10,
          sumAssuredPaise: 100,
        ),
        isEmpty,
      );
    });
  });

  test('clientIdsWithSource and countPoliciesUsingCode', () {
    final policies = [
      samplePolicy(id: 'a', clientId: 'c1'),
      samplePolicy(
        id: 'b',
        clientId: 'c2',
        insured: const InsuredPerson.client('c3'),
        source: const PolicySource.online(platform: 'PolicyBazaar'),
      ),
    ];
    expect(clientIdsWithSource(policies, codeId: 'code-lic'), {'c1'});
    expect(clientIdsWithSource(policies, kind: SourceKind.online), {
      'c2',
      'c3',
    });
    expect(countPoliciesUsingCode(policies, 'code-lic'), 1);
    expect(distinctSources(policies), hasLength(2));
  });

  test('isDuplicatePolicyNumber: same company and number', () {
    final existing = [samplePolicy(id: 'p1', policyNumber: '123456789')];
    expect(
      isDuplicatePolicyNumber(
        existing: existing,
        insurerName: 'lic',
        policyNumber: '123 456 789',
      ),
      isTrue,
    );
    expect(
      isDuplicatePolicyNumber(
        existing: existing,
        insurerName: 'HDFC Life',
        policyNumber: '123456789',
      ),
      isFalse,
    );
    expect(
      isDuplicatePolicyNumber(
        existing: existing,
        insurerName: 'LIC',
        policyNumber: '123456789',
        editingId: 'p1',
      ),
      isFalse,
    );
  });

  group('fields by type and plan kind', () {
    test('term plans have riders but no maturity or payouts', () {
      final fields = fieldsFor(PolicyType.life, 'term');
      expect(fields.riders, isTrue);
      expect(fields.maturity, isFalse);
      expect(fields.survivalBenefits, isFalse);
    });

    test('pension plans ask for the pension', () {
      expect(fieldsFor(PolicyType.life, 'pension').pension, isTrue);
      expect(fieldsFor(PolicyType.life, 'savings').pension, isFalse);
    });

    test('health has sum insured, no riders, no pay type', () {
      final fields = fieldsFor(PolicyType.health, 'familyFloater');
      expect(fields.cover, CoverKind.sumInsured);
      expect(fields.riders, isFalse);
      expect(fields.payType, isFalse);
    });

    test('a typed-in life kind gets the full savings fields', () {
      expect(fieldsFor(PolicyType.life, customKindId).maturity, isTrue);
    });
  });

  test('older "term" / "travel" policies read as life-term / other', () {
    final map = samplePolicy(kindId: null).toMap();
    final asTerm = Policy.fromMap('x', {...map, 'type': 'term'});
    expect(asTerm.type, PolicyType.life);
    expect(asTerm.kindId, 'term');
    expect(
      Policy.fromMap('x', {...map, 'type': 'travel'}).type,
      PolicyType.other,
    );
  });

  test('older single maturity amount reads as guaranteed', () {
    final map = samplePolicy().toMap()..['maturityAmountPaise'] = 500;
    expect(Policy.fromMap('x', map).maturityGuaranteedPaise, 500);
  });

  test('maturityDate is start plus term', () {
    expect(
      maturityDate(
        samplePolicy(startDate: DateTime.utc(2010, 4, 1), policyTermYears: 21),
      ),
      DateTime.utc(2031, 4, 1),
    );
    expect(maturityDate(samplePolicy(policyTermYears: null)), isNull);
  });

  test('premiumPayingYears by pay type', () {
    expect(premiumPayingYears(samplePolicy(policyTermYears: 20)), 20);
    expect(
      premiumPayingYears(
        samplePolicy(
          payType: PremiumPayType.limited,
          premiumPayingTermYears: 12,
          policyTermYears: 20,
        ),
      ),
      12,
    );
    expect(premiumPayingYears(samplePolicy(payType: PremiumPayType.single)), 0);
  });

  group('nominees', () {
    const wife = Nominee(name: 'Asha Test', sharePercent: 60);
    const son = Nominee(name: 'Karan Test', sharePercent: 40);

    test('shares must add up to 100', () {
      expect(nomineeSharesAreValid([wife, son]), isTrue);
      expect(nomineeSharesAreValid([wife]), isFalse);
      expect(nomineeSharesAreValid(const []), isTrue);
      expect(remainingSharePercent([wife]), 40);
    });

    test('a nominee under 18 is a minor', () {
      final today = DateTime.utc(2026, 11, 7);
      expect(isMinor(DateTime.utc(2010, 1, 1), today), isTrue);
      expect(isMinor(DateTime.utc(2008, 11, 7), today), isFalse);
      expect(isMinor(null, today), isFalse);
    });
  });

  group('searchPolicies', () {
    final policies = [
      samplePolicy(id: 'p1', clientId: 'c1', policyNumber: '111'),
      samplePolicy(
        id: 'p2',
        clientId: 'c2',
        policyNumber: '222',
        type: PolicyType.health,
        insurerName: 'Niva Bupa',
      ),
    ];
    final names = {'c1': 'Ravi Test', 'c2': 'Asha Test'};

    List<String?> ids(List<Policy> result) => [for (final p in result) p.id];

    test('sorts by proposer name', () {
      expect(ids(searchPolicies(policies, clientNames: names)), ['p2', 'p1']);
    });

    test('matches client name, number or company', () {
      expect(ids(searchPolicies(policies, clientNames: names, query: 'ravi')), [
        'p1',
      ]);
      expect(ids(searchPolicies(policies, clientNames: names, query: '222')), [
        'p2',
      ]);
      expect(ids(searchPolicies(policies, clientNames: names, query: 'niva')), [
        'p2',
      ]);
    });

    test('filters by type', () {
      expect(
        ids(
          searchPolicies(policies, clientNames: names, type: PolicyType.health),
        ),
        ['p2'],
      );
    });
  });

  test('policiesOfClient includes policies where they are the insured', () {
    final policies = [
      samplePolicy(id: 'own', clientId: 'c1'),
      samplePolicy(
        id: 'paid-by-father',
        clientId: 'c2',
        insured: const InsuredPerson.client('c1'),
      ),
      samplePolicy(id: 'other', clientId: 'c2'),
    ];
    expect(
      [for (final p in policiesOfClient(policies, 'c1')) p.id],
      ['own', 'paid-by-father'],
    );
  });

  test('Policy round-trips through Firestore fields', () {
    final policy = samplePolicy(
      id: 'p1',
      payType: PremiumPayType.limited,
      premiumPayingTermYears: 12,
      sumAssuredPaise: 50000000,
      maturityGuaranteedPaise: 90000000,
      insured: InsuredPerson.other(
        name: 'Karan Test',
        dateOfBirth: DateTime.utc(2012, 5, 1),
        relation: FamilyRelation.son,
      ),
      nominees: [
        Nominee(
          name: 'Asha Test',
          sharePercent: 100,
          relation: FamilyRelation.spouse,
          dateOfBirth: DateTime.utc(1985, 2, 2),
        ),
      ],
      riders: const [Rider(name: 'Accident benefit', coverPaise: 50000000)],
      survivalBenefits: [
        SurvivalBenefit(date: DateTime.utc(2030, 4, 1), amountPaise: 10000000),
      ],
      source: const PolicySource.otherAgent(
        agentName: 'Mohan Sample',
        agentPhone: '+919811111111',
      ),
    );

    final copy = Policy.fromMap('p1', policy.toMap());

    expect(copy.toMap(), policy.toMap());
  });

  group('limitedPayTermProblem', () {
    test('paying for fewer years than the term is fine', () {
      expect(
        limitedPayTermProblem(payingYears: 12, policyTermYears: 16),
        isNull,
      );
      expect(
        limitedPayTermProblem(payingYears: 20, policyTermYears: 21),
        isNull,
      );
    });

    test('paying for every year of the term is regular pay', () {
      expect(
        limitedPayTermProblem(payingYears: 16, policyTermYears: 16),
        PayTermProblem.sameAsTerm,
      );
    });

    test('paying longer than the term is impossible', () {
      expect(
        limitedPayTermProblem(payingYears: 17, policyTermYears: 16),
        PayTermProblem.longerThanTerm,
      );
    });

    test('nothing to say while the term is unknown', () {
      expect(
        limitedPayTermProblem(payingYears: 10, policyTermYears: null),
        isNull,
      );
    });
  });
}
