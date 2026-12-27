import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:egypto/core/networking/api_service.dart';
import 'package:egypto/features/my_account/data/repository/my_account_repo.dart';
import 'package:egypto/features/my_account/presentation/cubit/change_password_cubit.dart';
import 'package:egypto/features/my_account/screens/change_password_screen.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'password mismatch prevents submission and visibility toggles independently',
    (tester) async {
      final fixture = await _pumpChangePassword(tester, (_) async {
        return _jsonResponse(200, {'message': 'ok'});
      });

      await _openChangePassword(tester);
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Current@123');
      await tester.enterText(fields.at(1), 'NewPassword@123');
      await tester.enterText(fields.at(2), 'Different@123');

      final showButtons = find.byTooltip('Show password');
      expect(showButtons, findsNWidgets(3));
      await tester.tap(showButtons.at(0));
      await tester.pump();
      expect(_obscureValues(tester), [false, true, true]);
      await tester.tap(find.byTooltip('Show password').first);
      await tester.pump();
      expect(_obscureValues(tester), [false, false, true]);
      await tester.tap(find.byTooltip('Show password').first);
      await tester.pump();
      expect(_obscureValues(tester), [false, false, false]);
      expect(
        tester.widget<TextFormField>(fields.at(0)).controller!.text,
        'Current@123',
      );

      await tester.tap(find.byType(FilledButton));
      await tester.pump();

      expect(find.text('The passwords do not match.'), findsOneWidget);
      expect(fixture.requests, isEmpty);
      expect(find.byType(ChangePasswordScreen), findsOneWidget);
      await _disposeFixture(tester, fixture);
    },
  );

  testWidgets(
    'successful change shows localized feedback and returns to profile',
    (tester) async {
      final fixture = await _pumpChangePassword(tester, (_) async {
        return _jsonResponse(200, {'message': 'ok'});
      });

      await _openChangePassword(tester);
      await _enterValidPasswords(tester);
      await tester.tap(find.byType(FilledButton));
      await _pumpTransition(tester);
      await tester.pumpAndSettle();

      expect(fixture.requests, hasLength(1));
      expect(fixture.requests.single.method, 'PUT');
      expect(fixture.requests.single.uri.path, '/api/v1/profile/password');
      expect(fixture.requests.single.data, {
        'currentPassword': 'Current@123',
        'newPassword': 'NewPassword@123',
      });
      expect(fixture.cubit.state, isA<ChangePasswordSuccess>());
      expect(find.byType(ChangePasswordScreen), findsNothing);
      expect(find.text('Password changed successfully.'), findsOneWidget);
      await _disposeFixture(tester, fixture);
    },
  );

  testWidgets('incorrect current password is localized and stays on the form', (
    tester,
  ) async {
    final fixture = await _pumpChangePassword(
      tester,
      (_) async => _jsonResponse(400, {'detail': 'Incorrect current password'}),
      locale: const Locale('ar'),
    );

    await _openChangePassword(tester);
    await _enterValidPasswords(tester);
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(ChangePasswordScreen), findsOneWidget);
    expect(find.text('كلمة المرور الحالية غير صحيحة.'), findsOneWidget);
    expect(fixture.requests, hasLength(1));
    await _disposeFixture(tester, fixture);
  });

  testWidgets(
    'unauthorized response stays on form with localized session error',
    (tester) async {
      final fixture = await _pumpChangePassword(
        tester,
        (_) async => _jsonResponse(401, {
          'title': 'Unauthorized',
          'status': 401,
          'detail': 'Unauthorized',
        }),
      );

      await _openChangePassword(tester);
      await _enterValidPasswords(tester);
      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(ChangePasswordScreen), findsOneWidget);
      expect(
        find.text('Your session has expired. Please sign in again.'),
        findsOneWidget,
      );
      await _disposeFixture(tester, fixture);
    },
  );
}

List<bool> _obscureValues(WidgetTester tester) => [
  for (final field in tester.widgetList<TextField>(find.byType(TextField)))
    field.obscureText,
];

Future<void> _openChangePassword(WidgetTester tester) async {
  await tester.tap(find.text('Profile'));
  await tester.pumpAndSettle();
}

Future<void> _enterValidPasswords(WidgetTester tester) async {
  final fields = find.byType(TextFormField);
  await tester.enterText(fields.at(0), 'Current@123');
  await tester.enterText(fields.at(1), 'NewPassword@123');
  await tester.enterText(fields.at(2), 'NewPassword@123');
}

Future<_ChangePasswordFixture> _pumpChangePassword(
  WidgetTester tester,
  Future<ResponseBody> Function(RequestOptions) requestHandler, {
  Locale locale = const Locale('en'),
}) async {
  final requests = <RequestOptions>[];
  final dio = Dio(BaseOptions(baseUrl: 'https://test.invalid/api/v1/'))
    ..httpClientAdapter = _CallbackAdapter((options) async {
      requests.add(options);
      return requestHandler(options);
    });
  final cubit = ChangePasswordCubit(MyAccountRepo(ApiService(dio)));
  final fixture = _ChangePasswordFixture(cubit, requests);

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
        home: _ProfileRoot(cubit: cubit),
      ),
    ),
  );
  return fixture;
}

Future<void> _pumpTransition(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _disposeFixture(
  WidgetTester tester,
  _ChangePasswordFixture fixture,
) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await fixture.cubit.close();
}

class _ChangePasswordFixture {
  const _ChangePasswordFixture(this.cubit, this.requests);

  final ChangePasswordCubit cubit;
  final List<RequestOptions> requests;
}

class _ProfileRoot extends StatelessWidget {
  const _ProfileRoot({required this.cubit});

  final ChangePasswordCubit cubit;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () async {
            final changed = await Navigator.of(context).push<bool>(
              MaterialPageRoute<bool>(
                builder: (_) => BlocProvider.value(
                  value: cubit,
                  child: const ChangePasswordScreen(),
                ),
              ),
            );
            if (context.mounted && changed == true) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(S.of(context).changePasswordSuccess)),
              );
            }
          },
          child: const Text('Profile'),
        ),
      ),
    );
  }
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
