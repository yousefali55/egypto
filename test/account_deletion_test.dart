import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:egypto/core/di/dependency_injection.dart';
import 'package:egypto/core/networking/api_error_handler.dart';
import 'package:egypto/core/networking/api_service.dart';
import 'package:egypto/core/security/refresh_token_service.dart';
import 'package:egypto/core/security/token_storage.dart';
import 'package:egypto/core/theming/app_theme.dart';
import 'package:egypto/features/my_account/data/models/user_profile_model.dart';
import 'package:egypto/features/my_account/data/repository/my_account_repo.dart';
import 'package:egypto/features/my_account/presentation/cubit/my_account_cubit.dart';
import 'package:egypto/features/my_account/screens/my_account_screen.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:egypto/utils/prefs_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  tearDown(() async => getIt.reset());

  testWidgets('requires two confirmations, deletes once, and clears session', (
    tester,
  ) async {
    final harness = await _launchAccountScreen(tester);
    final strings = S.of(tester.element(find.byType(MyAccountScreen)));
    await _scrollToDelete(tester, strings);

    await tester.tap(find.text(strings.deleteAccount));
    await tester.pumpAndSettle();
    await tester.tap(find.text(strings.cancel));
    await tester.pumpAndSettle();
    expect(harness.repository.deleteCalls, 0);

    await tester.tap(find.text(strings.deleteAccount));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, strings.confirm));
    await tester.pumpAndSettle();
    expect(
      find.text(strings.deleteAccountFinalConfirmationTitle),
      findsOneWidget,
    );
    await tester.tap(find.text(strings.cancel));
    await tester.pumpAndSettle();
    expect(harness.repository.deleteCalls, 0);
    expect(await harness.tokenStorage.getAccessToken(), 'access');

    await tester.tap(find.text(strings.deleteAccount));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, strings.confirm));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, strings.deleteAccount));
    await tester.pumpAndSettle();

    expect(harness.repository.deleteCalls, 1);
    expect(await harness.tokenStorage.getAccessToken(), isNull);
    expect(await harness.tokenStorage.getRefreshToken(), isNull);
    expect(find.text(strings.login), findsOneWidget);
  });

  testWidgets('booking rejection preserves session and is localized', (
    tester,
  ) async {
    final exception = const AppException(
      errorType: AppErrorType.conflict,
      message: 'Conflict',
      code: AppErrorCode.accountDeletionBlocked,
    );
    final harness = await _launchAccountScreen(
      tester,
      locale: const Locale('ar'),
      deleteFailure: exception,
    );
    final strings = S.of(tester.element(find.byType(MyAccountScreen)));
    await _scrollToDelete(tester, strings);
    await _confirmDeletion(tester, strings);
    await tester.pumpAndSettle();

    expect(harness.repository.deleteCalls, 1);
    expect(await harness.tokenStorage.getAccessToken(), 'access');
    expect(await harness.tokenStorage.getRefreshToken(), 'refresh');
    expect(find.text(strings.accountDeletionBlockedByBookings), findsOneWidget);
  });

  testWidgets('network failure preserves session', (tester) async {
    final harness = await _launchAccountScreen(
      tester,
      deleteFailure: const AppException(
        errorType: AppErrorType.network,
        message: 'Network error',
        code: AppErrorCode.network,
      ),
    );
    final strings = S.of(tester.element(find.byType(MyAccountScreen)));
    await _scrollToDelete(tester, strings);
    await _confirmDeletion(tester, strings);
    await tester.pumpAndSettle();

    expect(harness.repository.deleteCalls, 1);
    expect(await harness.tokenStorage.getAccessToken(), 'access');
    expect(await harness.tokenStorage.getRefreshToken(), 'refresh');
    expect(find.text(strings.apiNetworkError), findsOneWidget);
  });

  testWidgets('storage cleanup failure keeps the deleted account signed out', (
    tester,
  ) async {
    final harness = await _launchAccountScreen(
      tester,
      locale: const Locale('ar'),
      failSecureStorageTokenDeletes: true,
      failSecureStorageBlankWrites: true,
    );
    final strings = S.of(tester.element(find.byType(MyAccountScreen)));
    await _scrollToDelete(tester, strings);
    await _confirmDeletion(tester, strings);
    await tester.pumpAndSettle();

    expect(harness.repository.deleteCalls, 1);
    expect(find.text(strings.login), findsOneWidget);
    expect(find.text(strings.accountDeletionCleanupFailed), findsOneWidget);
    expect(find.text(strings.deleteAccountFailure), findsNothing);
    expect(harness.profileChanges.last, isNull);
    expect(await harness.tokenStorage.getAccessToken(), isNull);
    expect(await harness.tokenStorage.getRefreshToken(), isNull);
    expect(await TokenStorage(harness.secureStorage).getAccessToken(), isNull);
    expect(harness.secureStorage.values['accessToken'], 'access');
    expect(harness.secureStorage.values['refreshToken'], 'refresh');
  });

  test(
    'an in-flight profile response cannot repopulate cache after deletion',
    () async {
      await _initializePreferences();
      final profileStarted = Completer<void>();
      final releaseProfile = Completer<void>();
      var profileRequests = 0;
      final dio = Dio(BaseOptions(baseUrl: 'https://test.invalid/api/v1/'))
        ..httpClientAdapter = _CallbackAdapter((options) async {
          if (options.method == 'GET') {
            profileRequests++;
            if (profileRequests == 2) {
              profileStarted.complete();
              await releaseProfile.future;
            }
            return _jsonResponse(200, {
              'id': 'user-1',
              'firstName': profileRequests == 1 ? 'Initial' : 'Stale',
              'lastName': 'User',
              'email': 'test@example.test',
            });
          }
          return _jsonResponse(200, {});
        });
      final secureStorage = _MemorySecureStorage();
      final tokenStorage = TokenStorage(secureStorage);
      await tokenStorage.saveToken(
        accessToken: 'access',
        refreshToken: 'refresh',
      );
      final repository = MyAccountRepo(ApiService(dio));
      final cubit = MyAccountCubit(
        repository,
        tokenStorage,
        RefreshTokenService(
          apiService: ApiService(Dio()),
          tokenStorage: tokenStorage,
        ),
      );
      addTearDown(cubit.close);

      await cubit.loadProfile();
      expect(repository.cachedProfile?.firstName, 'Initial');

      final refresh = cubit.refreshProfile();
      await profileStarted.future;
      expect(await cubit.deleteAccount(), isTrue);
      expect(cubit.state, isA<MyAccountUnauthenticated>());
      expect(repository.cachedProfile, isNull);

      releaseProfile.complete();
      expect(await refresh, isFalse);
      expect(repository.cachedProfile, isNull);
      expect(cubit.state, isA<MyAccountUnauthenticated>());
    },
  );

  test('repository recognizes explicit active-booking rejection', () async {
    final requests = <RequestOptions>[];
    final dio = Dio(BaseOptions(baseUrl: 'https://test.invalid/api/v1/'))
      ..httpClientAdapter = _CallbackAdapter((options) async {
        requests.add(options);
        return ResponseBody.fromString(
          jsonEncode({
            'title': 'Conflict',
            'detail': 'The account has active bookings.',
          }),
          409,
          headers: {
            Headers.contentTypeHeader: ['application/problem+json'],
          },
        );
      });
    final repository = MyAccountRepo(ApiService(dio));

    await expectLater(
      repository.deleteAccount(),
      throwsA(
        isA<AppException>().having(
          (exception) => exception.code,
          'error code',
          AppErrorCode.accountDeletionBlocked,
        ),
      ),
    );
    expect(requests.single.method, 'DELETE');
    expect(requests.single.path, 'profile');
    expect(requests.single.data, isNull);
  });

  test('a new login clears the persisted deleted-session block', () async {
    await _initializePreferences();
    expect(await PrefsHelper.blockDeletedAccountSession(), isTrue);
    final secureStorage = _MemorySecureStorage()
      ..values['accessToken'] = 'old-access'
      ..values['refreshToken'] = 'old-refresh';
    final tokenStorage = TokenStorage(secureStorage);

    expect(await tokenStorage.getAccessToken(), isNull);
    final blockedSnapshot = await tokenStorage.readCredentialSnapshot();
    expect(blockedSnapshot.isComplete, isFalse);

    await tokenStorage.saveToken(
      accessToken: 'new-access',
      refreshToken: 'new-refresh',
    );

    expect(await tokenStorage.getAccessToken(), 'new-access');
    expect(await tokenStorage.getRefreshToken(), 'new-refresh');
    expect(PrefsHelper.isDeletedAccountSessionBlocked(), isFalse);
  });

  test('repository drops cached profile after successful deletion', () async {
    final requests = <RequestOptions>[];
    final dio = Dio(BaseOptions(baseUrl: 'https://test.invalid/api/v1/'))
      ..httpClientAdapter = _CallbackAdapter((options) async {
        requests.add(options);
        return ResponseBody.fromString(
          jsonEncode({
            'id': 'user-1',
            'firstName': 'Test',
            'lastName': 'User',
            'email': 'test@example.test',
          }),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });
    final repository = MyAccountRepo(ApiService(dio));

    await repository.getProfile();
    expect(repository.cachedProfile, isNotNull);
    await repository.deleteAccount();

    expect(repository.cachedProfile, isNull);
    expect(requests.map((request) => request.method), ['GET', 'DELETE']);
    expect(requests.last.data, isNull);
  });
}

Future<_Harness> _launchAccountScreen(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  Object? deleteFailure,
  bool failSecureStorageTokenDeletes = false,
  bool failSecureStorageBlankWrites = false,
}) async {
  await _initializePreferences();
  final repository = _DeletionRepo(deleteFailure: deleteFailure);
  final profileChanges = <UserProfileModel?>[];
  final secureStorage = _MemorySecureStorage()
    ..failTokenDeletes = failSecureStorageTokenDeletes;
  final tokenStorage = TokenStorage(secureStorage);
  await tokenStorage.saveToken(accessToken: 'access', refreshToken: 'refresh');
  secureStorage.failTokenBlankWrites = failSecureStorageBlankWrites;
  getIt.registerFactory<MyAccountCubit>(
    () => MyAccountCubit(
      repository,
      tokenStorage,
      RefreshTokenService(
        apiService: ApiService(Dio()),
        tokenStorage: tokenStorage,
      ),
    ),
  );
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(428, 875),
      child: MaterialApp(
        locale: locale,
        theme: AppTheme.lightTheme,
        localizationsDelegates: const [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: S.delegate.supportedLocales,
        home: MyAccountScreen(onProfileChanged: profileChanges.add),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return _Harness(repository, tokenStorage, secureStorage, profileChanges);
}

Future<void> _scrollToDelete(WidgetTester tester, S strings) async {
  await tester.scrollUntilVisible(
    find.text(strings.deleteAccount),
    250,
    scrollable: find.byType(Scrollable).first,
  );
}

Future<void> _confirmDeletion(WidgetTester tester, S strings) async {
  await tester.tap(find.text(strings.deleteAccount));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(FilledButton, strings.confirm));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(FilledButton, strings.deleteAccount));
  await tester.pumpAndSettle();
}

class _Harness {
  const _Harness(
    this.repository,
    this.tokenStorage,
    this.secureStorage,
    this.profileChanges,
  );

  final _DeletionRepo repository;
  final TokenStorage tokenStorage;
  final _MemorySecureStorage secureStorage;
  final List<UserProfileModel?> profileChanges;
}

class _DeletionRepo extends MyAccountRepo {
  _DeletionRepo({this.deleteFailure}) : super(ApiService(Dio()));

  final Object? deleteFailure;
  int deleteCalls = 0;

  @override
  Future<UserProfileModel> getProfile() async => const UserProfileModel(
    firstName: 'Test',
    lastName: 'User',
    email: 'test@example.test',
  );

  @override
  Future<void> deleteAccount() async {
    deleteCalls++;
    if (deleteFailure case final failure?) throw failure;
  }
}

class _MemorySecureStorage extends FlutterSecureStorage {
  final Map<String, String> values = {};
  bool failTokenDeletes = false;
  bool failTokenBlankWrites = false;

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
      if (failTokenBlankWrites &&
          value.isEmpty &&
          (key == 'accessToken' || key == 'refreshToken')) {
        throw StateError('Secure-storage token overwrite failed.');
      }
      values[key] = value;
    }
  }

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
    if (failTokenDeletes && (key == 'accessToken' || key == 'refreshToken')) {
      throw StateError('Secure-storage token deletion failed.');
    }
    values.remove(key);
  }
}

Future<void> _initializePreferences() async {
  SharedPreferences.setMockInitialValues({});
  await PrefsHelper.init();
}

ResponseBody _jsonResponse(int statusCode, Object data) =>
    ResponseBody.fromString(
      jsonEncode(data),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

class _CallbackAdapter implements HttpClientAdapter {
  _CallbackAdapter(this.callback);

  final Future<ResponseBody> Function(RequestOptions) callback;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => callback(options);

  @override
  void close({bool force = false}) {}
}
