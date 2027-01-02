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
import 'package:egypto/features/bookings/presentation/screens/property_location_map_viewer.dart';
import 'package:egypto/features/home/data/models/search_properties_page.dart';
import 'package:egypto/features/location/data/models/location_place.dart';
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

  test(
    'property details model maps API location, capacity, and Host fields',
    () {
      final property = PropertyDetails.fromJson({
        'id': 'property-1',
        'title': 'Property from API',
        'description': 'Description from API',
        'guests': 4,
        'rooms': 2,
        'beds': 3,
        'bathrooms': 1,
        'location': {
          'governorate': 'Port Said',
          'city': 'Port Said',
          'address': 'El Bahr Street',
          'latitude': 29.9792,
          'longitude': 31.1342,
        },
        'host': {'firstName': 'Mona', 'lastName': 'Ali'},
      });

      expect(property.governorate, 'Port Said');
      expect(property.city, 'Port Said');
      expect(property.guests, 4);
      expect(property.rooms, 2);
      expect(property.beds, 3);
      expect(property.bathrooms, 1);
      expect(property.latitude, 29.9792);
      expect(property.longitude, 31.1342);
      expect(property.hostFirstName, 'Mona');
      expect(property.hostLastName, 'Ali');
    },
  );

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

  testWidgets('successful booking opens the dedicated payment screen', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await cubit.createBooking(
      propertyId: 'property-1',
      checkInDate: DateTime(2026, 11, 10),
      checkOutDate: DateTime(2026, 11, 15),
    );
    await tester.pumpAndSettle();

    expect(find.text('الدفع عبر إنستاباي'), findsOneWidget);
    expect(
      find.text('أكمل الدفع عبر إنستاباي، ثم عُد إلى هنا لرفع الإيصال.'),
      findsOneWidget,
    );
    expect(find.text('حجزك بانتظار قرار المضيف.'), findsNothing);
  });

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
        id: 'second',
        url: '/api/v1/media/properties/property-1/second.jpg',
        displayOrder: 1,
        isCover: true,
      ),
      PropertyDetailsImage(
        id: 'first',
        url: '/api/v1/media/properties/property-1/first.jpg',
        displayOrder: 0,
        isCover: false,
      ),
      PropertyDetailsImage(
        id: 'third',
        url: '/api/v1/media/properties/property-1/third.jpg',
        displayOrder: 2,
        isCover: false,
      ),
    ];
    await tester.pumpWidget(_app());
    await tester.pump();

    final gallery = find.byType(PageView).first;
    final pageView = tester.widget<PageView>(gallery);
    expect(pageView.scrollDirection, Axis.horizontal);
    expect(find.text('2 / 3'), findsOneWidget);
    expect(_galleryImageUrl(tester, 1), endsWith('/second.jpg'));

    await tester.drag(gallery, const Offset(600, 0));
    await tester.pumpAndSettle();
    expect(find.text('3 / 3'), findsOneWidget);
    expect(_galleryImageUrl(tester, 2), endsWith('/third.jpg'));

    await tester.drag(gallery, const Offset(-1200, 0));
    await tester.pumpAndSettle();
    expect(find.text('1 / 3'), findsOneWidget);
    expect(_galleryImageUrl(tester, 0), endsWith('/first.jpg'));

    await tester.tap(gallery);
    await tester.pumpAndSettle();
    expect(find.byTooltip('إغلاق عارض الصور'), findsOneWidget);
    await tester.tap(find.byTooltip('إغلاق عارض الصور'));
    await tester.pumpAndSettle();
  });

  testWidgets(
    'property details render API values and map opens exact location',
    (tester) async {
      repository.propertyDetails = const PropertyDetails(
        id: 'property-1',
        title: 'Port Said family home',
        description: 'Quiet home close to the waterfront.',
        governorate: 'Port Said',
        city: 'Port Said',
        address: 'El Bahr Street',
        guests: 4,
        rooms: 2,
        beds: 3,
        bathrooms: 1,
        latitude: 29.9792,
        longitude: 31.1342,
        hostFirstName: 'Mona',
        hostLastName: 'Ali',
      );
      LocationCoordinates? displayedLocation;

      await tester.pumpWidget(
        _app(
          propertyMapBuilder:
              ({required location, required onMapReady, required onMapError}) {
                displayedLocation = location;
                return _MapReadyFake(onMapReady: onMapReady);
              },
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Port Said family home'), findsOneWidget);
      expect(find.text('Quiet home close to the waterfront.'), findsOneWidget);
      expect(find.text('4 الضيوف'), findsOneWidget);
      expect(find.text('2 الغرف'), findsOneWidget);
      expect(find.text('3 الأسرّة'), findsOneWidget);
      expect(find.text('1 الحمامات'), findsOneWidget);
      expect(find.text('Port Said · El Bahr Street'), findsOneWidget);
      expect(find.text('Port Said · Port Said · El Bahr Street'), findsNothing);

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('property-location-map-card')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('property-location-map-card')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('property-location-map-card')),
      );
      await tester.pumpAndSettle();

      expect(displayedLocation?.latitude, 29.9792);
      expect(displayedLocation?.longitude, 31.1342);
      expect(find.text('Map view test double'), findsOneWidget);

      Navigator.of(tester.element(find.text('Map view test double'))).pop();
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('المُضيف'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Mona Ali'), findsOneWidget);
    },
  );

  testWidgets('property details support English left-to-right layout', (
    tester,
  ) async {
    repository.propertyDetails = const PropertyDetails(
      id: 'property-1',
      title: 'Cairo apartment',
      description: 'A comfortable place to stay.',
      governorate: 'Cairo',
      guests: 2,
      rooms: 1,
      beds: 1,
      bathrooms: 1,
      hostFirstName: 'Sam',
      hostLastName: 'Host',
    );
    await tester.pumpWidget(_app(locale: const Locale('en')));
    await tester.pumpAndSettle();

    expect(find.text('Cairo apartment'), findsOneWidget);
    expect(find.text('A comfortable place to stay.'), findsOneWidget);
    expect(find.text('2 Guests'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('Cairo apartment'))),
      TextDirection.ltr,
    );
    expect(find.byIcon(Icons.favorite_border), findsNothing);
    expect(find.byIcon(Icons.favorite_rounded), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Host'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Sam Host'), findsOneWidget);
  });

  testWidgets('property map is unavailable when API coordinates are missing', (
    tester,
  ) async {
    repository.propertyDetails = const PropertyDetails(
      id: 'property-1',
      title: 'Property without coordinates',
    );
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('property-location-map-card')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('property-location-map-card')),
    );
    await tester.pumpAndSettle();

    expect(find.text('موقع العقار على الخريطة غير متاح.'), findsOneWidget);
    final card = tester.widget<Card>(
      find.byKey(const ValueKey('property-location-map-card')),
    );
    final inkWell = tester.widget<InkWell>(
      find.descendant(of: find.byWidget(card), matching: find.byType(InkWell)),
    );
    expect(inkWell.onTap, isNull);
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

Widget _app({
  UserProfileModel? profile,
  PropertyDetailsMapBuilder? propertyMapBuilder,
  Locale locale = const Locale('ar'),
}) => ScreenUtilInit(
  designSize: const Size(390, 844),
  builder: (context, child) => MaterialApp(
    navigatorObservers: [appRouteObserver],
    locale: locale,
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
      propertyMapBuilder: propertyMapBuilder,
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
  PropertyDetails? propertyDetails;

  @override
  Future<PropertyDetails> getProperty(String propertyId) async =>
      propertyDetails ??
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

String _galleryImageUrl(WidgetTester tester, int index) {
  final image = tester.widget<Image>(
    find.descendant(
      of: find.byKey(ValueKey('property-image-$index')),
      matching: find.byType(Image),
    ),
  );
  return (image.image as NetworkImage).url;
}

class _MapReadyFake extends StatefulWidget {
  const _MapReadyFake({required this.onMapReady});

  final VoidCallback onMapReady;

  @override
  State<_MapReadyFake> createState() => _MapReadyFakeState();
}

class _MapReadyFakeState extends State<_MapReadyFake> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onMapReady();
    });
  }

  @override
  Widget build(BuildContext context) =>
      const Center(child: Text('Map view test double'));
}

BookingDetails _booking() => const BookingDetails(
  id: 'booking-1',
  propertyId: 'property-1',
  propertyTitle: 'Waterfront apartment',
  status: 'AwaitingPayment',
);
