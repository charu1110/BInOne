import 'package:binone/features/more/account_deletion.dart';

/// Records a deletion instead of touching Firebase.
class FakeAccountDeleter implements AccountDeleter {
  bool deleted = false;

  /// Set to make the next deletion fail this way.
  DeletionProblem? fails;

  @override
  Future<void> deleteEverything() async {
    if (fails case final problem?) throw DeletionFailure(problem);
    deleted = true;
  }
}
