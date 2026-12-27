import 'package:dio/dio.dart';
import 'package:egypto/core/di/dependency_injection.dart';
import 'package:egypto/core/networking/api_service.dart';
import 'package:egypto/core/theming/app_theme.dart';
import 'package:egypto/features/bookings/data/models/booking_models.dart';
import 'package:egypto/features/bookings/data/repository/booking_repository.dart';
import 'package:egypto/features/bookings/presentation/cubit/host_bookings_cubit.dart';
import 'package:egypto/features/bookings/presentation/screens/host_bookings_screen.dart';
import 'package:egypto/features/my_account/data/models/user_profile_model.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() async => getIt.reset());

  testWidgets('decision actions appear only for Pending host bookings', (
    tester,
  ) async {
    for (final status in [
      'Pending',
      'AwaitingPayment',
      'PendingPaymentReview',
      'Expired',
      'Confirmed',
      'Rejected',
      'Cancelled',
    ]) {
      await getIt.reset();
      final repository = _HostBookingsRepo()
        ..page = _page([_request(status.toLowerCase(), status: status)]);
      getIt.registerFactory<HostBookingsCubit>(
        () => HostBookingsCubit(repository),
      );

      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      await tester.pumpWidget(_app());
      await tester.pumpAndSettle();

      final isHostVisible =
          status != 'AwaitingPayment' && status != 'PendingPaymentReview';
      expect(
        find.text('Property ${status.toLowerCase()}'),
        isHostVisible ? findsOneWidget : findsNothing,
      );
      expect(
        find.text('Accept'),
        status == 'Pending' ? findsOneWidget : findsNothing,
      );
      expect(
        find.text('Reject'),
        status == 'Pending' ? findsOneWidget : findsNothing,
      );
    }
  });
}

Widget _app() => ScreenUtilInit(
  designSize: const Size(390, 844),
  builder: (context, child) => MaterialApp(
    locale: const Locale('en'),
    theme: AppTheme.lightTheme,
    localizationsDelegates: const [
      S.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: S.delegate.supportedLocales,
    home: const HostBookingsScreen(
      profile: UserProfileModel(
        firstName: 'Host',
        lastName: 'User',
        email: 'host@example.test',
        isHost: true,
      ),
    ),
  ),
);

HostBookingPage _page(List<HostBookingRequest> items) => HostBookingPage(
  items: items,
  totalCount: items.length,
  pageNumber: 1,
  pageSize: 20,
  totalPages: 1,
  hasNextPage: false,
  hasPreviousPage: false,
);

class _HostBookingsRepo extends BookingRepository {
  _HostBookingsRepo() : super(ApiService(Dio()));

  HostBookingPage? page;

  @override
  Future<HostBookingPage> getHostBookings({
    required int pageNumber,
    required int pageSize,
    String? status,
  }) async => page!;
}

HostBookingRequest _request(String id, {required String status}) =>
    HostBookingRequest(
      id: id,
      guestName: 'Guest',
      propertyTitle: 'Property $id',
      status: status,
    );
