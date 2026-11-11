import 'dart:async';

import 'package:binone/features/followups/follow_up.dart';
import 'package:binone/features/followups/follow_ups_repository.dart';

/// In-memory stand-in for Firestore so widget tests run offline.
class FakeFollowUpsRepository implements FollowUpsRepository {
  FakeFollowUpsRepository([List<FollowUp> initial = const []])
    : followUps = [...initial];

  final List<FollowUp> followUps;
  final _changes = StreamController<List<FollowUp>>.broadcast();
  int _nextId = 1;

  @override
  Stream<List<FollowUp>> watchFollowUps() async* {
    yield List.of(followUps);
    yield* _changes.stream;
  }

  @override
  Future<void> save(FollowUp followUp) async {
    final saved = followUp.id == null
        ? followUp.copyWith(id: 'follow-${_nextId++}')
        : followUp;
    final index = followUps.indexWhere((f) => f.id == saved.id);
    index == -1 ? followUps.add(saved) : followUps[index] = saved;
    _changes.add(List.of(followUps));
  }

  @override
  Future<void> delete(String followUpId) async {
    followUps.removeWhere((f) => f.id == followUpId);
    _changes.add(List.of(followUps));
  }
}
