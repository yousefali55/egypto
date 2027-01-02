import 'package:dio/dio.dart';
import 'package:egypto/core/di/dependency_injection.dart';
import 'package:egypto/core/networking/api_service.dart';
import 'package:egypto/core/theming/app_theme.dart';
import 'package:egypto/features/home/data/models/search_properties_page.dart';
import 'package:egypto/features/home/data/models/search_properties_filters.dart';
import 'package:egypto/features/home/data/repository/home_properties_repo.dart';
import 'package:egypto/features/home/presentation/cubit/home_properties_cubit.dart';
import 'package:egypto/features/home/presentaion/home_screen.dart';
import 'package:egypto/features/location/data/cubit/loction_cubit.dart';
import 'package:egypto/features/location/data/models/location_place.dart';
import 'package:egypto/features/location/data/repository/location_repository.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late _FakeLocationRepository locationRepository;
  late _EmptyHomePropertiesRepo propertiesRepository;

  setUp(() async {
    await getIt.reset();
    locationRepository = _FakeLocationRepository();
    propertiesRepository = _EmptyHomePropertiesRepo();
    getIt.registerFactory<HomePropertiesCubit>(
      () => HomePropertiesCubit(propertiesRepository),
    );
    getIt.registerFactory<LocationCubit>(
      () => LocationCubit(locationRepository),
    );
  });

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets('shows the detected place and does not refetch on rebuild', (
    tester,
  ) async {
    late StateSetter rebuildHome;
    await tester.pumpWidget(
      ScreenUtilInit(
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
          home: StatefulBuilder(
            builder: (context, setState) {
              rebuildHome = setState;
              return const HomeScreen();
            },
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));

    expect(find.text('Port Said, Egypt'), findsOneWidget);
    expect(find.text('Cairo, Egypt'), findsNothing);
    expect(locationRepository.requestCount, 1);

    rebuildHome(() {});
    await tester.pump();

    expect(locationRepository.requestCount, 1);
    expect(find.text('Port Said, Egypt'), findsOneWidget);
  });

  testWidgets('permission failure leaves Home usable and location can retry', (
    tester,
  ) async {
    locationRepository.failure = LocationFailure.permissionDenied;
    await tester.pumpWidget(
      ScreenUtilInit(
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
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));

    expect(find.text('Location unavailable'), findsOneWidget);
    expect(find.text('Search...'), findsOneWidget);

    await tester.tap(find.text('Location unavailable'));
    await tester.pumpAndSettle();

    expect(locationRepository.requestCount, 2);
    expect(
      find.text('Location permission was denied. Tap to try again.'),
      findsOneWidget,
    );
  });

  testWidgets('property cards have no favorite action and remain tappable', (
    tester,
  ) async {
    propertiesRepository.items = const [
      SearchProperty(
        id: 'property-1',
        title: 'Port Said flat',
        nightlyPrice: 100,
        city: 'Port Said',
        coverImageUrl: null,
      ),
    ];
    await tester.pumpWidget(
      ScreenUtilInit(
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
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Port Said flat'), findsOneWidget);
    expect(find.byIcon(Icons.favorite_border), findsNothing);
    expect(find.byIcon(Icons.favorite_rounded), findsNothing);
    final title = find.text('Port Said flat');
    final cardTap = find.ancestor(of: title, matching: find.byType(InkWell));
    expect(
      tester
          .widgetList<InkWell>(cardTap)
          .any((inkWell) => inkWell.onTap != null),
      isTrue,
    );
  });
}

class _FakeLocationRepository implements LocationRepository {
  int requestCount = 0;
  LocationFailure? failure;

  @override
  Future<LocationCoordinatesResolution> getCurrentCoordinates() async =>
      const LocationCoordinatesResolution(failure: LocationFailure.unavailable);

  @override
  Future<LocationResolution> resolve({
    required String languageCode,
    bool forceRefresh = false,
  }) async {
    requestCount++;
    return LocationResolution(
      place: failure == null
          ? LocationPlace(
              name: 'Port Said, Egypt',
              resolvedAt: DateTime.utc(2026, 12, 28),
              languageCode: languageCode,
            )
          : null,
      failure: failure,
    );
  }

  @override
  Future<bool> openAppSettings() async => true;

  @override
  Future<bool> openLocationSettings() async => true;
}

class _EmptyHomePropertiesRepo extends HomePropertiesRepo {
  _EmptyHomePropertiesRepo() : super(ApiService(Dio()));

  List<SearchProperty> items = const [];

  @override
  Future<SearchPropertiesPage> searchProperties({
    SearchPropertiesFilters filters = const SearchPropertiesFilters(),
    int pageNumber = 1,
    int pageSize = 20,
  }) async => SearchPropertiesPage(
    items: items,
    pageNumber: pageNumber,
    totalPages: 1,
    totalCount: 0,
    hasPreviousPage: false,
    hasNextPage: false,
  );
}
