import 'dart:convert';
import 'dart:typed_data';

import 'package:egypto/features/admin/presentation/widgets/admin_document_image.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('binary image receipt opens an in-app preview', (tester) async {
    final bytes = Uint8List.fromList(
      base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jf5sAAAAASUVORK5CYII=',
      ),
    );
    await tester.pumpWidget(
      _app(
        AdminPaymentReceiptDocument(
          label: 'Receipt',
          bytes: bytes,
          contentType: 'image/png',
        ),
      ),
    );

    expect(find.byType(Image), findsOneWidget);
    await tester.tap(find.byType(GestureDetector).first);
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
  });

  testWidgets(
    'unsupported binary receipt content type is not rendered as image',
    (tester) async {
      await tester.pumpWidget(
        _app(
          AdminPaymentReceiptDocument(
            label: 'Receipt',
            bytes: Uint8List.fromList([0x25, 0x50, 0x44, 0x46]),
            contentType: 'application/pdf',
          ),
        ),
      );

      expect(
        find.text('This receipt format cannot be previewed in the app.'),
        findsOneWidget,
      );
      expect(find.byType(Image), findsNothing);
    },
  );
}

Widget _app(Widget child) => MaterialApp(
  locale: const Locale('en'),
  localizationsDelegates: const [
    S.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: S.delegate.supportedLocales,
  home: Scaffold(body: child),
);
