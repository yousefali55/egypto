import 'package:dio/dio.dart';
import 'package:egypto/core/di/dependency_injection.dart';
import 'package:egypto/core/networking/api_service.dart';
import 'package:egypto/core/theming/app_theme.dart';
import 'package:egypto/features/host_properties/data/models/create_property_request.dart';
import 'package:egypto/features/host_properties/data/repository/host_properties_repo.dart';
import 'package:egypto/features/host_properties/screens/host_property_management_screen.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() async => getIt.reset());

  testWidgets('editing, image confirmations, and availability are reachable', (
    tester,
  ) async {
    final repository = _HostPropertiesRepo();
    getIt.registerSingleton<HostPropertiesRepo>(repository);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(428, 875),
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: S.delegate.supportedLocales,
          home: const HostPropertyManagementScreen(propertyId: propertyId),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final strings = S.of(
      tester.element(find.byType(HostPropertyManagementScreen)),
    );
    expect(find.byType(TextFormField), findsWidgets);

    await tester.tap(find.text(strings.managePropertyImagesTab));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, imageId);
    await tester.tap(find.text(strings.deletePropertyImage));
    await tester.pumpAndSettle();
    expect(find.text(strings.deletePropertyImageConfirmation), findsOneWidget);
    await tester.tap(find.text(strings.cancel));
    await tester.pumpAndSettle();

    await tester.tap(find.text(strings.manageAvailabilityTab));
    await tester.pumpAndSettle();
    expect(find.text(strings.availabilityReadOnlyNote), findsOneWidget);
    expect(repository.availabilityQueries, hasLength(1));
    expect(find.textContaining('"available": true'), findsOneWidget);
  });
}

const propertyId = 'c0a80101-0000-4000-8000-000000000001';
const imageId = 'c0a80101-0000-4000-8000-000000000002';

class _HostPropertiesRepo extends HostPropertiesRepo {
  _HostPropertiesRepo() : super(ApiService(Dio()));

  final List<(String, int, int)> availabilityQueries = [];

  @override
  Future<Map<String, dynamic>> getHostProperty(String id) async => {
    'id': id,
    'title': 'Cairo home',
    'description': 'Existing description',
    'beds': 2,
    'rooms': 3,
    'guests': 4,
    'bathrooms': 1,
    'nightlyPrice': 1200,
    'amenityIds': <String>[],
    'location': {
      'country': 'Egypt',
      'governorate': 'Cairo',
      'city': 'Cairo',
      'district': 'Downtown',
      'street': 'Street 1',
      'buildingNumber': '2',
      'address': 'Street 1, Downtown',
      'latitude': 30.06,
      'longitude': 31.22,
    },
  };

  @override
  Future<List<Amenity>> getAmenities() async => const [];

  @override
  Future<Object?> getPropertyAvailability({
    required String propertyId,
    required int month,
    required int year,
  }) async {
    availabilityQueries.add((propertyId, month, year));
    return [
      {'available': true},
    ];
  }
}
