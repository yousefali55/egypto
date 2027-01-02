import 'dart:async';
import 'dart:io';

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
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';

void main() {
  final originalImagePicker = ImagePickerPlatform.instance;
  tearDown(() async {
    ImagePickerPlatform.instance = originalImagePicker;
    await getIt.reset();
  });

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

  test(
    'flutter_map tile layer uses its mutable identified provider headers',
    () {
      final provider = NetworkTileProvider();
      expect(
        () => TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'org.egypto.app',
          tileProvider: NetworkTileProvider(
            headers: const {
              'User-Agent': 'Egypto Flutter app (+https://api.egyptoasset.com)',
            },
          ),
        ),
        throwsUnsupportedError,
      );
      expect(
        () => TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'org.egypto.app',
          tileProvider: provider,
        ),
        returnsNormally,
      );
      expect(provider.headers['User-Agent'], 'flutter_map (org.egypto.app)');
    },
  );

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
    expect(find.text('خط العرض'), findsNothing);
    expect(find.text('خط الطول'), findsNothing);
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
    expect(await _keyboardType(tester, 'Governorate'), TextInputType.text);
    expect(
      await _keyboardType(tester, 'Detailed property address'),
      TextInputType.multiline,
    );
    final titleField = await _fieldFinderAndScroll(tester, 'Property title');
    await tester.enterText(titleField, List.filled(80, 'a').join());
    expect(
      (await _editable(tester, 'Property title')).controller.text,
      hasLength(80),
    );
    expect(find.text('Country'), findsNothing);
    expect(find.text('City'), findsNothing);
    expect(find.text('Latitude'), findsNothing);
    expect(find.text('Longitude'), findsNothing);
    expect(find.text('خط العرض'), findsNothing);
    expect(find.text('خط الطول'), findsNothing);
  });

  testWidgets('description is capped at 200 characters with a live counter', (
    tester,
  ) async {
    _registerForm();
    await tester.pumpWidget(_app(const AddPropertyScreen(profile: _host)));
    await tester.pumpAndSettle();

    final description = await _fieldFinderAndScroll(tester, 'Description');
    await tester.enterText(description, List.filled(205, 'x').join());
    await tester.pump();

    expect(
      (await _editable(tester, 'Description')).controller.text,
      hasLength(200),
    );
    expect(find.text('200/200'), findsOneWidget);
  });

  testWidgets('Arabic request localization mirrors governorate into city', (
    tester,
  ) async {
    final repository = _registerForm(
      locationRepository: _FakeLocationRepository(
        result: const LocationCoordinatesResolution(
          coordinates: LocationCoordinates(latitude: 31.27, longitude: 32.3),
        ),
      ),
    );
    ImagePickerPlatform.instance = _FakeImagePickerPlatform();
    await tester.pumpWidget(
      _app(const AddPropertyScreen(profile: _host), locale: const Locale('ar')),
    );
    await tester.pumpAndSettle();

    final arabicDescription = await _fieldFinderAndScroll(tester, 'الوصف');
    await tester.enterText(arabicDescription, List.filled(205, 'و').join());
    await tester.pump();
    expect((await _editable(tester, 'الوصف')).controller.text, hasLength(200));
    expect(find.text('200/200'), findsOneWidget);

    for (final (label, value) in [
      ('عنوان العقار', 'عقار تجريبي'),
      ('الوصف', 'وصف مناسب للعقار'),
      ('الأسرّة', '٢'),
      ('الغرف', '١'),
      ('الضيوف', '٣'),
      ('الحمامات', '١'),
      ('السعر لليلة', '١٢٠٫٥'),
      ('المحافظة', 'بورسعيد'),
      ('عنوان العقار بالتفصيل', 'شارع تجريبي'),
    ]) {
      await tester.enterText(await _fieldFinderAndScroll(tester, label), value);
    }

    await _scrollTo(tester, find.text('نعم، استخدم موقعي الحالي'));
    await tester.tap(find.text('نعم، استخدم موقعي الحالي'));
    await tester.pumpAndSettle();
    await _choosePropertyImages(tester);
    await _scrollTo(tester, find.text('Wi-Fi'));
    await tester.tap(find.text('Wi-Fi'));
    await tester.pumpAndSettle();
    _hideSnackbar(tester);
    await _tapCreateProperty(tester, label: 'إنشاء وإرسال للمراجعة');

    final request = repository.createdRequest!;
    expect(request.location.country, 'مصر');
    expect(request.location.governorate, 'بورسعيد');
    expect(request.location.city, 'بورسعيد');
    expect(request.location.address, 'شارع تجريبي');
    expect(request.beds, 2);
    expect(request.rooms, 1);
    expect(request.guests, 3);
    expect(request.bathrooms, 1);
    expect(request.nightlyPrice, 120.5);
    expect(request.amenityIds, ['real-wifi-id']);
    expect(find.text('الدولة'), findsNothing);
    expect(find.text('المدينة'), findsNothing);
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

  testWidgets('current GPS is stored privately and survives a rebuild', (
    tester,
  ) async {
    final locationRepository = _FakeLocationRepository(
      result: const LocationCoordinatesResolution(
        coordinates: LocationCoordinates(latitude: 30.1, longitude: 31.2),
      ),
    );
    final repository = _registerForm(locationRepository: locationRepository);
    ImagePickerPlatform.instance = _FakeImagePickerPlatform();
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
    expect(
      find.text('Your current location was selected for the property.'),
      findsOneWidget,
    );
    expect(find.text('Latitude'), findsNothing);
    expect(find.text('Longitude'), findsNothing);
    await _fillPropertyFields(tester);
    await _choosePropertyImages(tester);
    _hideSnackbar(tester);
    await _scrollTo(tester, find.text('Wi-Fi'));
    await tester.tap(find.text('Wi-Fi'));
    await tester.pumpAndSettle();
    await _tapCreateProperty(tester);

    expect(repository.createdRequest?.location.latitude, 30.1);
    expect(repository.createdRequest?.location.longitude, 31.2);
    expect(repository.createdRequest?.location.latitude, isA<double>());
    expect(repository.createdRequest?.location.longitude, isA<double>());
    expect(repository.createdRequest?.location.country, 'Egypt');
    expect(repository.createdRequest?.location.governorate, 'Cairo');
    expect(repository.createdRequest?.location.city, 'Cairo');
    expect(repository.createdRequest?.location.address, 'Test street');
    expect(repository.createdRequest?.beds, 2);
    expect(repository.createdRequest?.rooms, 1);
    expect(repository.createdRequest?.guests, 3);
    expect(repository.createdRequest?.bathrooms, 1);
    expect(repository.createdRequest?.nightlyPrice, 120.5);
    expect(repository.createdRequest?.amenityIds, ['real-wifi-id']);
  });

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
    final repository = _registerForm(locationRepository: locationRepository);
    ImagePickerPlatform.instance = _FakeImagePickerPlatform();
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
    expect(find.text('Property location pin selected'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('test-map-first-point')));
    await tester.pump();
    expect(find.text('Property location pin selected'), findsOneWidget);
    expect(find.textContaining('29.5'), findsNothing);
    expect(find.textContaining('31.1'), findsNothing);
    await tester.tap(find.text('Confirm location'));
    await tester.pumpAndSettle();

    expect(find.text('Latitude'), findsNothing);
    expect(find.text('Longitude'), findsNothing);

    await _scrollTo(
      tester,
      find.text("No, I'll select the property location on the map"),
    );
    await tester.tap(
      find.text("No, I'll select the property location on the map"),
    );
    await tester.pumpAndSettle();
    expect(find.text('Property location pin selected'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('test-map-second-point')));
    await tester.pump();
    await tester.tap(find.text('Confirm location'));
    await tester.pumpAndSettle();

    await _fillPropertyFields(tester);
    await _choosePropertyImages(tester);
    _hideSnackbar(tester);
    await _tapCreateProperty(tester);

    expect(repository.createdRequest?.location.latitude, 27.2);
    expect(repository.createdRequest?.location.longitude, 30.8);
    expect(repository.createdRequest?.location.latitude, isA<double>());
    expect(repository.createdRequest?.location.longitude, isA<double>());
  });

  testWidgets('canceling map selection preserves previous GPS coordinates', (
    tester,
  ) async {
    final repository = _registerForm(
      locationRepository: _FakeLocationRepository(
        result: const LocationCoordinatesResolution(
          coordinates: LocationCoordinates(latitude: 30.1, longitude: 31.2),
        ),
      ),
    );
    ImagePickerPlatform.instance = _FakeImagePickerPlatform();
    await tester.pumpWidget(
      _app(AddPropertyScreen(profile: _host, mapBuilder: _fakeMapBuilder)),
    );
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.text('Yes, use my current location'));
    await tester.tap(find.text('Yes, use my current location'));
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
    await tester.tap(find.byTooltip('Cancel location selection'));
    await tester.pumpAndSettle();

    await _fillPropertyFields(tester);
    await _choosePropertyImages(tester);
    _hideSnackbar(tester);
    await _tapCreateProperty(tester);

    expect(repository.createdRequest?.location.latitude, 30.1);
    expect(repository.createdRequest?.location.longitude, 31.2);
  });

  testWidgets(
    'missing property location prevents creation with a localized prompt',
    (tester) async {
      final repository = _registerForm();
      ImagePickerPlatform.instance = _FakeImagePickerPlatform();
      await tester.pumpWidget(_app(const AddPropertyScreen(profile: _host)));
      await tester.pumpAndSettle();

      await _fillPropertyFields(tester);
      await _choosePropertyImages(tester);
      _hideSnackbar(tester);
      await _tapCreateProperty(tester);

      expect(
        find.text("Select the property's location before continuing."),
        findsOneWidget,
      );
      expect(repository.createdRequest, isNull);
    },
  );

  testWidgets('Add Property does not render coordinate input or values', (
    tester,
  ) async {
    _registerForm();
    await tester.pumpWidget(
      _app(AddPropertyScreen(profile: _host, mapBuilder: _fakeMapBuilder)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Latitude'), findsNothing);
    expect(find.text('Longitude'), findsNothing);
    expect(find.text('خط العرض'), findsNothing);
    expect(find.text('خط الطول'), findsNothing);
    expect(find.text('Property title'), findsOneWidget);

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

    expect(find.textContaining('29.5'), findsNothing);
    expect(find.textContaining('31.1'), findsNothing);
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
}

_AmenitiesRepo _registerForm({LocationRepository? locationRepository}) {
  final repository = _AmenitiesRepo();
  getIt.registerFactory<PropertyCreationCubit>(
    () => PropertyCreationCubit(repository),
  );
  if (locationRepository != null) {
    getIt.registerSingleton<LocationRepository>(locationRepository);
  }
  return repository;
}

Future<void> _fillPropertyFields(WidgetTester tester) async {
  const values = {
    'Property title': 'Test property',
    'Description': 'Property description',
    'Beds': '2',
    'Rooms': '1',
    'Guests': '3',
    'Bathrooms': '1',
    'Nightly price': '120.5',
    'Governorate': 'Cairo',
    'Detailed property address': 'Test street',
  };
  for (final entry in values.entries) {
    await tester.enterText(
      await _fieldFinderAndScroll(tester, entry.key),
      entry.value,
    );
  }
}

Future<void> _choosePropertyImages(WidgetTester tester) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  final pickerButton = find.ancestor(
    of: find.byIcon(Icons.add_photo_alternate_outlined),
    matching: find.byType(OutlinedButton),
  );
  await _scrollTo(tester, pickerButton);
  await tester.tap(pickerButton);
  await tester.pumpAndSettle();
}

Future<void> _tapCreateProperty(
  WidgetTester tester, {
  String label = 'Create and submit for review',
}) async {
  FocusManager.instance.primaryFocus?.unfocus();
  _hideSnackbar(tester);
  await tester.pumpAndSettle();
  final button = find.ancestor(
    of: find.text(label),
    matching: find.byType(FilledButton),
  );
  await _scrollTo(tester, button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void _hideSnackbar(WidgetTester tester) {
  tester
      .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
      .clearSnackBars();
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
  await tester.pumpAndSettle();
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
        if (widget.selectedLocation != null)
          const Text('Property location pin selected'),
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

class _FakeImagePickerPlatform extends ImagePickerPlatform {
  @override
  Future<List<XFile>> getMultiImageWithOptions({
    MultiImagePickerOptions options = const MultiImagePickerOptions(),
  }) async => [
    XFile('${Directory.current.path}\\assets\\images\\onBoarding1.png'),
    XFile('${Directory.current.path}\\assets\\images\\onBoarding2.png'),
    XFile('${Directory.current.path}\\assets\\images\\onBoarding3.png'),
    XFile('${Directory.current.path}\\assets\\images\\register_image.png'),
  ];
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

  CreatePropertyRequest? createdRequest;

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
  Future<String> createProperty(CreatePropertyRequest request) async {
    createdRequest = request;
    return 'property-id';
  }

  @override
  Future<void> uploadPropertyImages(
    String propertyId,
    List<String> paths, {
    Set<String> alreadyUploadedPaths = const {},
    void Function(String)? onImageUploaded,
    void Function(PropertyImageMetadata)? onImageMetadataReceived,
    ProgressCallback? onSendProgress,
  }) async {
    for (final path in paths) {
      onImageUploaded?.call(path);
    }
  }

  @override
  Future<String?> submitProperty(String propertyId) async => 'Published';
}
