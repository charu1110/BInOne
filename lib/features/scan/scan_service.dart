import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../core/auth/auth_providers.dart';
import '../../core/config/scan_config.dart';

/// Why reading a document failed, in words the scan screen can show.
enum ScanProblem {
  /// [scanServerUrl] isn't filled in yet.
  notSetUp,
  signInNeeded,

  /// This agent isn't on the scan server's allow list yet.
  notAllowed,
  tooLarge,
  dailyLimit,

  /// Claude couldn't read it (blank, blurred, or not a document).
  notReadable,
  noConnection,
  failed,
}

class ScanFailure implements Exception {
  const ScanFailure(this.problem);
  final ScanProblem problem;

  @override
  String toString() => 'ScanFailure(${problem.name})';
}

/// One document to read: a PDF, or a single photo.
typedef ScanDocument = ({Uint8List bytes, String mediaType});

/// Sends a document to the scan server and returns the fields it read
/// (scan-server/src/schema.ts). Separate from HTTP so tests can fake it.
abstract class ScanService {
  Future<Map<String, dynamic>> read(ScanDocument document);
}

class HttpScanService implements ScanService {
  HttpScanService(this._auth, {http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? scanServerUrl;

  final AuthRepository _auth;
  final http.Client _client;
  final String _baseUrl;

  @override
  Future<Map<String, dynamic>> read(ScanDocument document) async {
    if (_baseUrl.isEmpty) throw const ScanFailure(ScanProblem.notSetUp);
    if (document.bytes.length > scanMaxUploadBytes) {
      throw const ScanFailure(ScanProblem.tooLarge);
    }
    final token = await _auth.idToken();
    if (token == null) throw const ScanFailure(ScanProblem.signInNeeded);

    final http.Response response;
    try {
      response = await _client
          .post(
            Uri.parse(_baseUrl).resolve('/scan'),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': document.mediaType,
            },
            body: document.bytes,
          )
          .timeout(scanTimeout);
    } on SocketException {
      throw const ScanFailure(ScanProblem.noConnection);
    } on http.ClientException {
      throw const ScanFailure(ScanProblem.noConnection);
    } on TimeoutException {
      throw const ScanFailure(ScanProblem.noConnection);
    }
    return fieldsFromResponse(response.statusCode, response.body);
  }
}

/// The server's answer as fields, or the matching [ScanFailure].
@visibleForTesting
Map<String, dynamic> fieldsFromResponse(int status, String body) {
  Object? decoded;
  try {
    decoded = jsonDecode(body);
  } on FormatException {
    decoded = null;
  }
  final map = decoded is Map<String, dynamic> ? decoded : const {};
  final fields = map['fields'];
  if (status == 200 && fields is Map<String, dynamic>) return fields;
  throw ScanFailure(switch (map['error']) {
    'signInNeeded' => ScanProblem.signInNeeded,
    'notAllowed' => ScanProblem.notAllowed,
    'tooLarge' => ScanProblem.tooLarge,
    'dailyLimit' => ScanProblem.dailyLimit,
    'notReadable' || 'unsupportedType' || 'empty' => ScanProblem.notReadable,
    _ => ScanProblem.failed,
  });
}

final scanServiceProvider = Provider<ScanService>(
  (ref) => HttpScanService(ref.watch(authRepositoryProvider)),
);
