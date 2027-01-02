import 'dart:convert';
import 'dart:typed_data';

import 'package:egypto/features/admin/presentation/screens/admin_home_screen.dart';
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

    final image = tester.widget<Image>(find.byType(Image));
    expect(image.fit, BoxFit.contain);
    expect(image.width, double.infinity);
    expect(find.byType(InkWell), findsOneWidget);
    tester.widget<InkWell>(find.byType(InkWell)).onTap?.call();
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.byType(InteractiveViewer), findsOneWidget);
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

  testWidgets('empty receipt bytes show an image error state', (tester) async {
    await tester.pumpWidget(
      _app(
        AdminPaymentReceiptDocument(
          label: 'Receipt',
          bytes: Uint8List(0),
          contentType: 'image/png',
        ),
      ),
    );

    expect(
      find.text('Could not load this image. Check your connection and retry.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'approval dialog owns and safely disposes its amount controller',
    (tester) async {
      double? approvedAmount;
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                approvedAmount = await showDialog<double>(
                  context: context,
                  builder: (_) => const AdminPaymentApprovalDialog(),
                );
              },
              child: const Text('Open approval'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open approval'));
      await tester.pumpAndSettle();
      expect(find.byType(TextFormField), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), '0');
      await tester.tap(find.text('Approve'));
      await tester.pump();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Enter a valid amount.'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), '١٢٣٫٤٥');
      await tester.tap(find.text('Approve'));
      await tester.pumpAndSettle();

      expect(approvedAmount, 123.45);
      expect(find.byType(AlertDialog), findsNothing);
    },
  );

  testWidgets(
    'parent rebuild while approval dialog is open is lifecycle-safe',
    (tester) async {
      StateSetter? rebuildParent;
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, setState) {
              rebuildParent = setState;
              return TextButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => const AdminPaymentApprovalDialog(),
                ),
                child: const Text('Open approval'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Open approval'));
      await tester.pumpAndSettle();
      rebuildParent?.call(() {});
      await tester.pump();
      expect(find.byType(AlertDialog), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
    },
  );

  testWidgets('payment rejection dialog validates and dismisses safely', (
    tester,
  ) async {
    String? reason;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              reason = await showDialog<String>(
                context: context,
                builder: (_) => const AdminPaymentRejectionDialog(),
              );
            },
            child: const Text('Reject payment'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Reject payment'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '   ');
    await tester.tap(find.widgetWithText(FilledButton, 'Reject'));
    await tester.pump();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('This field is required.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '  Invalid receipt  ');
    await tester.tap(find.widgetWithText(FilledButton, 'Reject'));
    await tester.pumpAndSettle();
    expect(reason, 'Invalid receipt');
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets(
    'repeated rejection dialog rebuilds do not duplicate GlobalKeys',
    (tester) async {
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => const AdminPaymentRejectionDialog(),
              ),
              child: const Text('Reject payment'),
            ),
          ),
        ),
      );

      for (var attempt = 0; attempt < 3; attempt++) {
        await tester.tap(find.text('Reject payment'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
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
