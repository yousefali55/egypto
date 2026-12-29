import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:egypto/core/networking/api_service.dart';
import 'package:egypto/features/auth/password_reset/data/repository/password_recovery_repo.dart';
import 'package:egypto/features/auth/password_reset/presentation/cubit/forgot_password_cubit.dart';
import 'package:egypto/features/auth/password_reset/presentation/cubit/reset_password_cubit.dart';
import 'package:egypto/features/auth/password_reset/presentation/forgot_password_screen.dart';
import 'package:egypto/features/auth/password_reset/presentation/reset_password_screen.dart';
import 'package:egypto/features/auth/widgets/login_or_register_button.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinput/pinput.dart';

void main() {
  testWidgets('forgot password rejects an invalid email before submitting', (
    tester,
  ) async {
    var requestCount = 0;
    final cubit = ForgotPasswordCubit(
      PasswordRecoveryRepo(
        _apiService((_) async {
          requestCount++;
          return _response();
        }),
      ),
    );

    await tester.pumpWidget(
      _testApp(
        BlocProvider.value(value: cubit, child: const ForgotPasswordScreen()),
      ),
    );

    await tester.enterText(find.byType(TextFormField), 'not-an-email');
    await tester.tap(find.byType(LoginOrRegisterButton));
    await tester.pump();

    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(requestCount, 0);
    await cubit.close();
  });

  testWidgets('forgot password screen supports Arabic RTL localization', (
    tester,
  ) async {
    final cubit = ForgotPasswordCubit(
      PasswordRecoveryRepo(_apiService((_) async => _response())),
    );

    await tester.pumpWidget(
      _testApp(
        BlocProvider.value(value: cubit, child: const ForgotPasswordScreen()),
        locale: const Locale('ar'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('نسيت كلمة المرور'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(ForgotPasswordScreen))),
      TextDirection.rtl,
    );
    await cubit.close();
  });

  testWidgets('reset password validates length and confirmation', (
    tester,
  ) async {
    var requestCount = 0;
    final cubit = ResetPasswordCubit(
      PasswordRecoveryRepo(
        _apiService((_) async {
          requestCount++;
          return _response();
        }),
      ),
    );

    await tester.pumpWidget(
      _testApp(
        BlocProvider.value(
          value: cubit,
          child: const ResetPasswordScreen(email: 'user@example.test'),
        ),
      ),
    );

    final fields = find.byType(TextFormField);
    tester.widget<Pinput>(find.byType(Pinput)).controller!.text = '588164';
    await tester.enterText(fields.at(0), 'short');
    await tester.enterText(fields.at(1), 'short');
    await tester.tap(find.byType(LoginOrRegisterButton));
    await tester.pump();
    expect(find.text('Use at least 8 characters.'), findsOneWidget);

    await tester.enterText(fields.at(0), 'password8');
    await tester.enterText(fields.at(1), 'different8');
    await tester.tap(find.byType(LoginOrRegisterButton));
    await tester.pump();
    expect(find.text('The passwords do not match.'), findsOneWidget);
    expect(requestCount, 0);
    await cubit.close();
  });

  testWidgets('reset password requires a six-digit OTP', (tester) async {
    var requestCount = 0;
    final cubit = ResetPasswordCubit(
      PasswordRecoveryRepo(
        _apiService((_) async {
          requestCount++;
          return _response();
        }),
      ),
    );

    await tester.pumpWidget(
      _testApp(
        BlocProvider.value(
          value: cubit,
          child: const ResetPasswordScreen(email: 'user@example.test'),
        ),
      ),
    );

    tester.widget<Pinput>(find.byType(Pinput)).controller!.text = '123';
    await tester.pump();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'password8');
    await tester.enterText(fields.at(1), 'password8');
    await tester.tap(find.byType(LoginOrRegisterButton));
    await tester.pump();

    expect(find.text('Enter the complete six-digit code.'), findsOneWidget);
    expect(requestCount, 0);
    await cubit.close();
  });

  testWidgets('expired countdown automatically resends with the saved email', (
    tester,
  ) async {
    final requests = <RequestOptions>[];
    final cubit = ResetPasswordCubit(
      PasswordRecoveryRepo(
        _apiService((options) async {
          requests.add(options);
          return _response();
        }),
      ),
    );

    await tester.pumpWidget(
      _testApp(
        BlocProvider.value(
          value: cubit,
          child: const ResetPasswordScreen(email: 'user@example.test'),
        ),
      ),
    );

    expect(find.text('05:00'), findsOneWidget);
    await tester.pump(const Duration(seconds: 300));
    await tester.pump(const Duration(milliseconds: 250));

    expect(requests, hasLength(1));
    expect(requests.single.uri.path, '/api/v1/auth/forgot-password');
    expect(_decodeBody(requests.single.data), {'email': 'user@example.test'});
    expect(find.text('05:00'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await cubit.close();
  });

  testWidgets('expired reset code blocks submission until resend succeeds', (
    tester,
  ) async {
    final resendResponse = Completer<ResponseBody>();
    final requestStarted = Completer<void>();
    final requests = <RequestOptions>[];
    final cubit = ResetPasswordCubit(
      PasswordRecoveryRepo(
        _apiService((options) {
          requests.add(options);
          if (!requestStarted.isCompleted) requestStarted.complete();
          return resendResponse.future;
        }),
      ),
    );

    await tester.pumpWidget(
      _testApp(
        BlocProvider.value(
          value: cubit,
          child: const ResetPasswordScreen(email: 'user@example.test'),
        ),
      ),
    );
    final fields = find.byType(TextFormField);
    tester.widget<Pinput>(find.byType(Pinput)).controller!.text = '123456';
    await tester.enterText(fields.at(0), 'Password123');
    await tester.enterText(fields.at(1), 'Password123');
    await tester.pump(const Duration(seconds: 300));
    await requestStarted.future;
    await tester.pump();

    expect(
      find.text(
        'The verification timer has ended. Request a new code to continue.',
      ),
      findsOneWidget,
    );
    expect(
      tester
          .widget<LoginOrRegisterButton>(find.byType(LoginOrRegisterButton))
          .onPressed,
      isNull,
    );
    await tester.tap(find.byType(LoginOrRegisterButton));
    await tester.pump();
    expect(requests, hasLength(1));

    resendResponse.complete(_response());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('05:00'), findsOneWidget);
    expect(
      find.text(
        'The verification timer has ended. Request a new code to continue.',
      ),
      findsNothing,
    );
    expect(
      tester
          .widget<LoginOrRegisterButton>(find.byType(LoginOrRegisterButton))
          .onPressed,
      isNotNull,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await cubit.close();
  });

  testWidgets(
    'failed automatic resend exposes a retry without resending twice',
    (tester) async {
      var requestCount = 0;
      final cubit = ResetPasswordCubit(
        PasswordRecoveryRepo(
          _apiService((_) async {
            requestCount++;
            if (requestCount == 1) {
              return _errorResponse();
            }
            return _response();
          }),
        ),
      );

      await tester.pumpWidget(
        _testApp(
          BlocProvider.value(
            value: cubit,
            child: const ResetPasswordScreen(email: 'user@example.test'),
          ),
        ),
      );

      await tester.pump(const Duration(seconds: 300));
      await tester.pump(const Duration(milliseconds: 250));
      expect(requestCount, 1);
      expect(find.text('Resend code'), findsOneWidget);

      await tester.tap(find.text('Resend code'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(requestCount, 2);
      expect(find.text('05:00'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await cubit.close();
    },
  );
}

Widget _testApp(Widget home, {Locale locale = const Locale('en')}) {
  return ScreenUtilInit(
    designSize: const Size(428, 875),
    child: MaterialApp(
      locale: locale,
      localizationsDelegates: const [
        S.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: S.delegate.supportedLocales,
      home: home,
    ),
  );
}

ApiService _apiService(Future<ResponseBody> Function(RequestOptions) callback) {
  final dio = Dio(BaseOptions(baseUrl: 'https://test.invalid/api/v1/'))
    ..httpClientAdapter = _CallbackAdapter(callback);
  return ApiService(dio);
}

ResponseBody _response() => ResponseBody.fromString(
  '{"message":"ok"}',
  200,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

ResponseBody _errorResponse() => ResponseBody.fromString(
  '{"detail":"unavailable"}',
  503,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

Object? _decodeBody(Object? body) {
  if (body is String) return jsonDecode(body);
  return body;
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
