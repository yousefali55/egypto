import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:egypto/core/networking/api_service.dart';
import 'package:egypto/features/my_account/data/models/identity_verification_status_response.dart';
import 'package:egypto/features/my_account/data/repository/my_account_repo.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('IdentityVerificationStatusResponse', () {
    const expected = {
      'NotSubmitted': IdentityVerificationStatus.notSubmitted,
      'Pending': IdentityVerificationStatus.pending,
      'Verified': IdentityVerificationStatus.verified,
      'Rejected': IdentityVerificationStatus.rejected,
    };

    for (final entry in expected.entries) {
      test('parses ${entry.key}', () {
        final response = IdentityVerificationStatusResponse.fromJson({
          'status': entry.key,
          'submittedAt': null,
          'reviewedAt': null,
        });

        expect(response.status, entry.value);
        expect(response.isEmpty, isFalse);
        expect(response.hasUnsupportedStatus, isFalse);
      });
    }

    test('distinguishes empty and undocumented statuses', () {
      final empty = IdentityVerificationStatusResponse.fromJson({
        'status': ' ',
      });
      final unsupported = IdentityVerificationStatusResponse.fromJson({
        'status': 'UnderReview',
      });

      expect(empty.isEmpty, isTrue);
      expect(empty.hasUnsupportedStatus, isFalse);
      expect(unsupported.isEmpty, isFalse);
      expect(unsupported.hasUnsupportedStatus, isTrue);
      expect(unsupported.status, isNull);
    });
  });

  test('repository reads and parses GET identity status', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1/'))
      ..httpClientAdapter = _StatusAdapter();
    final repository = MyAccountRepo(ApiService(dio));

    final response = await repository.getIdentityVerificationStatus();

    expect(response.status, IdentityVerificationStatus.pending);
    expect((dio.httpClientAdapter as _StatusAdapter).method, 'GET');
    expect(
      (dio.httpClientAdapter as _StatusAdapter).path,
      '/api/v1/identity/status',
    );
  });
}

class _StatusAdapter implements HttpClientAdapter {
  String? method;
  String? path;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    method = options.method;
    path = options.uri.path;
    return ResponseBody.fromString(
      jsonEncode({
        'status': 'Pending',
        'submittedAt': null,
        'reviewedAt': null,
      }),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
