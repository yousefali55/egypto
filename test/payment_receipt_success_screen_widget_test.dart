import 'package:egypto/features/bookings/data/models/booking_models.dart';
import 'package:egypto/features/bookings/presentation/screens/payment_receipt_success_screen.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('confirms receipt review without marking booking confirmed', (
    tester,
  ) async {
    var openedBookings = false;
    final booking = BookingDetails(
      id: 'booking-123',
      propertyId: 'property-123',
      propertyTitle: 'Apartment',
      checkInDate: DateTime(2027, 1, 15),
      checkOutDate: DateTime(2027, 1, 20),
      financialSnapshot: const BookingFinancialSnapshot(grossAmount: 500),
    );

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(428, 875),
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: S.delegate.supportedLocales,
          home: PaymentReceiptSuccessScreen(
            booking: booking,
            onOpenBookings: () => openedBookings = true,
          ),
        ),
      ),
    );

    expect(find.text('Payment receipt uploaded successfully'), findsOneWidget);
    expect(
      find.text(
        'Your booking is now awaiting payment review by the administration.',
      ),
      findsOneWidget,
    );
    expect(find.text('Confirmed'), findsNothing);
    expect(find.text('booking-123'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Go to my bookings'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Go to my bookings'));
    expect(openedBookings, isTrue);
  });
}
