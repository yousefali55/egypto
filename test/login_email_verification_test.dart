import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:egypto/core/di/dependency_injection.dart';
import 'package:egypto/core/networking/api_error_handler.dart';
import 'package:egypto/core/networking/api_service.dart';
import 'package:egypto/core/security/token_storage.dart';
import 'package:egypto/features/auth/login/data/model/login_request_model.dart';
import 'package:egypto/features/auth/login/data/model/login_response_model.dart';
import 'package:egypto/features/auth/login/data/repository/login_repo.dart';
import 'package:egypto/features/auth/login/persentation/cubit/login_cubit.dart';
import 'package:egypto/features/auth/login/persentation/login_screen.dart';
import 'package:egypto/features/auth/otp/data/repository/otp_repo.dart';
import 'package:egypto/features/auth/otp/persentaion/cubit/otp_cubit.dart';
import 'package:egypto/features/auth/otp/persentaion/otp_screen.dart';
import 'package:egypto/features/auth/widgets/login_or_register_button.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinput/pinput.dart';

void main() {
  setUp(() async => getIt.reset());
  tearDown(() async => getIt.reset());

  testWidgets(
    'EmailNotVerified opens OTP with the login email and does not auto-login',
    (tester) async {
      final requests = <RequestOptions>[];
      final cubit = await _openLogin(
        tester,
        const AppException(
          errorType: AppErrorType.forbidden,
          message: 'Email address has not been verified.',
          code: AppErrorCode.emailNotVerified,
        ),
        (options) async {
          requests.add(options);
          return _jsonResponse(200, {'message': 'ok'});
        },
      );

      await tester.enterText(
        find.byType(TextField).at(0),
        'member@example.test',
      );
      await tester.enterText(find.byType(TextField).at(1), 'Password@123');
      await cubit.login();
      await _pumpRouteAnimation(tester);

      expect(find.byType(OTPEnterScreen), findsOneWidget);
      expect(
        tester.element(find.byType(OTPEnterScreen)).read<OtpCubit>().email,
        'member@example.test',
      );
      expect(requests, hasLength(1));
      expect(requests.single.uri.path, '/api/v1/auth/resend-otp');
      expect(_decodeBody(requests.single.data), {
        'email': 'member@example.test',
      });
      expect(
        find.text('A new verification code has been sent.'),
        findsWidgets,
      );

      tester.widget<Pinput>(find.byType(Pinput)).controller!.text = '123456';
      await tester.pump();
      final verifyButton = find.descendant(
        of: find.byType(OTPEnterScreen),
        matching: find.byType(LoginOrRegisterButton),
      );
      await tester.ensureVisible(verifyButton);
      await tester.tap(verifyButton);
      await _pumpRouteAnimation(tester);

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(requests, hasLength(2));
      expect(requests.last.uri.path, '/api/v1/auth/verify-otp');
      expect(_decodeBody(requests.last.data), {
        'email': 'member@example.test',
        'otp': '123456',
      });
      expect((cubit.loginRepo as _FakeLoginRepo).callCount, 1);
      expect(
        tester.widget<TextField>(find.byType(TextField).at(0)).controller!.text,
        'member@example.test',
      );
      expect(
        tester.widget<TextField>(find.byType(TextField).at(1)).controller!.text,
        'Password@123',
      );

      await cubit.close();
    },
  );

  testWidgets('generic forbidden login error does not open OTP', (
    tester,
  ) async {
    final cubit = await _openLogin(
      tester,
      const AppException(
        errorType: AppErrorType.forbidden,
        message: 'Access denied.',
        code: AppErrorCode.forbidden,
      ),
      (_) async => _jsonResponse(200, {'message': 'ok'}),
    );

    await tester.enterText(find.byType(TextField).at(0), 'member@example.test');
    await tester.enterText(find.byType(TextField).at(1), 'Password@123');
    await cubit.login();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(OTPEnterScreen), findsNothing);
    expect(
      find.text('You do not have permission to perform this action.'),
      findsOneWidget,
    );

    await cubit.close();
  });

  testWidgets('cancelling OTP preserves login credentials', (tester) async {
    final cubit = await _openLogin(
      tester,
      const AppException(
        errorType: AppErrorType.forbidden,
        message: 'Email address has not been verified.',
        code: AppErrorCode.emailNotVerified,
      ),
      (_) async => _jsonResponse(200, {'message': 'ok'}),
    );

    await tester.enterText(find.byType(TextField).at(0), 'member@example.test');
    await tester.enterText(find.byType(TextField).at(1), 'Password@123');
    await cubit.login();
    await _pumpRouteAnimation(tester);
    expect(find.byType(OTPEnterScreen), findsOneWidget);

    Navigator.of(tester.element(find.byType(OTPEnterScreen))).pop();
    await _pumpRouteAnimation(tester);

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField).at(0)).controller!.text,
      'member@example.test',
    );
    expect(
      tester.widget<TextField>(find.byType(TextField).at(1)).controller!.text,
      'Password@123',
    );

    await cubit.close();
  });
}

Future<LoginCubit> _openLogin(
  WidgetTester tester,
  AppException loginException,
  Future<ResponseBody> Function(RequestOptions) requestHandler,
) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(600, 875);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);

  final dio = Dio(BaseOptions(baseUrl: 'https://test.invalid/api/v1/'))
    ..httpClientAdapter = _CallbackAdapter(requestHandler);
  final apiService = ApiService(dio);
  final loginRepo = _FakeLoginRepo(loginException);
  final cubit = LoginCubit(
    loginRepo,
    TokenStorage(const FlutterSecureStorage()),
  );
  getIt.registerLazySingleton<OtpRepo>(() => OtpRepo(apiService));
  getIt.registerFactoryParam<OtpCubit, String, void>(
    (email, _) => OtpCubit(otpRepo: getIt<OtpRepo>(), email: email),
  );

  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(428, 875),
      child: MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(0.5)),
          child: child!,
        ),
        localizationsDelegates: const [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: S.delegate.supportedLocales,
        home: BlocProvider.value(value: cubit, child: const LoginScreen()),
      ),
    ),
  );

  return cubit;
}

class _FakeLoginRepo extends LoginRepo {
  _FakeLoginRepo(this.exception) : super(ApiService(Dio()));

  final AppException exception;
  int callCount = 0;

  @override
  Future<LoginResponseModel> login(LoginRequestModel request) async {
    callCount++;
    throw exception;
  }
}

Future<void> _pumpRouteAnimation(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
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
