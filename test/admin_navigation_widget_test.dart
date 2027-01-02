import 'package:dio/dio.dart';
import 'package:egypto/core/di/dependency_injection.dart';
import 'package:egypto/core/navigation/floating_bottom_nav_bar.dart';
import 'package:egypto/core/navigation/screens/main_navigation_screen.dart';
import 'package:egypto/core/networking/api_service.dart';
import 'package:egypto/core/security/refresh_token_service.dart';
import 'package:egypto/core/security/token_storage.dart';
import 'package:egypto/core/theming/app_theme.dart';
import 'package:egypto/features/admin/data/models/admin_pending_page.dart';
import 'package:egypto/features/admin/data/models/admin_booking.dart';
import 'package:egypto/features/admin/data/repository/admin_repo.dart';
import 'package:egypto/features/admin/presentation/cubit/admin_cubit.dart';
import 'package:egypto/features/bookings/data/models/booking_models.dart';
import 'package:egypto/features/bookings/data/repository/booking_repository.dart';
import 'package:egypto/features/bookings/presentation/cubit/guest_booking_cubit.dart';
import 'package:egypto/features/home/data/models/search_properties_page.dart';
import 'package:egypto/features/home/data/models/search_properties_filters.dart';
import 'package:egypto/features/home/data/repository/home_properties_repo.dart';
import 'package:egypto/features/home/presentation/cubit/home_properties_cubit.dart';
import 'package:egypto/features/host_properties/data/models/create_property_request.dart';
import 'package:egypto/features/host_properties/data/repository/host_properties_repo.dart';
import 'package:egypto/features/host_properties/presentation/cubit/property_creation_cubit.dart';
import 'package:egypto/features/my_account/data/models/user_profile_model.dart';
import 'package:egypto/features/my_account/data/repository/my_account_repo.dart';
import 'package:egypto/features/my_account/presentation/cubit/my_account_cubit.dart';
import 'package:egypto/features/location/data/cubit/loction_cubit.dart';
import 'package:egypto/features/location/data/repository/location_repository.dart';
import 'package:egypto/features/location/data/models/location_place.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() async => getIt.reset());

  testWidgets('admin profile opens only the Admin destinations', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(428, 875);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _registerDependencies(
      const UserProfileModel(
        id: 'admin-id',
        firstName: 'Admin',
        lastName: 'Account',
        email: 'admin@example.test',
        isAdmin: true,
      ),
    );

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    final navigation = find.byType(FloatingBottomNavBar);
    for (final destination in [
      'Identity',
      'Pending Properties',
      'Payments',
      'Bookings',
      'Add property',
      'Profile',
    ]) {
      expect(
        find.descendant(of: navigation, matching: find.text(destination)),
        findsOneWidget,
      );
    }
    expect(find.text('Home'), findsNothing);
    expect(find.text('Messages'), findsNothing);
    expect(find.text('Become a Host'), findsNothing);
    expect(find.text('My properties'), findsNothing);

    await tester.tap(
      find.descendant(
        of: navigation,
        matching: find.text('Pending Properties'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('There are no pending properties.'), findsOneWidget);
  });

  testWidgets('non-admin profile keeps the existing Guest navigation', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(428, 875);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _registerDependencies(
      const UserProfileModel(
        id: 'guest-id',
        firstName: 'Guest',
        lastName: 'Account',
        email: 'guest@example.test',
      ),
    );

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    final navigation = find.byType(FloatingBottomNavBar);
    for (final destination in ['Home', 'Messages', 'My bookings', 'Account']) {
      expect(
        find.descendant(of: navigation, matching: find.text(destination)),
        findsOneWidget,
      );
    }
    expect(find.text('Identity'), findsNothing);
    expect(find.text('Pending Properties'), findsNothing);
    expect(find.text('Explore'), findsNothing);

    await tester.tap(
      find.descendant(of: navigation, matching: find.text('My bookings')),
    );
    await tester.pumpAndSettle();
    expect(find.text('No bookings yet'), findsOneWidget);

    await tester.tap(
      find.descendant(of: navigation, matching: find.text('Home')),
    );
    await tester.pumpAndSettle();
    expect(find.text('No bookings yet'), findsNothing);

    await tester.tap(
      find.descendant(of: navigation, matching: find.text('Messages')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Coming Soon to Egypto!'), findsOneWidget);
    expect(
      find.text(
        "We're preparing a better way for guests and hosts to connect. Stay tuned!",
      ),
      findsOneWidget,
    );
  });

  testWidgets('Host navigation retains My bookings in Account', (tester) async {
    tester.view.physicalSize = const Size(428, 875);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _registerDependencies(
      const UserProfileModel(
        id: 'host-id',
        firstName: 'Host',
        lastName: 'Account',
        email: 'host@example.test',
        isHost: true,
      ),
    );

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    final navigation = find.byType(FloatingBottomNavBar);
    for (final destination in ['Home', 'Messages', 'Account', 'Add property']) {
      expect(
        find.descendant(of: navigation, matching: find.text(destination)),
        findsOneWidget,
      );
    }
    expect(
      find.descendant(of: navigation, matching: find.text('My bookings')),
      findsNothing,
    );
  });

  testWidgets('Admin destinations follow Arabic RTL localization', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(428, 875);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _registerDependencies(
      const UserProfileModel(
        id: 'admin-id',
        firstName: 'Admin',
        lastName: 'Account',
        email: 'admin@example.test',
        isAdmin: true,
      ),
    );

    await tester.pumpWidget(_app(locale: const Locale('ar')));
    await tester.pumpAndSettle();

    final identityLabel = find.text('الهوية');
    expect(identityLabel, findsOneWidget);
    expect(Directionality.of(tester.element(identityLabel)), TextDirection.rtl);
  });

  testWidgets('Guest Messages Coming Soon follows Arabic RTL', (tester) async {
    tester.view.physicalSize = const Size(428, 875);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _registerDependencies(
      const UserProfileModel(
        id: 'guest-id',
        firstName: 'Guest',
        lastName: 'Account',
        email: 'guest@example.test',
      ),
    );

    await tester.pumpWidget(_app(locale: const Locale('ar')));
    await tester.pumpAndSettle();

    final navigation = find.byType(FloatingBottomNavBar);
    await tester.tap(
      find.descendant(of: navigation, matching: find.text('الرسائل')),
    );
    await tester.pumpAndSettle();

    final title = find.text('قريبًا في Egypto!');
    expect(title, findsOneWidget);
    expect(Directionality.of(tester.element(title)), TextDirection.rtl);
  });
}

Widget _app({Locale locale = const Locale('en')}) => ScreenUtilInit(
  designSize: const Size(428, 875),
  child: MaterialApp(
    locale: locale,
    theme: AppTheme.lightTheme,
    localizationsDelegates: const [
      S.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: S.delegate.supportedLocales,
    home: const MainNavigationScreen(),
  ),
);

Future<void> _registerDependencies(UserProfileModel profile) async {
  final tokenStorage = TokenStorage(_MemorySecureStorage());
  await tokenStorage.saveToken(accessToken: 'access', refreshToken: 'refresh');
  final profileRepository = _ProfileRepo(profile);
  final refreshService = RefreshTokenService(
    apiService: ApiService(Dio()),
    tokenStorage: tokenStorage,
  );
  getIt.registerFactory<MyAccountCubit>(
    () => MyAccountCubit(profileRepository, tokenStorage, refreshService),
  );
  getIt.registerFactory<HomePropertiesCubit>(
    () => HomePropertiesCubit(_HomeRepo()),
  );
  getIt.registerFactory<AdminCubit>(() => AdminCubit(_AdminRepo()));
  getIt.registerFactory<PropertyCreationCubit>(
    () => PropertyCreationCubit(_HostPropertiesRepo()),
  );
  getIt.registerFactory<GuestBookingsCubit>(
    () => GuestBookingsCubit(_GuestBookingRepo()),
  );
  getIt.registerFactory<LocationCubit>(() => LocationCubit(_LocationRepo()));
}

class _LocationRepo implements LocationRepository {
  @override
  Future<LocationCoordinatesResolution> getCurrentCoordinates() async =>
      const LocationCoordinatesResolution(coordinates: null);

  @override
  Future<LocationResolution> resolve({
    required String languageCode,
    bool forceRefresh = false,
  }) async => const LocationResolution(place: null);

  @override
  Future<bool> openAppSettings() async => false;

  @override
  Future<bool> openLocationSettings() async => false;
}

class _GuestBookingRepo extends BookingRepository {
  _GuestBookingRepo() : super(ApiService(Dio()));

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

class _ProfileRepo extends MyAccountRepo {
  _ProfileRepo(this.profile) : super(ApiService(Dio()));

  final UserProfileModel profile;

  @override
  Future<UserProfileModel> getProfile() async => profile;
}

class _HomeRepo extends HomePropertiesRepo {
  _HomeRepo() : super(ApiService(Dio()));

  @override
  Future<SearchPropertiesPage> searchProperties({
    SearchPropertiesFilters filters = const SearchPropertiesFilters(),
    int pageNumber = 1,
    int pageSize = 20,
  }) async => const SearchPropertiesPage(
    items: [],
    pageNumber: 1,
    totalPages: 0,
    totalCount: 0,
    hasPreviousPage: false,
    hasNextPage: false,
  );
}

class _AdminRepo extends AdminRepo {
  _AdminRepo() : super(ApiService(Dio()), Dio());

  @override
  Future<AdminPendingPage> getPendingIdentity({
    required int pageNumber,
    required int pageSize,
  }) async => _emptyPage;

  @override
  Future<AdminPendingPage> getPendingProperties({
    required int pageNumber,
    required int pageSize,
  }) async => _emptyPage;

  @override
  Future<AdminBookingPage> getAdminBookings({
    required int pageNumber,
    required int pageSize,
  }) async => const AdminBookingPage(
    items: [],
    pageNumber: 1,
    pageSize: 20,
    totalPages: 0,
    totalCount: 0,
    hasPreviousPage: false,
    hasNextPage: false,
  );
}

class _HostPropertiesRepo extends HostPropertiesRepo {
  _HostPropertiesRepo() : super(ApiService(Dio()));

  @override
  Future<List<Amenity>> getAmenities() async => const [];
}

const _emptyPage = AdminPendingPage(
  items: [],
  pageNumber: 1,
  totalPages: 0,
  totalCount: 0,
  hasPreviousPage: false,
  hasNextPage: false,
);

class _MemorySecureStorage extends FlutterSecureStorage {
  final Map<String, String> _values = {};

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value == null) {
      _values.remove(key);
    } else {
      _values[key] = value;
    }
  }

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => _values[key];

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    _values.remove(key);
  }
}
