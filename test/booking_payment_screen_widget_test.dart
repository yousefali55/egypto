import 'package:egypto/features/bookings/data/models/booking_models.dart';
import 'package:egypto/features/bookings/presentation/screens/booking_payment_screen.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows booking details and opens the returned QR payment URL', (
    tester,
  ) async {
    Uri? openedUri;
    final booking = _booking(
      qrCodeUrl: 'https://ipn.eg/qr-payment',
      instapayUsername: 'https://ipn.eg/username-payment',
    );

    await tester.pumpWidget(
      _app(
        BookingPaymentScreen(
          booking: booking,
          profile: null,
          externalPaymentLauncher: (uri) async {
            openedUri = uri;
            return true;
          },
        ),
      ),
    );

    expect(
      find.text(
        'Your booking was created. Payment is required before it can be sent for review.',
      ),
      findsOneWidget,
    );
    expect(find.text('500.00 EGP'), findsOneWidget);
    expect(find.text('Jan 15, 2027'), findsOneWidget);
    expect(find.text('Jan 20, 2027'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Pay with InstaPay'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Pay with InstaPay'));
    await tester.pump();

    expect(openedUri, Uri.parse('https://ipn.eg/qr-payment'));
  });

  testWidgets('does not construct or launch an invalid payment URL', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        BookingPaymentScreen(
          booking: _booking(
            qrCodeUrl: 'not-a-url',
            instapayUsername: 'also-not-a-url',
          ),
          profile: null,
          externalPaymentLauncher: (_) async => fail('must not be called'),
        ),
      ),
    );

    await tester.scrollUntilVisible(
      find.text('Pay with InstaPay'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Pay with InstaPay'),
    );
    expect(button.onPressed, isNull);
    await tester.scrollUntilVisible(
      find.text('The server did not provide a valid InstaPay payment URL.'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    expect(
      find.text('The server did not provide a valid InstaPay payment URL.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'falls back to the returned username URL and reports launch errors',
    (tester) async {
      Uri? openedUri;
      await tester.pumpWidget(
        _app(
          BookingPaymentScreen(
            booking: _booking(
              qrCodeUrl: 'not-a-url',
              instapayUsername: 'https://ipn.eg/username-payment',
            ),
            profile: null,
            externalPaymentLauncher: (uri) async {
              openedUri = uri;
              return false;
            },
          ),
        ),
      );

      await tester.scrollUntilVisible(
        find.text('Pay with InstaPay'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Pay with InstaPay'));
      await tester.pump();

      expect(openedUri, Uri.parse('https://ipn.eg/username-payment'));
      expect(
        find.text('Could not open InstaPay. Please try again.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('disables payment and receipt actions after the deadline', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        BookingPaymentScreen(
          booking: _booking(
            status: 'AwaitingPayment',
            expiresAt: DateTime.now().subtract(const Duration(seconds: 1)),
            qrCodeUrl: 'https://ipn.eg/payment',
          ),
          profile: null,
        ),
      ),
    );

    await tester.scrollUntilVisible(
      find.text('Pay with InstaPay'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Pay with InstaPay'),
          )
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<OutlinedButton>(
            find.widgetWithText(OutlinedButton, "I've paid, upload receipt"),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets('shows the Arabic payment screen in the Arabic locale', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        BookingPaymentScreen(booking: _booking(), profile: null),
        locale: const Locale('ar'),
      ),
    );

    expect(find.text('الدفع عبر إنستاباي'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('ادفع باستخدام إنستاباي'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('ادفع باستخدام إنستاباي'), findsOneWidget);
    expect(find.byType(Directionality), findsWidgets);
  });
}

BookingDetails _booking({
  String? qrCodeUrl,
  String? instapayUsername,
  String? status,
  DateTime? expiresAt,
}) => BookingDetails(
  id: 'booking-123',
  propertyId: 'property-123',
  propertyTitle: 'Apartment',
  checkInDate: DateTime(2027, 1, 15),
  checkOutDate: DateTime(2027, 1, 20),
  status: status,
  expiresAt: expiresAt,
  financialSnapshot: const BookingFinancialSnapshot(grossAmount: 500),
  qrCodeUrl: qrCodeUrl,
  instapayUsername: instapayUsername,
);

Widget _app(Widget home, {Locale locale = const Locale('en')}) =>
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
        home: home,
      ),
    );
