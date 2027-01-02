import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:egypto/core/networking/api_error_handler.dart';
import 'package:egypto/core/networking/api_service.dart';
import 'package:egypto/features/bookings/data/models/booking_models.dart';
import 'package:egypto/features/bookings/data/models/payment_receipt_file.dart';
import 'package:egypto/features/bookings/data/models/property_details.dart';
import 'package:egypto/features/bookings/data/repository/booking_repository.dart';
import 'package:egypto/features/bookings/presentation/cubit/guest_booking_cubit.dart';
import 'package:egypto/features/bookings/presentation/cubit/host_bookings_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'guest history fetches pages on demand and appends the next page',
    () async {
      final repository = _BookingRepository();
      repository.guestPages = [
        _guestPage(
          items: [_booking('booking-1')],
          pageNumber: 1,
          hasNextPage: true,
        ),
        _guestPage(
          items: [_booking('booking-2')],
          pageNumber: 2,
          hasNextPage: false,
        ),
      ];
      final cubit = GuestBookingsCubit(repository);

      await cubit.loadFirstPage();
      expect(repository.guestPageCalls, [1]);
      expect((cubit.state as GuestBookingsLoaded).page.items, hasLength(1));

      await cubit.loadNextPage();
      final loaded = cubit.state as GuestBookingsLoaded;
      expect(repository.guestPageCalls, [1, 2]);
      expect(loaded.page.items.map((item) => item.id), [
        'booking-1',
        'booking-2',
      ]);
      expect(loaded.page.hasNextPage, isFalse);

      await cubit.close();
    },
  );

  test(
    'host decision uses actual result and refreshes the pending list',
    () async {
      final repository = _BookingRepository();
      repository.hostPages = [
        _hostPage([_hostRequest('booking-1'), _hostRequest('booking-2')]),
        _hostPage([_hostRequest('booking-2')]),
      ];
      final cubit = HostBookingsCubit(repository);

      await cubit.loadFirstPage();
      await cubit.accept('booking-1');

      final loaded = cubit.state as HostBookingsLoaded;
      expect(repository.acceptedIds, ['booking-1']);
      expect(repository.hostPageCalls, [1, 1]);
      expect(loaded.page.items.map((item) => item.id), ['booking-2']);
      expect(loaded.lastDecision?.status, 'Confirmed');
      expect(loaded.lastDecision?.paymentStatus, 'Held');

      await cubit.close();
    },
  );

  test('non-pending host bookings cannot be accepted or rejected', () async {
    for (final status in [
      'AwaitingPayment',
      'PendingPaymentReview',
      'Expired',
      'Confirmed',
      'Rejected',
      'Cancelled',
    ]) {
      final repository = _BookingRepository()
        ..hostPages = [
          _hostPage([_hostRequest('booking-1', status: status)]),
        ];
      final cubit = HostBookingsCubit(repository);

      await cubit.loadFirstPage();
      await cubit.accept('booking-1');
      await cubit.reject('booking-1');

      expect(repository.acceptedIds, isEmpty);
      expect(repository.rejectedIds, isEmpty);
      expect(
        (cubit.state as HostBookingsLoaded).operationError,
        isA<BookingApiException>(),
      );
      await cubit.close();
    }
  });

  test(
    'host queue hides bookings that have not passed payment review',
    () async {
      final repository = _BookingRepository()
        ..hostPages = [
          _hostPage([
            _hostRequest('unpaid', status: 'AwaitingPayment'),
            _hostRequest('review', status: 'PendingPaymentReview'),
            _hostRequest('pending'),
            _hostRequest('confirmed', status: 'Confirmed'),
          ]),
        ];
      final cubit = HostBookingsCubit(repository);

      await cubit.loadFirstPage();

      expect(
        (cubit.state as HostBookingsLoaded).page.items.map((item) => item.id),
        ['pending', 'confirmed'],
      );
      await cubit.close();
    },
  );

  test(
    'host filtering preserves next-page loading when page one is filtered',
    () async {
      final repository = _BookingRepository()
        ..hostPages = [
          _hostPage([
            _hostRequest('unpaid', status: 'AwaitingPayment'),
          ], hasNextPage: true),
          _hostPage([_hostRequest('pending')]),
        ];
      final cubit = HostBookingsCubit(repository);

      await cubit.loadFirstPage();
      expect((cubit.state as HostBookingsLoaded).page.items, isEmpty);
      expect((cubit.state as HostBookingsLoaded).page.hasNextPage, isTrue);

      await cubit.loadNextPage();
      expect(
        (cubit.state as HostBookingsLoaded).page.items.map((item) => item.id),
        ['pending'],
      );
      expect(repository.hostPageCalls, [1, 2]);
      await cubit.close();
    },
  );

  test('repeated host decision clicks call the repository only once', () async {
    final repository = _BookingRepository()
      ..hostPages = [
        _hostPage([_hostRequest('booking-1')]),
        _hostPage([]),
      ]
      ..acceptCompleter = Completer<BookingDecisionResponse>();
    final cubit = HostBookingsCubit(repository);

    await cubit.loadFirstPage();
    final first = cubit.accept('booking-1');
    final repeated = cubit.accept('booking-1');

    expect(repository.acceptedIds, ['booking-1']);
    repository.acceptCompleter!.complete(
      BookingDecisionResponse(
        id: 'booking-1',
        status: 'Confirmed',
        paymentStatus: 'Held',
      ),
    );
    await Future.wait([first, repeated]);

    expect(repository.acceptedIds, ['booking-1']);
    expect(repository.hostPageCalls, [1, 1]);
    await cubit.close();
  });

  test(
    'host decision success remains separate from list refresh failure',
    () async {
      final repository = _BookingRepository()
        ..hostPages = [
          _hostPage([_hostRequest('booking-1')]),
        ]
        ..hostRefreshError = StateError('refresh failed');
      final cubit = HostBookingsCubit(repository);

      await cubit.loadFirstPage();
      await cubit.accept('booking-1');

      final loaded = cubit.state as HostBookingsLoaded;
      expect(loaded.lastDecision?.status, 'Confirmed');
      expect(loaded.operationError, isNull);
      expect(loaded.loadMoreError, isA<StateError>());
      expect(loaded.page.items, isEmpty);
      await cubit.close();
    },
  );

  test(
    'host status filter is retained across pages and can be cleared',
    () async {
      final repository = _BookingRepository()
        ..hostPages = [
          _hostPage([_hostRequest('booking-1')], hasNextPage: true),
          _hostPage([_hostRequest('booking-2')]),
          _hostPage([_hostRequest('booking-3')]),
        ];
      final cubit = HostBookingsCubit(repository);

      await cubit.loadFirstPage(status: 'Pending');
      await cubit.loadNextPage();

      expect(repository.hostStatusCalls, ['Pending', 'Pending']);
      expect((cubit.state as HostBookingsLoaded).statusFilter, 'Pending');

      await cubit.loadFirstPage(status: '');

      expect(repository.hostStatusCalls.last, isNull);
      expect((cubit.state as HostBookingsLoaded).statusFilter, isNull);
      await cubit.close();
    },
  );

  test(
    'booking creation failure keeps loaded property and date context',
    () async {
      final repository = _BookingRepository()
        ..property = const PropertyDetails(
          id: 'property-1',
          title: 'Waterfront apartment',
        )
        ..createError = const BookingApiException(
          code: 'DatesUnavailable',
          statusCode: 409,
        );
      final cubit = GuestBookingCubit(repository);
      final checkIn = DateTime(2026, 11, 10);
      final checkOut = DateTime(2026, 11, 15);

      await cubit.loadProperty('property-1');
      await cubit.createBooking(
        propertyId: 'property-1',
        checkInDate: checkIn,
        checkOutDate: checkOut,
      );

      final failure = cubit.state as BookingFlowFailure;
      expect(failure.property?.id, 'property-1');
      expect(failure.error, isA<BookingApiException>());
      expect(repository.bookingDates, [checkIn, checkOut]);
      expect(repository.createCalls, 1);

      repository.createError = null;
      await cubit.createBooking(
        propertyId: 'property-1',
        checkInDate: checkIn,
        checkOutDate: checkOut,
      );

      expect(cubit.state, isA<BookingCreated>());
      expect(repository.createCalls, 2);

      await cubit.close();
    },
  );

  test(
    'repeated booking calls while loading produce one API request',
    () async {
      final repository = _BookingRepository()
        ..property = const PropertyDetails(
          id: 'property-1',
          title: 'Waterfront apartment',
        )
        ..createCompleter = Completer<BookingDetails>();
      final cubit = GuestBookingCubit(repository);
      final checkIn = DateTime(2026, 11, 10);
      final checkOut = DateTime(2026, 11, 15);

      await cubit.loadProperty('property-1');
      final first = cubit.createBooking(
        propertyId: 'property-1',
        checkInDate: checkIn,
        checkOutDate: checkOut,
      );
      final second = cubit.createBooking(
        propertyId: 'property-1',
        checkInDate: checkIn,
        checkOutDate: checkOut,
      );

      expect(repository.createCalls, 1);
      expect(cubit.state, isA<BookingCreating>());

      repository.createCompleter!.complete(_booking('booking-1'));
      await Future.wait([first, second]);

      expect(cubit.state, isA<BookingCreated>());
      await cubit.createBooking(
        propertyId: 'property-1',
        checkInDate: checkIn,
        checkOutDate: checkOut,
      );
      expect(repository.createCalls, 1);

      await cubit.close();
    },
  );

  test('guest dispute submits the reason and exposes success state', () async {
    final repository = _BookingRepository();
    final cubit = BookingDetailsCubit(repository);

    await cubit.load('booking-1');
    final submitted = await cubit.raiseDispute(
      bookingId: 'booking-1',
      reason: 'The listing did not match the booking.',
    );

    expect(submitted, isTrue);
    expect(repository.disputedBookingIds, ['booking-1']);
    expect(repository.disputeReasons, [
      'The listing did not match the booking.',
    ]);
    expect((cubit.state as BookingDetailsLoaded).disputeSubmitted, isTrue);

    await cubit.close();
  });

  test('receipt upload refreshes status and cannot be resubmitted', () async {
    final repository = _BookingRepository()
      ..bookingDetailsQueue = [
        _booking('booking-1', status: 'AwaitingPayment'),
        _booking('booking-1', status: 'PendingPaymentReview'),
      ]
      ..receiptCompleter = Completer<void>();
    final cubit = BookingDetailsCubit(repository);

    await cubit.load('booking-1');
    final receipt = _receipt();
    final first = cubit.submitReceipt(bookingId: 'booking-1', receipt: receipt);
    final duplicate = cubit.submitReceipt(
      bookingId: 'booking-1',
      receipt: receipt,
    );

    expect(repository.receiptCalls, 1);
    expect(await duplicate, isFalse);
    repository.receiptCompleter!.complete();
    expect(await first, isTrue);
    expect(
      (cubit.state as BookingDetailsLoaded).booking.status,
      'PendingPaymentReview',
    );
    expect(repository.bookingDetailCalls, 2);
    expect(
      await cubit.submitReceipt(bookingId: 'booking-1', receipt: receipt),
      isFalse,
    );
    expect(repository.receiptCalls, 1);

    await cubit.close();
  });

  test('failed receipt upload allows a later retry', () async {
    final repository = _BookingRepository()
      ..bookingDetailsQueue = [
        _booking('booking-1', status: 'AwaitingPayment'),
        _booking('booking-1', status: 'PendingPaymentReview'),
      ]
      ..receiptError = StateError('upload failed');
    final cubit = BookingDetailsCubit(repository);
    final receipt = _receipt();

    await cubit.load('booking-1');
    expect(
      await cubit.submitReceipt(bookingId: 'booking-1', receipt: receipt),
      isFalse,
    );
    expect((cubit.state as BookingDetailsLoaded).uploadError, isNotNull);

    repository.receiptError = null;
    expect(
      await cubit.submitReceipt(bookingId: 'booking-1', receipt: receipt),
      isTrue,
    );
    expect(repository.receiptCalls, 2);
    await cubit.close();
  });

  test(
    'receipt retries allow repeated submissions and backend-owned expiry',
    () {
      final now = DateTime(2026, 12, 1, 12);
      final eligible = BookingDetails(
        id: 'booking-1',
        propertyId: 'property-1',
        propertyTitle: 'Apartment',
        status: 'AwaitingPayment',
        receiptAttempts: 1,
        expiresAt: now.add(const Duration(minutes: 1)),
        resubmissionAllowed: true,
      );
      expect(isPaymentReceiptUploadEligible(eligible, now: now), isTrue);
      expect(
        isPaymentReceiptUploadEligible(
          BookingDetails(
            id: 'booking-1',
            propertyId: 'property-1',
            propertyTitle: 'Apartment',
            status: 'AwaitingPayment',
            paymentReceiptSubmitted: false,
            paymentReceiptStatus: 'PendingReview',
          ),
          now: now,
        ),
        isFalse,
      );
      expect(
        isPaymentReceiptUploadEligible(
          BookingDetails(
            id: 'booking-1',
            propertyId: 'property-1',
            propertyTitle: 'Apartment',
            status: 'AwaitingPayment',
            paymentReceiptSubmitted: true,
            paymentReceiptStatus: 'Rejected',
            receiptAttempts: 1,
            resubmissionAllowed: true,
            expiresAt: now.add(const Duration(minutes: 1)),
          ),
          now: now,
        ),
        isTrue,
      );
      expect(
        isPaymentReceiptUploadEligible(
          BookingDetails(
            id: eligible.id,
            propertyId: eligible.propertyId,
            propertyTitle: eligible.propertyTitle,
            status: 'PendingPaymentReview',
            receiptAttempts: eligible.receiptAttempts,
            expiresAt: eligible.expiresAt,
            resubmissionAllowed: eligible.resubmissionAllowed,
          ),
          now: now,
        ),
        isFalse,
      );
      expect(
        isPaymentReceiptUploadEligible(
          BookingDetails(
            id: 'booking-1',
            propertyId: 'property-1',
            propertyTitle: 'Apartment',
            status: 'AwaitingPayment',
            receiptAttempts: 2,
            expiresAt: now.add(const Duration(minutes: 1)),
          ),
          now: now,
        ),
        isTrue,
      );
      expect(
        isPaymentReceiptUploadEligible(
          BookingDetails(
            id: 'booking-1',
            propertyId: 'property-1',
            propertyTitle: 'Apartment',
            status: 'AwaitingPayment',
            expiresAt: now,
          ),
          now: now,
        ),
        isTrue,
      );
    },
  );

  test('booking details keep fallback data when detail API fails', () async {
    final repository = _BookingRepository()
      ..bookingDetailsError = const AppException(
        errorType: AppErrorType.server,
        message: 'Details unavailable',
      )
      ..property = const PropertyDetails(
        id: 'property-fallback',
        title: 'Fallback property',
      );
    final cubit = BookingDetailsCubit(repository);
    addTearDown(cubit.close);
    const fallback = BookingDetails(
      id: 'booking-fallback',
      propertyId: 'property-fallback',
      propertyTitle: 'Fallback property',
      checkInDate: null,
      checkOutDate: null,
      status: 'AwaitingPayment',
      financialSnapshot: BookingFinancialSnapshot(grossAmount: 500),
    );

    await cubit.load('booking-fallback', fallbackBooking: fallback);

    expect(cubit.state, isA<BookingDetailsLoaded>());
    final state = cubit.state as BookingDetailsLoaded;
    expect(state.booking.id, 'booking-fallback');
    expect(state.booking.propertyTitle, 'Fallback property');
    expect(state.booking.financialSnapshot.grossAmount, 500);
    expect(repository.bookingDetailCalls, 1);
  });

  test('confirmed dates block nights but checkout remains exclusive', () async {
    final repository = _BookingRepository()
      ..property = const PropertyDetails(
        id: 'property-1',
        title: 'Waterfront apartment',
      )
      ..confirmedDates = {DateTime(2026, 6, 11)};
    final cubit = GuestBookingCubit(repository);
    await cubit.loadProperty('property-1');

    expect(
      await cubit.validateRangeAvailability(
        DateTime(2026, 6, 10),
        DateTime(2026, 6, 12),
      ),
      AvailabilityRangeResult.unavailable,
    );
    repository.confirmedDates = {DateTime(2026, 6, 12)};
    expect(
      await cubit.validateRangeAvailability(
        DateTime(2026, 6, 10),
        DateTime(2026, 6, 12),
      ),
      AvailabilityRangeResult.available,
    );

    await cubit.close();
  });

  test('valid range and unavailable dates return distinct outcomes', () async {
    final repository = _BookingRepository()
      ..property = const PropertyDetails(
        id: 'property-1',
        title: 'Waterfront apartment',
      )
      ..unavailableDates = {DateTime(2026, 6, 11)};
    final cubit = GuestBookingCubit(repository);
    await cubit.loadProperty('property-1');

    expect(
      await cubit.validateRangeAvailability(
        DateTime(2026, 6, 10),
        DateTime(2026, 6, 12),
      ),
      AvailabilityRangeResult.unavailable,
    );

    repository.unavailableDates = const {};
    expect(
      await cubit.validateRangeAvailability(
        DateTime(2026, 6, 10),
        DateTime(2026, 6, 12),
      ),
      AvailabilityRangeResult.available,
    );
    await cubit.close();
  });

  test('failed availability does not enable booking-date validation', () async {
    final repository = _BookingRepository()
      ..property = const PropertyDetails(
        id: 'property-1',
        title: 'Waterfront apartment',
      )
      ..availabilityError = const FormatException('Malformed availability');
    final cubit = GuestBookingCubit(repository);
    await cubit.loadProperty('property-1');

    expect(
      await cubit.validateRangeAvailability(
        DateTime(2026, 6, 10),
        DateTime(2026, 6, 12),
      ),
      AvailabilityRangeResult.unknown,
    );

    await cubit.close();
  });

  group('availability response parsing', () {
    test('accepts an explicitly empty unavailableDates list', () {
      final availability = PropertyAvailability.fromJson({
        'propertyId': 'property-1',
        'month': 6,
        'year': 2026,
        'unavailableDates': <String>[],
      });

      expect(availability.unavailableDates, isEmpty);
    });

    test('rejects missing, null, malformed, and mismatched availability', () {
      final invalidPayloads = <Map<String, dynamic>>[
        {'propertyId': 'property-1', 'month': 6, 'year': 2026},
        {
          'propertyId': 'property-1',
          'month': 6,
          'year': 2026,
          'unavailableDates': null,
        },
        {
          'propertyId': 'property-1',
          'month': 6,
          'year': 2026,
          'unavailableDates': '2026-06-10',
        },
        {
          'propertyId': 'property-1',
          'month': 6,
          'year': 2026,
          'unavailableDates': ['not-a-date'],
        },
        {
          'propertyId': 'property-1',
          'month': null,
          'year': 2026,
          'unavailableDates': <String>[],
        },
        {
          'propertyId': '',
          'month': 6,
          'year': 2026,
          'unavailableDates': <String>[],
        },
        {
          'propertyId': 'property-1',
          'month': 6,
          'year': 2026,
          'unavailableDates': [42],
        },
        {
          'propertyId': 'property-1',
          'month': 6,
          'year': 2026,
          'unavailableDates': <String>[],
          'confirmedDates': null,
        },
        {
          'propertyId': 'property-1',
          'month': 6,
          'year': 2026,
          'unavailableDates': <String>[],
          'confirmedDates': '2026-06-11',
        },
        {
          'propertyId': 'property-1',
          'month': 6,
          'year': 2026,
          'unavailableDates': <String>[],
          'confirmedDates': ['not-a-date'],
        },
      ];

      for (final payload in invalidPayloads) {
        expect(
          () => PropertyAvailability.fromJson(payload),
          throwsA(isA<FormatException>()),
        );
      }
    });
  });
}

class _BookingRepository extends BookingRepository {
  _BookingRepository() : super(ApiService(Dio()));

  final List<int> guestPageCalls = [];
  final List<int> hostPageCalls = [];
  final List<String?> hostStatusCalls = [];
  final List<String> acceptedIds = [];
  final List<String> rejectedIds = [];
  final List<String> disputedBookingIds = [];
  final List<String> disputeReasons = [];
  List<BookingPage> guestPages = [];
  List<HostBookingPage> hostPages = [];
  List<BookingDetails> bookingDetailsQueue = [];
  BookingDetails? bookingDetails;
  PropertyDetails? property;
  Set<DateTime> confirmedDates = const {};
  Set<DateTime> unavailableDates = const {};
  Object? availabilityError;
  Object? createError;
  Object? hostRefreshError;
  List<DateTime>? bookingDates;
  Completer<BookingDetails>? createCompleter;
  Completer<BookingDecisionResponse>? acceptCompleter;
  int createCalls = 0;
  int bookingDetailCalls = 0;
  int receiptCalls = 0;
  Object? receiptError;
  Object? bookingDetailsError;
  Completer<void>? receiptCompleter;

  @override
  Future<BookingPage> getGuestBookings({
    required int pageNumber,
    required int pageSize,
  }) async {
    guestPageCalls.add(pageNumber);
    return guestPages[pageNumber - 1];
  }

  @override
  Future<HostBookingPage> getHostBookings({
    required int pageNumber,
    required int pageSize,
    String? status,
  }) async {
    hostPageCalls.add(pageNumber);
    hostStatusCalls.add(status);
    if (hostPageCalls.length > 1 && hostRefreshError != null) {
      throw hostRefreshError!;
    }
    return hostPages[hostPageCalls.length - 1];
  }

  @override
  Future<BookingDecisionResponse> acceptBooking(String bookingId) async {
    acceptedIds.add(bookingId);
    final completer = acceptCompleter;
    if (completer != null) return completer.future;
    return BookingDecisionResponse(
      id: bookingId,
      status: 'Confirmed',
      paymentStatus: 'Held',
    );
  }

  @override
  Future<BookingDecisionResponse> rejectBooking(String bookingId) async {
    rejectedIds.add(bookingId);
    return BookingDecisionResponse(
      id: bookingId,
      status: 'Rejected',
      paymentStatus: 'AwaitingReceipt',
    );
  }

  @override
  Future<PropertyDetails> getProperty(String propertyId) async => property!;

  @override
  Future<PropertyAvailability> getPropertyAvailability({
    required String propertyId,
    required int month,
    required int year,
  }) async {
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
  Future<void> raiseDispute({
    required String bookingId,
    required String reason,
  }) async {
    disputedBookingIds.add(bookingId);
    disputeReasons.add(reason);
  }

  @override
  Future<BookingDetails> getBookingDetails(String bookingId) async {
    bookingDetailCalls++;
    final error = bookingDetailsError;
    if (error != null) throw error;
    if (bookingDetailsQueue.isNotEmpty) {
      return bookingDetailsQueue.removeAt(0);
    }
    return bookingDetails ?? _booking(bookingId);
  }

  @override
  Future<void> submitPaymentReceipt({
    required String bookingId,
    required PaymentReceiptFile receipt,
    ProgressCallback? onSendProgress,
  }) async {
    receiptCalls++;
    final completer = receiptCompleter;
    if (completer != null) await completer.future;
    final failure = receiptError;
    if (failure != null) throw failure;
  }

  @override
  Future<BookingDetails> createBooking({
    required String propertyId,
    required DateTime checkInDate,
    required DateTime checkOutDate,
  }) async {
    createCalls++;
    bookingDates = [checkInDate, checkOutDate];
    final completer = createCompleter;
    if (completer != null) return completer.future;
    final failure = createError;
    if (failure != null) throw failure;
    return _booking('booking-1');
  }
}

BookingPage _guestPage({
  required List<BookingDetails> items,
  required int pageNumber,
  required bool hasNextPage,
}) => BookingPage(
  items: items,
  totalCount: items.length,
  pageNumber: pageNumber,
  pageSize: 20,
  totalPages: hasNextPage ? 2 : pageNumber,
  hasNextPage: hasNextPage,
  hasPreviousPage: pageNumber > 1,
);

HostBookingPage _hostPage(
  List<HostBookingRequest> items, {
  bool hasNextPage = false,
}) => HostBookingPage(
  items: items,
  totalCount: items.length,
  pageNumber: 1,
  pageSize: 20,
  totalPages: hasNextPage ? 2 : 1,
  hasNextPage: hasNextPage,
  hasPreviousPage: false,
);

BookingDetails _booking(
  String id, {
  String? status,
  int? receiptAttempts,
  DateTime? expiresAt,
}) => BookingDetails(
  id: id,
  propertyId: 'property-1',
  propertyTitle: 'Apartment',
  status: status,
  receiptAttempts: receiptAttempts,
  expiresAt: expiresAt,
);

PaymentReceiptFile _receipt() => PaymentReceiptFile(
  bytes: Uint8List.fromList([0xff, 0xd8, 0xff]),
  fileName: 'receipt.jpg',
  fileExtension: 'jpg',
  mimeType: 'image/jpeg',
);

HostBookingRequest _hostRequest(String id, {String status = 'Pending'}) =>
    HostBookingRequest(
      id: id,
      guestName: 'Guest',
      propertyTitle: 'Apartment',
      status: status,
    );
