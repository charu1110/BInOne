import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/config/scan_config.dart';

/// Gets a document from the phone: a PDF file, or photos of a paper
/// policy. Separate from the plugins so tests can fake it.
abstract class DocumentPicker {
  /// A PDF chosen from the phone's files, or null if cancelled.
  Future<Uint8List?> pickPdf();

  /// One photo taken with the camera (JPEG), or null if cancelled.
  Future<Uint8List?> takePhoto();

  /// Photos chosen from the gallery (JPEG), empty if cancelled.
  Future<List<Uint8List>> pickPhotos({required int limit});
}

class DeviceDocumentPicker implements DocumentPicker {
  final _images = ImagePicker();

  @override
  Future<Uint8List?> pickPdf() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
    );
    if (files.isEmpty) return null;
    return files.first.readAsBytes();
  }

  @override
  Future<Uint8List?> takePhoto() async {
    final photo = await _images.pickImage(
      source: ImageSource.camera,
      maxWidth: scanPhotoMaxWidth,
      imageQuality: scanPhotoQuality,
    );
    return photo?.readAsBytes();
  }

  @override
  Future<List<Uint8List>> pickPhotos({required int limit}) async {
    final photos = await _images.pickMultiImage(
      maxWidth: scanPhotoMaxWidth,
      imageQuality: scanPhotoQuality,
      // image_picker needs a limit of at least 2.
      limit: limit < 2 ? null : limit,
    );
    return [for (final photo in photos) await photo.readAsBytes()];
  }
}

final documentPickerProvider = Provider<DocumentPicker>(
  (ref) => DeviceDocumentPicker(),
);

/// Puts photos (one per page) into one PDF, so a multi-page paper policy is
/// read in one go.
Future<Uint8List> photosToPdf(List<Uint8List> photos) {
  final document = pw.Document();
  for (final photo in photos) {
    document.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (context) => pw.Center(
          child: pw.Image(pw.MemoryImage(photo), fit: pw.BoxFit.contain),
        ),
      ),
    );
  }
  return document.save();
}
