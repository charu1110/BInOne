/// Catches files the app would share, instead of opening the share sheet.
class FakeFileSharer {
  final shared = <({List<int> bytes, String fileName})>[];

  Future<void> call(List<int> bytes, String fileName, {String? text}) async =>
      shared.add((bytes: bytes, fileName: fileName));
}

/// Catches files the app would save on the phone.
class FakeFileSaver {
  final saved = <String>[];

  Future<bool> save(List<int> bytes, String fileName) async {
    saved.add(fileName);
    return true;
  }
}
