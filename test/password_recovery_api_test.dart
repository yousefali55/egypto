import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:egypto/core/networking/api_service.dart';
import 'package:egypto/features/auth/password_reset/data/models/password_recovery_requests.dart';
import 'package:egypto/features/auth/password_reset/data/repository/password_recovery_repo.dart';
import 'package:egypto/features/auth/password_reset/presentation/cubit/forgot_password_cubit.dart';
import 'package:egypto/features/auth/password_reset/presentation/cubit/reset_password_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('password recovery endpoints send their exact request fields', () async {
    final requests = <RequestOptions>[];
    final dio = Dio(BaseOptions(baseUrl: 'https://test.invalid/api/v1/'))
      ..httpClientAdapter = _CallbackAdapter((options) async {
        requests.add(options);
        return _jsonResponse(200, {'message': 'ok'});
      });
    final repo = PasswordRecoveryRepo(ApiService(dio));

    await repo.sendResetCode(
      const ForgotPasswordRequest(email: 'user@example.test'),
    );
    await repo.resetPassword(
      const ResetPasswordRequest(
        email: 'user@example.test',
        code: '000123',
        newPassword: 'Test@1234',
      ),
    );

    expect(requests, hasLength(2));
    expect(requests[0].method, 'POST');
    expect(requests[0].uri.path, '/api/v1/auth/forgot-password');
    expect(_decodeBody(requests[0].data), {'email': 'user@example.test'});
    expect(requests[1].method, 'POST');
    expect(requests[1].uri.path, '/api/v1/auth/reset-password');
    expect(_decodeBody(requests[1].data), {
      'email': 'user@example.test',
      'code': '000123',
      'newPassword': 'Test@1234',
    });
  });

  test(
    'invalid forgot-password email is rejected without a network request',
    () async {
      var requestCount = 0;
      final dio = Dio(BaseOptions(baseUrl: 'https://test.invalid/api/v1/'))
        ..httpClientAdapter = _CallbackAdapter((_) async {
          requestCount++;
          return _jsonResponse(200, {'message': 'ok'});
        });
      final cubit = ForgotPasswordCubit(PasswordRecoveryRepo(ApiService(dio)));

      await cubit.sendResetCode('not-an-email');

      expect(requestCount, 0);
      expect(cubit.state, isA<ForgotPasswordFailure>());
      await cubit.close();
    },
  );

  test(
    'duplicate reset submissions are coalesced while the request is pending',
    () async {
      final response = Completer<ResponseBody>();
      final requestStarted = Completer<void>();
      var requestCount = 0;
      final dio = Dio(BaseOptions(baseUrl: 'https://test.invalid/api/v1/'))
        ..httpClientAdapter = _CallbackAdapter((_) {
          requestCount++;
          if (!requestStarted.isCompleted) requestStarted.complete();
          return response.future;
        });
      final cubit = ResetPasswordCubit(PasswordRecoveryRepo(ApiService(dio)));

      final firstRequest = cubit.resetPassword(
        email: 'user@example.test',
        code: '588164',
        newPassword: 'Test@1234',
      );
      await requestStarted.future;
      await cubit.resetPassword(
        email: 'user@example.test',
        code: '588164',
        newPassword: 'Test@1234',
      );

      expect(requestCount, 1);
      response.complete(_jsonResponse(200, {'message': 'ok'}));
      await firstRequest;
      expect(cubit.state, isA<ResetPasswordSuccess>());
      await cubit.resendResetCode('user@example.test');
      expect(requestCount, 1);
      await cubit.close();
    },
  );

  test(
    'duplicate reset-code resends are coalesced while the request is pending',
    () async {
      final response = Completer<ResponseBody>();
      final requestStarted = Completer<void>();
      var requestCount = 0;
      final dio = Dio(BaseOptions(baseUrl: 'https://test.invalid/api/v1/'))
        ..httpClientAdapter = _CallbackAdapter((_) {
          requestCount++;
          if (!requestStarted.isCompleted) requestStarted.complete();
          return response.future;
        });
      final cubit = ResetPasswordCubit(PasswordRecoveryRepo(ApiService(dio)));

      final firstRequest = cubit.resendResetCode('user@example.test');
      await requestStarted.future;
      await cubit.resendResetCode('user@example.test');

      expect(requestCount, 1);
      response.complete(_jsonResponse(200, {'message': 'ok'}));
      await firstRequest;
      expect(cubit.state, isA<ResetPasswordResent>());
      await cubit.close();
    },
  );

  test('failed reset-code resend remains retryable', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://test.invalid/api/v1/'))
      ..httpClientAdapter = _CallbackAdapter(
        (_) async => _jsonResponse(503, {'detail': 'unavailable'}),
      );
    final cubit = ResetPasswordCubit(PasswordRecoveryRepo(ApiService(dio)));

    await cubit.resendResetCode('user@example.test');

    expect(cubit.state, isA<ResetPasswordResendFailure>());
    await cubit.close();
  });

  test('reset API validation errors remain failures', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://test.invalid/api/v1/'))
      ..httpClientAdapter = _CallbackAdapter(
        (_) async => _jsonResponse(400, {'detail': 'invalid or expired code'}),
      );
    final cubit = ResetPasswordCubit(PasswordRecoveryRepo(ApiService(dio)));

    await cubit.resetPassword(
      email: 'user@example.test',
      code: '000000',
      newPassword: 'Test@1234',
    );

    expect(cubit.state, isA<ResetPasswordFailure>());
    await cubit.close();
  });
}

Object? _decodeBody(Object? body) {
  if (body is String) return jsonDecode(body);
  return body;
}

ResponseBody _jsonResponse(int statusCode, Map<String, dynamic> data) {
  return ResponseBody.fromString(
    jsonEncode(data),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

class _CallbackAdapter implements HttpClientAdapter {
  _CallbackAdapter(this.callback);

  final Future<ResponseBody> Function(RequestOptions options) callback;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => callback(options);

  @override
  void close({bool force = false}) {}
}
