import 'dart:typed_data';

import 'package:binone/features/scan/document_picker.dart';
import 'package:binone/features/scan/scan_service.dart';

/// Returns [result] (or throws [failure]) instead of calling the server.
class FakeScanService implements ScanService {
  FakeScanService({this.result, this.failure});

  Map<String, dynamic>? result;
  ScanProblem? failure;
  final sent = <ScanDocument>[];

  @override
  Future<Map<String, dynamic>> read(ScanDocument document) async {
    sent.add(document);
    if (failure case final problem?) throw ScanFailure(problem);
    return result!;
  }
}

/// Hands out fixed bytes instead of opening the camera or file picker.
class FakeDocumentPicker implements DocumentPicker {
  static final pdf = Uint8List.fromList('%PDF-1.4 sample'.codeUnits);

  @override
  Future<Uint8List?> pickPdf() async => pdf;

  @override
  Future<Uint8List?> takePhoto() async => Uint8List.fromList([1, 2, 3]);

  @override
  Future<List<Uint8List>> pickPhotos({required int limit}) async => [];
}
