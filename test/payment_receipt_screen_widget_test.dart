import 'package:dio/dio.dart';
import 'package:egypto/core/networking/api_service.dart';
import 'package:egypto/features/bookings/data/models/booking_models.dart';
import 'package:egypto/features/bookings/data/repository/booking_repository.dart';
import 'package:egypto/features/bookings/presentation/cubit/guest_booking_cubit.dart';
import 'package:egypto/features/bookings/presentation/screens/payment_receipt_screen.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows remaining receipt attempts and permits an eligible retry', (
    tester,
  ) async {
    final booking = BookingDetails(
      id: 'booking-123',
      propertyId: 'property-123',
      propertyTitle: 'Apartment',
      status: 'AwaitingPayment',
      receiptAttempts: 1,
      expiresAt: DateTime.now().add(const Duration(minutes: 5)),
      resubmissionAllowed: true,
    );

    await tester.pumpWidget(_receiptApp(booking));
    await tester.pumpAndSettle();

    expect(find.text('1 receipt attempt remaining'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Submit receipt'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Submit receipt'), findsOneWidget);
    final submit = tester.widget<FilledButton>(find.byType(FilledButton).last);
    expect(submit.onPressed, isNotNull);
  });

  testWidgets('blocks and explains an expired receipt payment window', (
    tester,
  ) async {
    final booking = BookingDetails(
      id: 'booking-123',
      propertyId: 'property-123',
      propertyTitle: 'Apartment',
      status: 'AwaitingPayment',
      receiptAttempts: 1,
      expiresAt: DateTime.now().subtract(const Duration(minutes: 1)),
      resubmissionAllowed: true,
    );

    await tester.pumpWidget(_receiptApp(booking));
    await tester.pumpAndSettle();

    expect(find.text('Payment window expired'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Submit receipt'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Submit receipt'), findsOneWidget);
    final submit = tester.widget<FilledButton>(find.byType(FilledButton).last);
    expect(submit.onPressed, isNull);
  });

  testWidgets('shows exact amount and copies the backend payment destination', (
    tester,
  ) async {
    String? copiedText;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copiedText = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    final booking = BookingDetails(
      id: 'booking-123',
      propertyId: 'property-123',
      propertyTitle: 'Apartment',
      financialSnapshot: const BookingFinancialSnapshot(grossAmount: 1234.5),
      instapayLink: 'https://ipn.eg/backend-destination',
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
          home: BlocProvider(
            create: (_) =>
                BookingDetailsCubit(_ReceiptBookingRepository(booking))
                  ..load(booking.id),
            child: PaymentReceiptScreen(booking: booking),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Gross amount: 1234.50 EGP'), findsOneWidget);
    expect(find.text('https://ipn.eg/backend-destination'), findsOneWidget);
    await tester.tap(find.byTooltip('Copy InstaPay address'));
    await tester.pump();

    expect(copiedText, 'https://ipn.eg/backend-destination');
    expect(find.text('InstaPay address copied.'), findsOneWidget);
  });
}

Widget _receiptApp(BookingDetails booking) => ScreenUtilInit(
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
    home: BlocProvider(
      create: (_) =>
          BookingDetailsCubit(_ReceiptBookingRepository(booking))
            ..load(booking.id),
      child: PaymentReceiptScreen(booking: booking),
    ),
  ),
);

class _ReceiptBookingRepository extends BookingRepository {
  _ReceiptBookingRepository(this.booking) : super(ApiService(Dio()));

  final BookingDetails booking;

  @override
  Future<BookingDetails> getBookingDetails(String bookingId) async => booking;
}
