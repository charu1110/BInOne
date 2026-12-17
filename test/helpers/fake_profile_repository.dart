import 'dart:async';

import 'package:binone/features/reports/agent_profile.dart';

/// In-memory stand-in for the agent's report profile.
class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository([this.profile = const AgentProfile()]);

  AgentProfile profile;
  final _changes = StreamController<AgentProfile>.broadcast();

  @override
  Stream<AgentProfile> watchProfile() async* {
    yield profile;
    yield* _changes.stream;
  }

  @override
  Future<void> save(AgentProfile profile) async {
    this.profile = profile;
    _changes.add(profile);
  }
}
