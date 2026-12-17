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

  test('anyone can be offered: free first, then movable, heads blocked', () {
    final other = sampleClient('o', 'Zara Other');
    final otherKid = sampleClient(
      'k',
      'Ben Other',
      familyHeadId: 'o',
      relation: FamilyRelation.son,
    );
    final everyone = [...all, other, otherKid];

    // For Ravi's family: Mohan is free, Ben can be moved, Zara heads
    // another family; Ravi's own wife and son aren't offered again.
    final options = familyJoinOptions(everyone, 'h');
    expect(
      [for (final o in options) (o.client.id, o.kind)],
      [('l', JoinKind.free), ('k', JoinKind.move), ('o', JoinKind.blocked)],
    );
    expect(options[1].currentHead!.id, 'o');

    // For Mohan (no family yet): Ravi's members can move, Ravi can't.
    expect(
      [for (final o in familyJoinOptions(all, 'l')) (o.client.id, o.kind)],
      [('w', JoinKind.move), ('s', JoinKind.move), ('h', JoinKind.blocked)],
    );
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

  group('nominee from the family', () {
    final asha = sampleClient(
      'w',
      'Asha Test',
      familyHeadId: 'h',
      relation: FamilyRelation.spouse,
      gender: Gender.female,
    );
    final karan = sampleClient(
      's',
      'Karan Test',
      familyHeadId: 'h',
      relation: FamilyRelation.son,
    );
    final priya = sampleClient(
      'd',
      'Priya Test',
      familyHeadId: 'h',
      relation: FamilyRelation.daughter,
      gender: Gender.female,
    );
    final bahu = sampleClient(
      'b',
      'Neha Test',
      familyHeadId: 'h',
      relation: FamilyRelation.daughterInLaw,
      gender: Gender.female,
    );
    final family = [head, asha, karan, priya, bahu, loner];

    test('choices are the rest of the family, head first', () {
      expect(
        [for (final c in familyNomineeChoices(karan, family)) c.id],
        ['h', 'w', 'b', 'd'],
      );
      expect(familyNomineeChoices(loner, family), isEmpty);
    });

    test('the head is insured: relations to the head are used as they are', () {
      expect(relationToInsured(asha, insured: head), FamilyRelation.spouse);
      expect(relationToInsured(priya, insured: head), FamilyRelation.daughter);
    });

    test('the head as nominee of a member', () {
      expect(relationToInsured(head, insured: asha), FamilyRelation.spouse);
      expect(relationToInsured(head, insured: karan), FamilyRelation.father);
    });

    test('two members of one household', () {
      expect(relationToInsured(karan, insured: asha), FamilyRelation.son);
      expect(relationToInsured(asha, insured: karan), FamilyRelation.mother);
      expect(relationToInsured(priya, insured: karan), FamilyRelation.sister);
    });

    test('unclear cases are left for the agent', () {
      // Whose wife is the daughter-in-law? Can't tell.
      expect(relationToInsured(bahu, insured: karan), isNull);
      // No gender recorded: father or mother? Can't tell.
      final unknown = sampleClient('h2', 'Sam Test', gender: null);
      final child = sampleClient(
        'c2',
        'Kid Test',
        familyHeadId: 'h2',
        relation: FamilyRelation.son,
      );
      expect(relationToInsured(unknown, insured: child), isNull);
    });
  });
}
