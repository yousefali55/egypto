import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:egypto/core/networking/auth_intercptors.dart';
import 'package:egypto/core/networking/api_service.dart';
import 'package:egypto/core/security/refresh_token_service.dart';
import 'package:egypto/core/security/token_storage.dart';
import 'package:egypto/features/my_account/data/models/change_password_request.dart';
import 'package:egypto/features/my_account/data/repository/my_account_repo.dart';
import 'package:egypto/features/my_account/presentation/cubit/change_password_cubit.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('change password uses PUT and sends exactly currentPassword and newPassword', () async {
    RequestOptions? captured;
    final service = _apiService((options) async {
      captured = options;
      return ResponseBody.fromString(
        '{"message":"ok"}',
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    });

    await service.changePassword(
      const ChangePasswordRequest(
        currentPassword: 'Test@1234',
        newPassword: 'Test@12345',
      ),
    );

    expect(captured?.method, 'PUT');
    expect(captured?.path, 'profile/password');
    expect(captured?.uri.path, '/api/v1/profile/password');
    expect(captured?.data, {
      'currentPassword': 'Test@1234',
      'newPassword': 'Test@12345',
    });
  });

  test(
    'change password sends the stored bearer token and keeps the session',
    () async {
      final secureStorage = _MemorySecureStorage();
      final tokenStorage = TokenStorage(secureStorage);
      await tokenStorage.saveToken(
        accessToken: 'stored-access-token',
        refreshToken: 'stored-refresh-token',
      );
      final baseOptions = BaseOptions(baseUrl: 'https://test.invalid/api/v1/');
      final refreshDio = Dio(baseOptions)
        ..httpClientAdapter = _CallbackAdapter(
          (_) async => throw StateError('Unexpected refresh request'),
        );
      final refreshService = RefreshTokenService(
        apiService: ApiService(refreshDio),
        tokenStorage: tokenStorage,
      );
      RequestOptions? captured;
      final dio = Dio(baseOptions)
        ..httpClientAdapter = _CallbackAdapter((options) async {
          captured = options;
          return _jsonResponse(200, {'message': 'ok'});
        });
      dio.interceptors.add(
        AuthInterceptor(
          tokenStorage: tokenStorage,
          refreshTokenService: refreshService,
          dio: dio,
        ),
      );

      await MyAccountRepo(
        ApiService(dio),
      ).changePassword(currentPassword: 'Test@1234', newPassword: 'Test@12345');

      expect(captured?.method, 'PUT');
      expect(captured?.uri.path, '/api/v1/profile/password');
      expect(captured?.headers['Authorization'], 'Bearer stored-access-token');
      expect(captured?.data, {
        'currentPassword': 'Test@1234',
        'newPassword': 'Test@12345',
      });
      expect(await tokenStorage.getAccessToken(), 'stored-access-token');
      expect(await tokenStorage.getRefreshToken(), 'stored-refresh-token');
    },
  );

  test(
    'expired access token is refreshed before retrying change password',
    () async {
      final secureStorage = _MemorySecureStorage();
      final tokenStorage = TokenStorage(secureStorage);
      await tokenStorage.saveToken(
        accessToken: 'expired-access-token',
        refreshToken: 'valid-refresh-token',
      );
      final baseOptions = BaseOptions(baseUrl: 'https://test.invalid/api/v1/');
      RequestOptions? refreshRequest;
      final refreshDio = Dio(baseOptions)
        ..httpClientAdapter = _CallbackAdapter((options) async {
          refreshRequest = options;
          return _jsonResponse(200, {
            'accessToken': 'rotated-access-token',
            'refreshToken': 'rotated-refresh-token',
          });
        });
      final refreshService = RefreshTokenService(
        apiService: ApiService(refreshDio),
        tokenStorage: tokenStorage,
      );
      final protectedRequests = <Map<String, Object?>>[];
      final dio = Dio(baseOptions)
        ..httpClientAdapter = _CallbackAdapter((options) async {
          protectedRequests.add({
            'method': options.method,
            'path': options.uri.path,
            'authorization': options.headers['Authorization'],
            'data': Map<String, dynamic>.from(options.data as Map),
          });
          return _jsonResponse(protectedRequests.length == 1 ? 401 : 200, {
            'message': 'ok',
          });
        });
      dio.interceptors.add(
        AuthInterceptor(
          tokenStorage: tokenStorage,
          refreshTokenService: refreshService,
          dio: dio,
        ),
      );

      await MyAccountRepo(
        ApiService(dio),
      ).changePassword(currentPassword: 'Test@1234', newPassword: 'Test@12345');

      expect(protectedRequests, hasLength(2));
      expect(protectedRequests.map((request) => request['method']), [
        'PUT',
        'PUT',
      ]);
      expect(protectedRequests.map((request) => request['path']), [
        '/api/v1/profile/password',
        '/api/v1/profile/password',
      ]);
      expect(protectedRequests.map((request) => request['authorization']), [
        'Bearer expired-access-token',
        'Bearer rotated-access-token',
      ]);
      expect(
        protectedRequests.map((request) => request['data']),
        everyElement({
          'currentPassword': 'Test@1234',
          'newPassword': 'Test@12345',
        }),
      );
      expect(refreshRequest?.uri.path, '/api/v1/auth/refresh');
      expect(refreshRequest?.data, {'refreshToken': 'valid-refresh-token'});
      expect(await tokenStorage.getAccessToken(), 'rotated-access-token');
      expect(await tokenStorage.getRefreshToken(), 'rotated-refresh-token');
    },
  );

  test('duplicate change-password submissions are coalesced', () async {
    final response = Completer<ResponseBody>();
    final requestStarted = Completer<void>();
    var requestCount = 0;
    final dio = Dio(BaseOptions(baseUrl: 'https://test.invalid/api/v1/'))
      ..httpClientAdapter = _CallbackAdapter((_) {
        requestCount++;
        if (!requestStarted.isCompleted) requestStarted.complete();
        return response.future;
      });
    final cubit = ChangePasswordCubit(MyAccountRepo(ApiService(dio)));

    final firstRequest = cubit.changePassword(
      currentPassword: 'Test@1234',
      newPassword: 'Test@12345',
    );
    await requestStarted.future;
    await cubit.changePassword(
      currentPassword: 'Test@1234',
      newPassword: 'Test@12345',
    );

    expect(requestCount, 1);
    response.complete(_jsonResponse(200, {'message': 'ok'}));
    await firstRequest;
    expect(cubit.state, isA<ChangePasswordSuccess>());
    await cubit.close();
  });
}

ApiService _apiService(Future<ResponseBody> Function(RequestOptions) callback) {
  final dio = Dio(BaseOptions(baseUrl: 'https://test.invalid/api/v1/'))
    ..httpClientAdapter = _CallbackAdapter(callback);
  return ApiService(dio);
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

ResponseBody _jsonResponse(int statusCode, Map<String, dynamic> data) {
  return ResponseBody.fromString(
    jsonEncode(data),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

class _MemorySecureStorage extends FlutterSecureStorage {
  final Map<String, String> values = {};

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value == null) {
      values.remove(key);
    } else {
      values[key] = value;
    }
  }

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => values[key];

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    values.remove(key);
  }
}
