import 'package:binone/features/clients/domain/client.dart';
import 'package:binone/features/clients/domain/family_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/sample_data.dart';

void main() {
  final head = sampleClient('h', 'Ravi Test');
  final wife = sampleClient(
    'w',
    'Asha Test',
    familyHeadId: 'h',
    relation: FamilyRelation.spouse,
  );
  final son = sampleClient(
    's',
    'Karan Test',
    familyHeadId: 'h',
    relation: FamilyRelation.son,
  );
  final loner = sampleClient('l', 'Mohan Sample');
  final all = [head, wife, son, loner];

  test('familyOf finds the same family from the head or a member', () {
    for (final person in [head, wife, son]) {
      final family = familyOf(person, all)!;
      expect(family.head.id, 'h');
      expect(
        [for (final m in family.members) m.name],
        ['Asha Test', 'Karan Test'],
      );
    }
  });

  test('a client with no members is not in a family', () {
    expect(familyOf(loner, all), isNull);
  });

  test('only clients outside any family can join', () {
    expect([for (final c in clientsFreeToJoin(all, 'h')) c.id], ['l']);
    expect(clientsFreeToJoin(all, 'l'), isEmpty);
  });

  test('new members join the head, even when added from a member', () {
    expect(headIdForNewMember(son), 'h');
    expect(headIdForNewMember(head), 'h');
    expect(headIdForNewMember(loner), 'l');
  });

  test('makeHead moves everyone under the new head', () {
    final changed = makeHead(familyOf(head, all)!, son);
    final byId = {for (final c in changed) c.id: c};

    expect(byId['s']!.familyHeadId, isNull);
    expect(byId['h']!.familyHeadId, 's');
    expect(byId['w']!.familyHeadId, 's');
    // Old relations described the link to the old head, so they're cleared.
    expect(byId['w']!.relation, isNull);

    final updated = [...changed, loner];
    expect(familyOf(loner, updated), isNull);
    expect(familyOf(byId['h']!, updated)!.head.id, 's');
  });

  test('leaving a family clears the relation too', () {
    final left = wife.withFamily(headId: null);
    expect(left.familyHeadId, isNull);
    expect(left.relation, isNull);
  });

  test('a head with members cannot be deleted; members can', () {
    expect(canDeleteClient(head, all), isFalse);
    expect(canDeleteClient(wife, all), isTrue);
    expect(canDeleteClient(loner, all), isTrue);
  });
}
