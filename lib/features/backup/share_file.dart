import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Saves [bytes] as [fileName] in the app's temporary folder and opens the
/// phone's share sheet (WhatsApp, email, Drive…).
Future<void> shareFile(List<int> bytes, String fileName, {String? text}) async {
  final folder = await getTemporaryDirectory();
  final file = File('${folder.path}${Platform.pathSeparator}$fileName');
  await file.writeAsBytes(bytes, flush: true);
  await SharePlus.instance.share(
    ShareParams(files: [XFile(file.path)], text: text),
  );
}
