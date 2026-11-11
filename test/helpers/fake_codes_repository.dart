import 'dart:async';

import 'package:binone/features/codes/data/codes_repository.dart';
import 'package:binone/features/codes/domain/agency_code.dart';

/// In-memory stand-in for Firestore so widget tests run offline.
class FakeCodesRepository implements CodesRepository {
  FakeCodesRepository([List<AgencyCode> initial = const []])
    : codes = [...initial];

  final List<AgencyCode> codes;
  final _changes = StreamController<List<AgencyCode>>.broadcast();
  int _nextId = 1;

  @override
  Stream<List<AgencyCode>> watchCodes() async* {
    yield List.of(codes);
    yield* _changes.stream;
  }

  @override
  Future<void> save(AgencyCode code) async {
    if (code.id == null) {
      codes.add(code.copyWith(id: 'code-${_nextId++}'));
    } else {
      // Like Firestore's set: creates the code if its id is new.
      final index = codes.indexWhere((c) => c.id == code.id);
      index == -1 ? codes.add(code) : codes[index] = code;
    }
    _changes.add(List.of(codes));
  }

  @override
  Future<void> delete(String codeId) async {
    codes.removeWhere((c) => c.id == codeId);
    _changes.add(List.of(codes));
  }
}
