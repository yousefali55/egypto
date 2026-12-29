import 'dart:async';

import 'package:dio/dio.dart';
import 'package:egypto/core/di/dependency_injection.dart';
import 'package:egypto/core/networking/api_service.dart';
import 'package:egypto/core/theming/app_theme.dart';
import 'package:egypto/features/host_properties/data/models/create_property_request.dart';
import 'package:egypto/features/host_properties/data/models/host_properties_page.dart';
import 'package:egypto/features/host_properties/data/repository/host_properties_repo.dart';
import 'package:egypto/features/host_properties/presentation/cubit/property_creation_cubit.dart';
import 'package:egypto/features/host_properties/screens/add_property_screen.dart';
import 'package:egypto/features/location/data/models/location_place.dart';
import 'package:egypto/features/location/data/repository/location_repository.dart';
import 'package:egypto/features/my_account/data/models/user_profile_model.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() async => getIt.reset());

  test('property decimal inputs accept one decimal comma', () {
    expect(parsePropertyDecimalInput('30,1'), 30.1);
    expect(parsePropertyDecimalInput('30.1'), 30.1);
    expect(parsePropertyDecimalInput('٣٠٫١'), 30.1);
    expect(parsePropertyDecimalInput('۳۰٫۱'), 30.1);
    expect(parsePropertyDecimalInput('30,1.2'), isNull);
    expect(parsePropertyDecimalInput('30,1,2'), isNull);
    expect(parsePropertyIntegerInput('٢'), 2);
    expect(parsePropertyIntegerInput('2.5'), isNull);
  });

  test('locale-normalized coordinates serialize as JSON numbers', () {
    final request = CreatePropertyRequest(
      title: 'Property',
      description: 'Description',
      beds: 1,
      rooms: 1,
      guests: 1,
      bathrooms: 1,
      nightlyPrice: 1,
      location: PropertyLocationRequest(
        country: 'Egypt',
        governorate: 'Cairo',
        city: 'Cairo',
        address: 'Address',
        latitude: parsePropertyDecimalInput('٣٠٫١')!,
        longitude: parsePropertyDecimalInput('٣١٫٢')!,
      ),
      amenityIds: const [],
    );
    final location = request.toJson()['location'] as Map<String, dynamic>;

    expect(location['latitude'], 30.1);
    expect(location['longitude'], 31.2);
    expect(location['latitude'], isA<double>());
    expect(location['longitude'], isA<double>());
  });

  testWidgets('Guest profile cannot access the property form', (tester) async {
    await tester.pumpWidget(_app(const AddPropertyScreen(profile: _guest)));

    expect(find.text('Only Host accounts can add properties.'), findsOneWidget);
    expect(find.text('Property title'), findsNothing);
  });

  testWidgets('Host form supports Arabic RTL and dark theme', (tester) async {
    await getIt.reset();
    getIt.registerFactory<PropertyCreationCubit>(
      () => PropertyCreationCubit(_AmenitiesRepo()),
    );
    await tester.pumpWidget(
      _app(
        const AddPropertyScreen(profile: _host),
        locale: const Locale('ar'),
        theme: AppTheme.darkTheme,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('عنوان العقار'), findsOneWidget);
    await _scrollTo(tester, find.text('هل العقار موجود في موقعك الحالي؟'));
    expect(find.text('هل العقار موجود في موقعك الحالي؟'), findsOneWidget);
    await _scrollTo(tester, find.text('نعم، استخدم موقعي الحالي'));
    expect(find.text('نعم، استخدم موقعي الحالي'), findsOneWidget);
    await _scrollTo(tester, find.text('لا، سأحدد موقع العقار على الخريطة'));
    expect(find.text('لا، سأحدد موقع العقار على الخريطة'), findsOneWidget);
    await _scrollTo(tester, find.text('خط العرض'));
    expect(find.text('خط العرض'), findsOneWidget);
    await _scrollTo(tester, find.text('Wi-Fi'));
    expect(find.text('Wi-Fi'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(Scaffold).first)),
      TextDirection.rtl,
    );
    expect(
      Theme.of(tester.element(find.byType(Scaffold).first)).brightness,
      Brightness.dark,
    );
  });

  testWidgets('form uses context-appropriate numeric and text keyboards', (
    tester,
  ) async {
    _registerForm();
    await tester.pumpWidget(_app(const AddPropertyScreen(profile: _host)));
    await tester.pumpAndSettle();

    expect(await _keyboardType(tester, 'Property title'), TextInputType.text);
    expect(await _keyboardType(tester, 'Description'), TextInputType.multiline);
    for (final label in ['Beds', 'Rooms', 'Guests', 'Bathrooms']) {
      expect(await _keyboardType(tester, label), TextInputType.number);
    }
    expect(
      await _keyboardType(tester, 'Nightly price'),
      const TextInputType.numberWithOptions(decimal: true),
    );
    expect(await _keyboardType(tester, 'Country'), TextInputType.text);
    expect(await _keyboardType(tester, 'Governorate'), TextInputType.text);
    expect(await _keyboardType(tester, 'City'), TextInputType.text);
    expect(await _keyboardType(tester, 'Address'), TextInputType.multiline);
    expect(
      await _keyboardType(tester, 'Latitude'),
      const TextInputType.numberWithOptions(decimal: true, signed: true),
    );
    expect(
      await _keyboardType(tester, 'Longitude'),
      const TextInputType.numberWithOptions(decimal: true, signed: true),
    );
  });

  testWidgets(
    'integer fields reject decimal input and normalize Arabic digits',
    (tester) async {
      _registerForm();
      await tester.pumpWidget(_app(const AddPropertyScreen(profile: _host)));
      await tester.pumpAndSettle();

      final bedsFinder = await _fieldFinderAndScroll(tester, 'Beds');
      await tester.enterText(bedsFinder, '2.5');
      expect((await _editable(tester, 'Beds')).controller.text, isEmpty);

      await tester.enterText(bedsFinder, '٢');
      expect((await _editable(tester, 'Beds')).controller.text, '2');
    },
  );

  testWidgets(
    'location choice is localized and current GPS fills coordinates',
    (tester) async {
      final locationRepository = _FakeLocationRepository(
        result: const LocationCoordinatesResolution(
          coordinates: LocationCoordinates(latitude: 30.1, longitude: 31.2),
        ),
      );
      _registerForm(locationRepository: locationRepository);
      await tester.pumpWidget(_app(const AddPropertyScreen(profile: _host)));
      await tester.pumpAndSettle();

      await _scrollTo(
        tester,
        find.text('Is the property at your current location?'),
      );
      expect(find.text('Yes, use my current location'), findsOneWidget);
      expect(
        find.text("No, I'll select the property location on the map"),
        findsOneWidget,
      );
      await tester.tap(find.text('Yes, use my current location'));
      await tester.pumpAndSettle();

      expect(locationRepository.coordinateRequestCount, 1);
      expect((await _editable(tester, 'Latitude')).controller.text, '30.1');
      expect((await _editable(tester, 'Longitude')).controller.text, '31.2');
      expect(
        find.text('Your current location was selected for the property.'),
        findsOneWidget,
      );
      await tester.enterText(
        await _fieldFinderAndScroll(tester, 'Latitude'),
        '32.4',
      );
      expect((await _editable(tester, 'Latitude')).controller.text, '32.4');
    },
  );

  testWidgets('denied GPS permission and disabled services show clear errors', (
    tester,
  ) async {
    final locationRepository = _FakeLocationRepository(
      result: const LocationCoordinatesResolution(
        failure: LocationFailure.permissionDenied,
      ),
    );
    _registerForm(locationRepository: locationRepository);
    await tester.pumpWidget(_app(const AddPropertyScreen(profile: _host)));
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.text('Yes, use my current location'));

    await tester.tap(find.text('Yes, use my current location'));
    await tester.pumpAndSettle();
    expect(
      find.text('Location permission was denied. Tap to try again.'),
      findsOneWidget,
    );

    tester
        .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
        .hideCurrentSnackBar();
    await tester.pumpAndSettle();
    locationRepository.result = const LocationCoordinatesResolution(
      failure: LocationFailure.servicesDisabled,
    );
    await tester.tap(find.text('Yes, use my current location'));
    await tester.pumpAndSettle();
    expect(
      find.text('Turn on location services to detect your area.'),
      findsOneWidget,
    );
    expect(find.text('Location settings'), findsOneWidget);
  });

  testWidgets('permanently denied GPS permission offers app settings', (
    tester,
  ) async {
    final locationRepository = _FakeLocationRepository(
      result: const LocationCoordinatesResolution(
        failure: LocationFailure.permissionDeniedForever,
      ),
    );
    _registerForm(locationRepository: locationRepository);
    await tester.pumpWidget(_app(const AddPropertyScreen(profile: _host)));
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.text('Yes, use my current location'));

    await tester.tap(find.text('Yes, use my current location'));
    await tester.pumpAndSettle();

    expect(
      find.text('Allow location access in app settings to detect your area.'),
      findsOneWidget,
    );
    expect(find.text('App settings'), findsOneWidget);
  });

  testWidgets('map selection confirms coordinates and can be reopened', (
    tester,
  ) async {
    final locationRepository = _FakeLocationRepository();
    _registerForm(locationRepository: locationRepository);
    await tester.pumpWidget(
      _app(AddPropertyScreen(profile: _host, mapBuilder: _fakeMapBuilder)),
    );
    await tester.pumpAndSettle();
    await _scrollTo(
      tester,
      find.text("No, I'll select the property location on the map"),
    );

    await tester.tap(
      find.text("No, I'll select the property location on the map"),
    );
    await tester.pumpAndSettle();
    expect(locationRepository.coordinateRequestCount, 0);
    expect(find.text('marker: none'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('test-map-first-point')));
    await tester.pump();
    expect(find.text('marker: 29.5,31.1'), findsOneWidget);
    await tester.tap(find.text('Confirm location'));
    await tester.pumpAndSettle();

    expect((await _editable(tester, 'Latitude')).controller.text, '29.5');
    expect((await _editable(tester, 'Longitude')).controller.text, '31.1');

    await _scrollTo(
      tester,
      find.text("No, I'll select the property location on the map"),
    );
    await tester.tap(
      find.text("No, I'll select the property location on the map"),
    );
    await tester.pumpAndSettle();
    expect(find.text('marker: 29.5,31.1'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('test-map-second-point')));
    await tester.pump();
    expect(find.text('marker: 27.2,30.8'), findsOneWidget);
    await tester.tap(find.text('Confirm location'));
    await tester.pumpAndSettle();

    expect((await _editable(tester, 'Latitude')).controller.text, '27.2');
    expect((await _editable(tester, 'Longitude')).controller.text, '30.8');
    await tester.enterText(
      await _fieldFinderAndScroll(tester, 'Latitude'),
      '28.4',
    );
    expect((await _editable(tester, 'Latitude')).controller.text, '28.4');
  });

  testWidgets('canceling map selection preserves previously entered values', (
    tester,
  ) async {
    _registerForm();
    await tester.pumpWidget(
      _app(AddPropertyScreen(profile: _host, mapBuilder: _fakeMapBuilder)),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      await _fieldFinderAndScroll(tester, 'Latitude'),
      '30.1',
    );
    await tester.enterText(
      await _fieldFinderAndScroll(tester, 'Longitude'),
      '31.2',
    );
    await _scrollTo(
      tester,
      find.text("No, I'll select the property location on the map"),
    );
    await tester.tap(
      find.text("No, I'll select the property location on the map"),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('test-map-first-point')));
    await tester.pump();
    await tester.tap(find.text('Cancel location selection'));
    await tester.pumpAndSettle();

    expect((await _editable(tester, 'Latitude')).controller.text, '30.1');
    expect((await _editable(tester, 'Longitude')).controller.text, '31.2');
  });

  testWidgets('map tile failure is localized and blocks confirmation', (
    tester,
  ) async {
    _registerForm();
    await tester.pumpWidget(
      _app(AddPropertyScreen(profile: _host, mapBuilder: _fakeMapBuilder)),
    );
    await tester.pumpAndSettle();
    await _scrollTo(
      tester,
      find.text("No, I'll select the property location on the map"),
    );
    await tester.tap(
      find.text("No, I'll select the property location on the map"),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('test-map-first-point')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('test-map-failure')));
    await tester.pumpAndSettle();

    expect(
      find.text("The map couldn't load. Check your connection and try again."),
      findsOneWidget,
    );
    expect(
      tester
          .widget<FilledButton>(
            find.ancestor(
              of: find.text('Confirm location'),
              matching: find.byType(FilledButton),
            ),
          )
          .onPressed,
      isNull,
    );
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('map loading is localized and blocks confirmation', (
    tester,
  ) async {
    _registerForm();
    await tester.pumpWidget(
      _app(
        AddPropertyScreen(profile: _host, mapBuilder: _loadingFakeMapBuilder),
      ),
    );
    await tester.pumpAndSettle();
    await _scrollTo(
      tester,
      find.text("No, I'll select the property location on the map"),
    );
    await tester.tap(
      find.text("No, I'll select the property location on the map"),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Loading map…'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.ancestor(
              of: find.text('Confirm location'),
              matching: find.byType(FilledButton),
            ),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets('GPS loading prevents duplicate requests', (tester) async {
    final pendingResult = Completer<LocationCoordinatesResolution>();
    final locationRepository = _FakeLocationRepository(
      pendingResult: pendingResult,
    );
    _registerForm(locationRepository: locationRepository);
    await tester.pumpWidget(_app(const AddPropertyScreen(profile: _host)));
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.text('Yes, use my current location'));

    await tester.tap(find.text('Yes, use my current location'));
    await tester.pump();
    expect(locationRepository.coordinateRequestCount, 1);
    expect(find.text('Getting your current location…'), findsOneWidget);
    final currentLocationButton = tester.widget<OutlinedButton>(
      find.ancestor(
        of: find.text('Getting your current location…'),
        matching: find.byType(OutlinedButton),
      ),
    );
    expect(currentLocationButton.onPressed, isNull);
    await tester.tap(
      find.ancestor(
        of: find.text('Getting your current location…'),
        matching: find.byType(OutlinedButton),
      ),
      warnIfMissed: false,
    );
    expect(locationRepository.coordinateRequestCount, 1);

    pendingResult.complete(
      const LocationCoordinatesResolution(
        coordinates: LocationCoordinates(latitude: 30.1, longitude: 31.2),
      ),
    );
    await tester.pumpAndSettle();
  });

  testWidgets('coordinate validators enforce latitude and longitude ranges', (
    tester,
  ) async {
    _registerForm();
    await tester.pumpWidget(_app(const AddPropertyScreen(profile: _host)));
    await tester.pumpAndSettle();

    final latitudeValidator = (await _field(tester, 'Latitude')).validator!;
    expect(latitudeValidator('90'), isNull);
    expect(latitudeValidator('-90'), isNull);
    expect(latitudeValidator('90.1'), 'Latitude must be between -90 and 90.');

    final longitudeValidator = (await _field(tester, 'Longitude')).validator!;
    expect(longitudeValidator('180'), isNull);
    expect(longitudeValidator('-180'), isNull);
    expect(
      longitudeValidator('-180.1'),
      'Longitude must be between -180 and 180.',
    );
  });
}

void _registerForm({LocationRepository? locationRepository}) {
  getIt.registerFactory<PropertyCreationCubit>(
    () => PropertyCreationCubit(_AmenitiesRepo()),
  );
  if (locationRepository != null) {
    getIt.registerSingleton<LocationRepository>(locationRepository);
  }
}

Future<TextFormField> _field(WidgetTester tester, String label) async {
  final finder = await _fieldFinderAndScroll(tester, label);
  return tester.widget<TextFormField>(finder);
}

Future<EditableText> _editable(WidgetTester tester, String label) async {
  final finder = await _fieldFinderAndScroll(tester, label);
  return tester.widget<EditableText>(
    find.descendant(of: finder, matching: find.byType(EditableText)),
  );
}

Future<TextInputType> _keyboardType(WidgetTester tester, String label) async =>
    (await _editable(tester, label)).keyboardType;

Finder _fieldFinder(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(TextFormField));

Future<Finder> _fieldFinderAndScroll(WidgetTester tester, String label) async {
  await _scrollTo(tester, find.text(label));
  final finder = _fieldFinder(label);
  return finder;
}

Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  final listView = find.byType(ListView).first;
  if (finder.evaluate().isEmpty) {
    final scrollable = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    scrollable.position.jumpTo(scrollable.position.minScrollExtent);
    await tester.pumpAndSettle();
  }
  for (
    var attempts = 0;
    finder.evaluate().isEmpty && attempts < 50;
    attempts++
  ) {
    await tester.drag(listView, const Offset(0, -250));
    await tester.pumpAndSettle();
  }
  expect(finder, findsWidgets);
  await tester.ensureVisible(finder);
}

Widget _fakeMapBuilder({
  required LocationCoordinates initialCenter,
  required LocationCoordinates? selectedLocation,
  required ValueChanged<LocationCoordinates> onMapTap,
  required VoidCallback onMapReady,
  required VoidCallback onMapError,
}) => _FakeMap(
  selectedLocation: selectedLocation,
  onMapTap: onMapTap,
  onMapReady: onMapReady,
  onMapError: onMapError,
);

Widget _loadingFakeMapBuilder({
  required LocationCoordinates initialCenter,
  required LocationCoordinates? selectedLocation,
  required ValueChanged<LocationCoordinates> onMapTap,
  required VoidCallback onMapReady,
  required VoidCallback onMapError,
}) => _FakeMap(
  selectedLocation: selectedLocation,
  onMapTap: onMapTap,
  onMapReady: onMapReady,
  onMapError: onMapError,
  autoReady: false,
);

class _FakeMap extends StatefulWidget {
  const _FakeMap({
    required this.selectedLocation,
    required this.onMapTap,
    required this.onMapReady,
    required this.onMapError,
    this.autoReady = true,
  });

  final LocationCoordinates? selectedLocation;
  final ValueChanged<LocationCoordinates> onMapTap;
  final VoidCallback onMapReady;
  final VoidCallback onMapError;
  final bool autoReady;

  @override
  State<_FakeMap> createState() => _FakeMapState();
}

class _FakeMapState extends State<_FakeMap> {
  @override
  void initState() {
    super.initState();
    if (widget.autoReady) _notifyReady();
  }

  @override
  void didUpdateWidget(covariant _FakeMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.autoReady && widget.autoReady) _notifyReady();
  }

  void _notifyReady() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onMapReady();
    });
  }

  @override
  Widget build(BuildContext context) => SizedBox.expand(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          widget.selectedLocation == null
              ? 'marker: none'
              : 'marker: ${widget.selectedLocation!.latitude},'
                    '${widget.selectedLocation!.longitude}',
        ),
        TextButton(
          key: const ValueKey('test-map-first-point'),
          onPressed: () => widget.onMapTap(
            const LocationCoordinates(latitude: 29.5, longitude: 31.1),
          ),
          child: const Text('Choose first test point'),
        ),
        TextButton(
          key: const ValueKey('test-map-second-point'),
          onPressed: () => widget.onMapTap(
            const LocationCoordinates(latitude: 27.2, longitude: 30.8),
          ),
          child: const Text('Choose second test point'),
        ),
        TextButton(
          key: const ValueKey('test-map-failure'),
          onPressed: widget.onMapError,
          child: const Text('Simulate map failure'),
        ),
      ],
    ),
  );
}

class _FakeLocationRepository implements LocationRepository {
  _FakeLocationRepository({
    this.result = const LocationCoordinatesResolution(
      failure: LocationFailure.unavailable,
    ),
    this.pendingResult,
  });

  LocationCoordinatesResolution result;
  final Completer<LocationCoordinatesResolution>? pendingResult;
  int coordinateRequestCount = 0;

  @override
  Future<LocationCoordinatesResolution> getCurrentCoordinates() {
    coordinateRequestCount++;
    return pendingResult?.future ?? Future.value(result);
  }

  @override
  Future<LocationResolution> resolve({
    required String languageCode,
    bool forceRefresh = false,
  }) async => const LocationResolution(failure: LocationFailure.unavailable);

  @override
  Future<bool> openAppSettings() async => true;

  @override
  Future<bool> openLocationSettings() async => true;
}

Widget _app(
  Widget home, {
  Locale locale = const Locale('en'),
  ThemeData? theme,
}) => ScreenUtilInit(
  designSize: const Size(390, 844),
  builder: (context, child) => MaterialApp(
    locale: locale,
    theme: theme ?? AppTheme.lightTheme,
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

const _guest = UserProfileModel(
  firstName: 'Guest',
  lastName: 'User',
  email: 'guest@example.test',
);

const _host = UserProfileModel(
  firstName: 'Host',
  lastName: 'User',
  email: 'host@example.test',
  isHost: true,
);

class _AmenitiesRepo extends HostPropertiesRepo {
  _AmenitiesRepo() : super(ApiService(Dio()));

  @override
  Future<List<Amenity>> getAmenities() async => const [
    Amenity(id: 'real-wifi-id', name: 'Wi-Fi'),
  ];

  @override
  Future<HostPropertiesPage> getHostProperties({
    required int pageNumber,
    required int pageSize,
  }) async => const HostPropertiesPage(
    items: [],
    pageNumber: 1,
    totalPages: 1,
    totalCount: 0,
    hasPreviousPage: false,
    hasNextPage: false,
  );

  @override
  Future<String> createProperty(CreatePropertyRequest request) async => '';
}
