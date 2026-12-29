import 'package:dio/dio.dart';
import 'package:egypto/core/di/dependency_injection.dart';
import 'package:egypto/core/networking/api_constants.dart';
import 'package:egypto/core/networking/api_service.dart';
import 'package:egypto/core/theming/app_theme.dart';
import 'package:egypto/features/bookings/data/models/booking_models.dart';
import 'package:egypto/features/bookings/data/repository/booking_repository.dart';
import 'package:egypto/features/bookings/presentation/cubit/guest_booking_cubit.dart';
import 'package:egypto/features/bookings/presentation/screens/guest_bookings_screen.dart';
import 'package:egypto/features/bookings/presentation/widgets/booking_cover_image.dart';
import 'package:egypto/features/my_account/data/models/user_profile_model.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const imagePath = '/api/v1/media/properties/property-1/cover.jpg';
  late _BookingRepository repository;

  setUp(() async {
    await getIt.reset();
    repository = _BookingRepository();
    getIt.registerFactory<BookingDetailsCubit>(
      () => BookingDetailsCubit(repository),
    );
  });

  tearDown(() async => getIt.reset());

  testWidgets('guest booking details displays its cover image URL', (
    tester,
  ) async {
    repository.booking = _booking(coverImageUrl: imagePath);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    final cover = tester.widget<BookingCoverImage>(
      find.byType(BookingCoverImage),
    );
    expect(cover.path, imagePath);

    final image = tester.widget<Image>(find.byType(Image));
    expect(
      (image.image as NetworkImage).url,
      ApiConstants.resolveMediaUrl(imagePath),
    );
  });

  testWidgets('missing booking cover image does not break details', (
    tester,
  ) async {
    repository.booking = _booking();
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.text('Waterfront apartment'), findsOneWidget);
    expect(find.byType(BookingCoverImage), findsNothing);
  });

  testWidgets('empty booking cover image is omitted safely', (tester) async {
    repository.booking = _booking(coverImageUrl: '  ');
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.text('Waterfront apartment'), findsOneWidget);
    expect(find.byType(BookingCoverImage), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('invalid booking cover image shows a safe placeholder', (
    tester,
  ) async {
    repository.booking = _booking(coverImageUrl: 'property-1/cover.jpg');
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.text('Waterfront apartment'), findsOneWidget);
    expect(find.byType(BookingCoverImage), findsOneWidget);
    expect(find.byIcon(Icons.apartment_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);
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
    home: BookingDetailScreen(
      bookingId: 'booking-1',
      profile: const UserProfileModel(
        firstName: 'Guest',
        lastName: 'User',
        email: 'guest@example.test',
      ),
    ),
  ),
);

BookingDetails _booking({String? coverImageUrl}) => BookingDetails(
  id: 'booking-1',
  propertyId: 'property-1',
  propertyTitle: 'Waterfront apartment',
  status: 'Confirmed',
  coverImageUrl: coverImageUrl,
);

class _BookingRepository extends BookingRepository {
  _BookingRepository() : super(ApiService(Dio()));

  BookingDetails booking = _booking();

  @override
  Future<BookingDetails> getBookingDetails(String bookingId) async => booking;
}
