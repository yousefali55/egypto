import 'package:dio/dio.dart';
import 'package:egypto/core/di/dependency_injection.dart';
import 'package:egypto/core/networking/api_service.dart';
import 'package:egypto/core/theming/app_theme.dart';
import 'package:egypto/features/bookings/data/models/booking_models.dart';
import 'package:egypto/features/bookings/data/repository/booking_repository.dart';
import 'package:egypto/features/bookings/presentation/cubit/guest_booking_cubit.dart';
import 'package:egypto/features/bookings/presentation/screens/guest_bookings_screen.dart';
import 'package:egypto/features/bookings/presentation/screens/payment_receipt_screen.dart';
import 'package:egypto/features/my_account/data/models/user_profile_model.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() async => getIt.reset());

  testWidgets('unauthenticated guest sees login-required bookings state', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const GuestBookingsScreen(profile: null)));

    expect(find.text('Sign in to view your bookings'), findsOneWidget);
    expect(
      find.text('Sign in to view and manage your bookings.'),
      findsOneWidget,
    );
    expect(find.text('Login'), findsOneWidget);
  });

  testWidgets('authenticated guest with no bookings sees empty state', (
    tester,
  ) async {
    getIt.registerFactory<GuestBookingsCubit>(
      () => GuestBookingsCubit(_EmptyBookingRepository()),
    );

    await tester.pumpWidget(
      _app(
        const GuestBookingsScreen(
          profile: UserProfileModel(
            id: 'guest-id',
            firstName: 'Guest',
            lastName: 'User',
            email: 'guest@example.test',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No bookings yet'), findsOneWidget);
    expect(
      find.text(
        'Your bookings will appear here once you make your first reservation.',
      ),
      findsOneWidget,
    );
    expect(find.text('Login'), findsNothing);
  });

  testWidgets('rejected receipt shows reason and replacement action', (
    tester,
  ) async {
    getIt.registerFactory<GuestBookingsCubit>(
      () => GuestBookingsCubit(_RejectedBookingRepository()),
    );
    getIt.registerFactory<BookingDetailsCubit>(
      () => BookingDetailsCubit(_RejectedBookingRepository()),
    );

    await tester.pumpWidget(
      _app(
        const GuestBookingsScreen(
          profile: UserProfileModel(
            id: 'guest-id',
            firstName: 'Guest',
            lastName: 'User',
            email: 'guest@example.test',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Receipt rejected'), findsOneWidget);
    expect(find.textContaining('Receipt is unreadable.'), findsOneWidget);
    expect(find.text('Upload New Payment Receipt'), findsOneWidget);

    await tester.tap(find.text('Upload New Payment Receipt'));
    await tester.pumpAndSettle();

    expect(find.byType(PaymentReceiptScreen), findsOneWidget);
  });

  testWidgets('pending-review booking hides replacement action', (
    tester,
  ) async {
    getIt.registerFactory<GuestBookingsCubit>(
      () => GuestBookingsCubit(_PendingReviewBookingRepository()),
    );

    await tester.pumpWidget(
      _app(
        const GuestBookingsScreen(
          profile: UserProfileModel(
            id: 'guest-id',
            firstName: 'Guest',
            lastName: 'User',
            email: 'guest@example.test',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Upload New Payment Receipt'), findsNothing);
  });

  testWidgets('eligible AwaitingPayment card opens payment receipt screen', (
    tester,
  ) async {
    getIt.registerFactory<GuestBookingsCubit>(
      () => GuestBookingsCubit(_AwaitingPaymentRepository()),
    );
    getIt.registerFactory<BookingDetailsCubit>(
      () => BookingDetailsCubit(_AwaitingPaymentRepository()),
    );

    await tester.pumpWidget(
      _app(
        const GuestBookingsScreen(
          profile: UserProfileModel(
            id: 'guest-id',
            firstName: 'Guest',
            lastName: 'User',
            email: 'guest@example.test',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Awaiting apartment'));
    await tester.pumpAndSettle();

    expect(find.byType(PaymentReceiptScreen), findsOneWidget);
    expect(
      tester
          .widget<PaymentReceiptScreen>(find.byType(PaymentReceiptScreen))
          .booking
          .id,
      'booking-awaiting',
    );
  });
}

class _EmptyBookingRepository extends BookingRepository {
  _EmptyBookingRepository() : super(ApiService(Dio()));

  @override
  Future<BookingPage> getGuestBookings({
    required int pageNumber,
    required int pageSize,
  }) async => const BookingPage(
    items: [],
    totalCount: 0,
    pageNumber: 1,
    pageSize: 20,
    totalPages: 0,
    hasNextPage: false,
    hasPreviousPage: false,
  );
}

class _RejectedBookingRepository extends BookingRepository {
  _RejectedBookingRepository() : super(ApiService(Dio()));

  @override
  Future<BookingPage> getGuestBookings({
    required int pageNumber,
    required int pageSize,
  }) async => BookingPage(
    items: [
      BookingDetails(
        id: 'booking-rejected',
        propertyId: 'property-1',
        propertyTitle: 'Rejected apartment',
        status: 'AwaitingPayment',
        paymentReceiptStatus: 'Rejected',
        paymentRejectionReason: 'Receipt is unreadable.',
      ),
    ],
    totalCount: 1,
    pageNumber: 1,
    pageSize: 20,
    totalPages: 1,
    hasNextPage: false,
    hasPreviousPage: false,
  );

  @override
  Future<BookingDetails> getBookingDetails(String bookingId) async =>
      BookingDetails(
        id: bookingId,
        propertyId: 'property-1',
        propertyTitle: 'Rejected apartment',
        status: 'AwaitingPayment',
        paymentReceiptStatus: 'Rejected',
        paymentRejectionReason: 'Receipt is unreadable.',
      );
}

class _PendingReviewBookingRepository extends BookingRepository {
  _PendingReviewBookingRepository() : super(ApiService(Dio()));

  @override
  Future<BookingPage> getGuestBookings({
    required int pageNumber,
    required int pageSize,
  }) async => BookingPage(
    items: [
      BookingDetails(
        id: 'booking-pending',
        propertyId: 'property-1',
        propertyTitle: 'Pending apartment',
        status: 'PendingPaymentReview',
        paymentReceiptStatus: 'PendingPaymentReview',
      ),
    ],
    totalCount: 1,
    pageNumber: 1,
    pageSize: 20,
    totalPages: 1,
    hasNextPage: false,
    hasPreviousPage: false,
  );
}

class _AwaitingPaymentRepository extends BookingRepository {
  _AwaitingPaymentRepository() : super(ApiService(Dio()));

  @override
  Future<BookingPage> getGuestBookings({
    required int pageNumber,
    required int pageSize,
  }) async => BookingPage(
    items: [
      BookingDetails(
        id: 'booking-awaiting',
        propertyId: 'property-1',
        propertyTitle: 'Awaiting apartment',
        status: 'AwaitingPayment',
        paymentReceiptStatus: 'AwaitingReceipt',
        receiptAttempts: 0,
      ),
    ],
    totalCount: 1,
    pageNumber: 1,
    pageSize: 20,
    totalPages: 1,
    hasNextPage: false,
    hasPreviousPage: false,
  );

  @override
  Future<BookingDetails> getBookingDetails(String bookingId) async =>
      BookingDetails(
        id: bookingId,
        propertyId: 'property-1',
        propertyTitle: 'Awaiting apartment',
        status: 'AwaitingPayment',
        paymentReceiptStatus: 'AwaitingReceipt',
        receiptAttempts: 0,
      );
}

Widget _app(Widget home) => ScreenUtilInit(
  designSize: const Size(428, 875),
  child: MaterialApp(
    locale: const Locale('en'),
    theme: AppTheme.lightTheme,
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
