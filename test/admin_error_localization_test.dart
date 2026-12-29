import 'package:egypto/core/networking/api_error_handler.dart';
import 'package:egypto/features/admin/presentation/screens/admin_home_screen.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Admin 429 feedback uses the parsed Retry-After duration', (
    tester,
  ) async {
    const error = AppException(
      errorType: AppErrorType.rateLimited,
      code: AppErrorCode.rateLimited,
      message: 'Too many requests.',
      retryAfterSeconds: 37,
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: const [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: S.delegate.supportedLocales,
        home: Builder(
          builder: (context) =>
              Text(adminErrorMessage(context, error, 'Fallback')),
        ),
      ),
    );

    expect(
      find.text(
        'Too many requests. Please wait 37 seconds before trying again.',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'Too many requests. Please wait 60 seconds before trying again.',
      ),
      findsNothing,
    );
  });

  testWidgets('Admin 429 feedback has a localized fallback duration', (
    tester,
  ) async {
    const error = AppException(
      errorType: AppErrorType.rateLimited,
      message: 'Too many requests.',
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: const [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: S.delegate.supportedLocales,
        home: Builder(
          builder: (context) =>
              Text(adminErrorMessage(context, error, 'Fallback')),
        ),
      ),
    );

    expect(
      find.text(
        'Too many requests. Please wait 60 seconds before trying again.',
      ),
      findsOneWidget,
    );
  });
}
