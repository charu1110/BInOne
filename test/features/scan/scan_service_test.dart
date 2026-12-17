import 'dart:convert';
import 'dart:typed_data';

import 'package:binone/features/scan/scan_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../helpers/fake_auth_repository.dart';

final _pdf = (
  bytes: Uint8List.fromList([37, 80, 68, 70]),
  mediaType: 'application/pdf',
);

void main() {
  test('sends the document with the sign-in token to /scan', () async {
    late http.Request sent;
    final service = HttpScanService(
      FakeAuthRepository(),
      baseUrl: 'https://scan.example.dev',
      client: MockClient((request) async {
        sent = request;
        return http.Response(
          jsonEncode({
            'fields': {'policyNumber': '123'},
          }),
          200,
        );
      }),
    );

    final fields = await service.read(_pdf);

    expect(fields, {'policyNumber': '123'});
    expect(sent.url.toString(), 'https://scan.example.dev/scan');
    expect(sent.headers['Authorization'], 'Bearer token-agent-1');
    expect(sent.headers['Content-Type'], 'application/pdf');
    expect(sent.bodyBytes, _pdf.bytes);
  });

  test('no server address yet means "not set up"', () async {
    final service = HttpScanService(FakeAuthRepository(), baseUrl: '');
    await expectLater(
      service.read(_pdf),
      throwsA(
        isA<ScanFailure>().having(
          (f) => f.problem,
          'problem',
          ScanProblem.notSetUp,
        ),
      ),
    );
  });

  test('a signed-out agent is asked to sign in', () async {
    final service = HttpScanService(
      FakeAuthRepository.signedOut(),
      baseUrl: 'https://scan.example.dev',
      client: MockClient((_) async => http.Response('', 500)),
    );
    await expectLater(
      service.read(_pdf),
      throwsA(
        isA<ScanFailure>().having(
          (f) => f.problem,
          'problem',
          ScanProblem.signInNeeded,
        ),
      ),
    );
  });

  test('server errors become problems the screen can explain', () {
    ScanProblem problemFor(int status, String body) {
      try {
        fieldsFromResponse(status, body);
      } on ScanFailure catch (failure) {
        return failure.problem;
      }
      fail('expected a ScanFailure');
    }

    expect(problemFor(429, '{"error":"dailyLimit"}'), ScanProblem.dailyLimit);
    expect(problemFor(403, '{"error":"notAllowed"}'), ScanProblem.notAllowed);
    expect(problemFor(422, '{"error":"notReadable"}'), ScanProblem.notReadable);
    expect(problemFor(413, '{"error":"tooLarge"}'), ScanProblem.tooLarge);
    expect(
      problemFor(401, '{"error":"signInNeeded"}'),
      ScanProblem.signInNeeded,
    );
    expect(problemFor(502, '{"error":"failed"}'), ScanProblem.failed);
    expect(problemFor(500, '<html>oops</html>'), ScanProblem.failed);
  });
}
