import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:egypto/core/di/dependency_injection.dart';
import 'package:egypto/core/networking/api_service.dart';
import 'package:egypto/features/auth/password_reset/data/repository/password_recovery_repo.dart';
import 'package:egypto/features/auth/password_reset/presentation/cubit/reset_password_cubit.dart';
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
  setUp(() async => getIt.reset());
  tearDown(() async => getIt.reset());

  testWidgets(
    'single-screen password reset preserves leading-zero OTP and returns to login',
    (tester) async {
      final requests = <RequestOptions>[];
      await _openResetFlow(tester, (options) async {
        requests.add(options);
        return _jsonResponse(200, {'message': 'ok'});
      });

      expect(find.byType(ResetPasswordScreen), findsOneWidget);

      tester.widget<Pinput>(find.byType(Pinput)).controller!.text = '000123';
      await tester.pump();

      final passwordFields = find.byType(TextFormField);
      await tester.ensureVisible(passwordFields.at(0));
      await tester.enterText(passwordFields.at(0), 'NewPassword@123');
      await tester.ensureVisible(passwordFields.at(1));
      await tester.enterText(passwordFields.at(1), 'NewPassword@123');
      final resetButton = find.descendant(
        of: find.byType(ResetPasswordScreen),
        matching: find.byType(LoginOrRegisterButton),
      );
      await tester.ensureVisible(resetButton);
      await tester.tap(resetButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(requests, hasLength(1));
      expect(requests.last.method, 'POST');
      expect(requests.last.uri.path, '/api/v1/auth/reset-password');
      expect(_decodeBody(requests.last.data), {
        'email': 'user@example.test',
        'code': '000123',
        'newPassword': 'NewPassword@123',
      });
      expect(find.text('Login'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'invalid reset code stays on reset form and shows localized Arabic error',
    (tester) async {
      final requests = <RequestOptions>[];
      await _openResetFlow(tester, (options) async {
        requests.add(options);
        if (options.uri.path.endsWith('/reset-password')) {
          return _jsonResponse(400, {
            'title': 'InvalidResetCode',
            'status': 400,
            'detail': 'Invalid or expired reset code.',
          });
        }
        return _jsonResponse(200, {'message': 'ok'});
      }, locale: const Locale('ar'));

      tester.widget<Pinput>(find.byType(Pinput)).controller!.text = '000123';
      await tester.pump();

      final passwordFields = find.byType(TextFormField);
      await tester.ensureVisible(passwordFields.at(0));
      await tester.enterText(passwordFields.at(0), 'NewPassword@123');
      await tester.ensureVisible(passwordFields.at(1));
      await tester.enterText(passwordFields.at(1), 'NewPassword@123');
      final resetButton = find.descendant(
        of: find.byType(ResetPasswordScreen),
        matching: find.byType(LoginOrRegisterButton),
      );
      await tester.ensureVisible(resetButton);
      await tester.tap(resetButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(ResetPasswordScreen), findsOneWidget);
      expect(find.text('Login'), findsNothing);
      expect(
        find.text(
          'رمز إعادة تعيين كلمة المرور غير صحيح أو انتهت صلاحيته. يرجى طلب رمز جديد.',
        ),
        findsOneWidget,
      );
      expect(_decodeBody(requests.last.data), {
        'email': 'user@example.test',
        'code': '000123',
        'newPassword': 'NewPassword@123',
      });

      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}

Future<void> _openResetFlow(
  WidgetTester tester,
  Future<ResponseBody> Function(RequestOptions) requestHandler, {
  Locale locale = const Locale('en'),
}) async {
  final dio = Dio(BaseOptions(baseUrl: 'https://test.invalid/api/v1/'))
    ..httpClientAdapter = _CallbackAdapter(requestHandler);
  final apiService = ApiService(dio);
  getIt.registerFactory<ResetPasswordCubit>(
    () => ResetPasswordCubit(PasswordRecoveryRepo(apiService)),
  );

  await tester.pumpWidget(
    ScreenUtilInit(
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
        home: const _LoginRoot(),
      ),
    ),
  );

  await tester.tap(find.text('Login'));
  await _pumpRouteAnimation(tester);
}

Future<void> _pumpRouteAnimation(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

class _LoginRoot extends StatelessWidget {
  const _LoginRoot();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () {
            Navigator.of(context).push<bool>(
              MaterialPageRoute<bool>(
                builder: (_) => BlocProvider(
                  create: (_) => getIt<ResetPasswordCubit>(),
                  child: const ResetPasswordScreen(email: 'user@example.test'),
                ),
              ),
            );
          },
          child: const Text('Login'),
        ),
      ),
    );
  }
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
