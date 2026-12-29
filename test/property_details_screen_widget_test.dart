import 'dart:async';

import 'package:dio/dio.dart';
import 'package:egypto/core/di/dependency_injection.dart';
import 'package:egypto/core/navigation/app_route_observer.dart';
import 'package:egypto/core/networking/api_service.dart';
import 'package:egypto/core/theming/app_colors.dart';
import 'package:egypto/core/theming/app_theme.dart';
import 'package:egypto/core/widgets/egypto_loading.dart';
import 'package:egypto/features/bookings/data/models/booking_models.dart';
import 'package:egypto/features/bookings/data/models/property_details.dart';
import 'package:egypto/features/bookings/data/repository/booking_repository.dart';
import 'package:egypto/features/bookings/presentation/cubit/guest_booking_cubit.dart';
import 'package:egypto/features/bookings/presentation/screens/property_details_screen.dart';
import 'package:egypto/features/home/data/models/search_properties_page.dart';
import 'package:egypto/features/my_account/data/models/user_profile_model.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late _BookingRepository repository;
  late GuestBookingCubit cubit;

  setUp(() async {
    await getIt.reset();
    repository = _BookingRepository();
    cubit = GuestBookingCubit(repository);
    getIt.registerFactory<GuestBookingCubit>(() => cubit);
  });

  tearDown(() async => getIt.reset());

  testWidgets('booking request shows a blocking loading state', (tester) async {
    repository.createCompleter = Completer<BookingDetails>();
    await tester.pumpWidget(_app());
    await tester.pump();
    await tester.pump();

    final request = cubit.createBooking(
      propertyId: 'property-1',
      checkInDate: DateTime(2026, 11, 10),
      checkOutDate: DateTime(2026, 11, 15),
    );
    await tester.pump();
    await tester.pump();

    expect(cubit.state, isA<BookingCreating>());
    final overlay = tester.widget<EgyptoLoadingOverlay>(
      find.byType(EgyptoLoadingOverlay),
    );
    expect(overlay.isLoading, isTrue);
    expect(find.byType(EgyptoLoadingScreen), findsOneWidget);

    repository.createCompleter!.complete(_booking());
    await request;
    await tester.pump();

    expect(find.byType(EgyptoLoadingOverlay), findsNothing);
  });

  testWidgets(
    'new booking confirmation offers payment instead of host review',
    (tester) async {
      await tester.pumpWidget(_app());
      await tester.pumpAndSettle();

      await cubit.createBooking(
        propertyId: 'property-1',
        checkInDate: DateTime(2026, 11, 10),
        checkOutDate: DateTime(2026, 11, 15),
      );
      await tester.pumpAndSettle();

      expect(find.text('إتمام الدفع'), findsOneWidget);
      expect(find.text('حجزك بانتظار قرار المضيف.'), findsNothing);
    },
  );

  testWidgets('DatesUnavailable 409 uses the Arabic booking message', (
    tester,
  ) async {
    repository.createError = const BookingApiException(
      code: 'DatesUnavailable',
      statusCode: 409,
    );
    await tester.pumpWidget(_app());
    await tester.pump();
    await tester.pump();

    await cubit.createBooking(
      propertyId: 'property-1',
      checkInDate: DateTime(2026, 11, 10),
      checkOutDate: DateTime(2026, 11, 15),
    );
    await tester.pumpAndSettle();

    expect(cubit.state, isA<BookingFlowFailure>());
    expect(
      (cubit.state as BookingFlowFailure).error,
      isA<BookingApiException>(),
    );
    await tester.scrollUntilVisible(
      find.text('لم تعد هذه التواريخ متاحة. اختر مدة أخرى.'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.text('لم تعد هذه التواريخ متاحة. اختر مدة أخرى.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'availability calendar distinguishes dark unavailable and red confirmed dates',
    (tester) async {
      final now = DateTime.now();
      final unavailableDay = now.day < 28 ? now.day + 2 : now.day - 2;
      final confirmedDay = now.day;
      repository.unavailableDates = {
        DateTime(now.year, now.month, unavailableDay),
      };
      repository.confirmedDates = {DateTime(now.year, now.month, confirmedDay)};
      await tester.pumpWidget(_app());
      await tester.pumpAndSettle();

      final dateText = find.text('$unavailableDay');
      final inkWell = tester.widget<InkWell>(
        find.ancestor(of: dateText, matching: find.byType(InkWell)).first,
      );
      expect(inkWell.onTap, isNull);

      final container = tester.widget<Container>(
        find.ancestor(of: dateText, matching: find.byType(Container)).first,
      );
      final decoration = container.decoration as BoxDecoration;
      expect(decoration.color, AppColors.darkGlow.withValues(alpha: 0.18));

      final confirmedText = find.text('$confirmedDay');
      final confirmedInk = tester.widget<InkWell>(
        find.ancestor(of: confirmedText, matching: find.byType(InkWell)).first,
      );
      expect(confirmedInk.onTap, isNull);
      final confirmedContainer = tester.widget<Container>(
        find
            .ancestor(of: confirmedText, matching: find.byType(Container))
            .first,
      );
      final confirmedDecoration =
          confirmedContainer.decoration as BoxDecoration;
      expect(
        confirmedDecoration.color,
        Theme.of(tester.element(confirmedText)).colorScheme.error
            .withValues(alpha: 0.16),
      );
    },
  );

  testWidgets('property gallery uses server image order and media URLs', (
    tester,
  ) async {
    repository.propertyImages = const [
      PropertyDetailsImage(
        id: 'first',
        url: '/api/v1/media/properties/property-1/first.jpg',
        displayOrder: 0,
        isCover: true,
      ),
      PropertyDetailsImage(
        id: 'second',
        url: '/api/v1/media/properties/property-1/second.jpg',
        displayOrder: 1,
        isCover: false,
      ),
    ];
    await tester.pumpWidget(_app());
    await tester.pump();

    final gallery = find.byType(PageView).first;
    final pageView = tester.widget<PageView>(gallery);
    expect(pageView.scrollDirection, Axis.horizontal);

    final children = pageView.childrenDelegate as SliverChildListDelegate;
    final networkImages = children.children
        .whereType<Image>()
        .map((image) => image.image)
        .whereType<NetworkImage>()
        .map((image) => image.url)
        .toList();
    expect(networkImages, [
      'https://api.egyptoasset.com/api/v1/media/properties/property-1/first.jpg',
      'https://api.egyptoasset.com/api/v1/media/properties/property-1/second.jpg',
    ]);
  });

  testWidgets(
    'availability load failure shows load error instead of blocking as dates unavailable',
    (tester) async {
      repository.availabilityError = const FormatException(
        'Malformed availability',
      );
      await tester.pumpWidget(_app());
      await tester.pumpAndSettle();

      expect(find.text('تعذر تحميل بيانات الإتاحة.'), findsOneWidget);
    },
  );

  testWidgets('availability refreshes when returning to property details', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    expect(repository.availabilityCalls, 1);

    final context = tester.element(find.byType(PropertyDetailsScreen));
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('Another screen')),
      ),
    );
    await tester.pumpAndSettle();
    Navigator.of(context).pop();
    await tester.pumpAndSettle();

    expect(repository.availabilityCalls, 2);
  });

  testWidgets('a Host cannot start a booking for their own property', (
    tester,
  ) async {
    repository.propertyHostId = 'host-1';
    await tester.pumpWidget(
      _app(
        profile: const UserProfileModel(
          id: 'host-1',
          firstName: 'Host',
          lastName: 'User',
          email: 'host@example.test',
          isHost: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('لا يمكنك حجز عقارك الخاص.'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('لا يمكنك حجز عقارك الخاص.'), findsOneWidget);
    expect(repository.createCalls, 0);
  });

  testWidgets(
    'self-booking authorization errors have specific Arabic feedback',
    (tester) async {
      repository.createError = const BookingApiException(
        code: 'CannotBookOwnProperty',
        statusCode: 403,
      );
      await tester.pumpWidget(_app());
      await tester.pumpAndSettle();

      await cubit.createBooking(
        propertyId: 'property-1',
        checkInDate: DateTime(2026, 11, 10),
        checkOutDate: DateTime(2026, 11, 15),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('لا يمكنك حجز عقارك الخاص.'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('لا يمكنك حجز عقارك الخاص.'), findsOneWidget);
    },
  );
}

Widget _app({UserProfileModel? profile}) => ScreenUtilInit(
  designSize: const Size(390, 844),
  builder: (context, child) => MaterialApp(
    navigatorObservers: [appRouteObserver],
    locale: const Locale('ar'),
    theme: AppTheme.lightTheme,
    localizationsDelegates: const [
      S.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: S.delegate.supportedLocales,
    home: PropertyDetailsScreen(
      property: const SearchProperty(
        id: 'property-1',
        title: 'Waterfront apartment',
        nightlyPrice: 150,
        city: 'Cairo',
        coverImageUrl: null,
      ),
      profile:
          profile ??
          const UserProfileModel(
            firstName: 'Guest',
            lastName: 'User',
            email: 'guest@example.test',
            identityVerificationStatus: 'Verified',
          ),
      onProfileChanged: (_) {},
    ),
  ),
);

class _BookingRepository extends BookingRepository {
  _BookingRepository() : super(ApiService(Dio()));

  Completer<BookingDetails>? createCompleter;
  Object? createError;
  Set<DateTime> unavailableDates = const {};
  Set<DateTime> confirmedDates = const {};
  Object? availabilityError;
  int availabilityCalls = 0;
  String? propertyHostId;
  int createCalls = 0;
  List<PropertyDetailsImage> propertyImages = const [];

  @override
  Future<PropertyDetails> getProperty(String propertyId) async =>
      PropertyDetails(
        id: 'property-1',
        title: 'Waterfront apartment',
        hostId: propertyHostId,
        images: propertyImages,
      );

  @override
  Future<PropertyAvailability> getPropertyAvailability({
    required String propertyId,
    required int month,
    required int year,
  }) async {
    availabilityCalls++;
    final error = availabilityError;
    if (error != null) throw error;
    return PropertyAvailability(
      propertyId: propertyId,
      month: month,
      year: year,
      unavailableDates: unavailableDates,
      confirmedDates: confirmedDates,
    );
  }

  @override
  Future<BookingDetails> createBooking({
    required String propertyId,
    required DateTime checkInDate,
    required DateTime checkOutDate,
  }) async {
    createCalls++;
    final completer = createCompleter;
    if (completer != null) return completer.future;
    final error = createError;
    if (error != null) throw error;
    return _booking();
  }
}

BookingDetails _booking() => const BookingDetails(
  id: 'booking-1',
  propertyId: 'property-1',
  propertyTitle: 'Waterfront apartment',
  status: 'AwaitingPayment',
);
