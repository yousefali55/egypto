import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:egypto/core/networking/api_constants.dart';
import 'package:egypto/core/networking/api_service.dart';
import 'package:egypto/features/bookings/data/models/booking_models.dart';
import 'package:egypto/features/bookings/data/models/payment_receipt_error.dart';
import 'package:egypto/features/bookings/data/models/payment_receipt_file.dart';
import 'package:egypto/features/bookings/data/models/property_details.dart';
import 'package:egypto/features/bookings/data/repository/booking_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const bookingId = 'booking-uuid-123';
  const propertyId = 'b2222222-2222-2222-2222-222222222222';
  final requests = <RequestOptions>[];
  final requestBodies = <Uint8List>[];
  final responseStatuses = <int>[];
  var responseStatus = 200;
  Object? responseBody;
  late ApiService service;

  setUp(() {
    requests.clear();
    requestBodies.clear();
    responseStatuses.clear();
    responseStatus = 200;
    responseBody = null;
    final dio = Dio(BaseOptions(baseUrl: 'https://test.invalid/api/v1/'))
      ..httpClientAdapter = _CallbackAdapter((options) async {
        requests.add(options);
        final response = switch (options.path) {
          'bookings' when options.method == 'POST' => {
            'bookingId': bookingId,
            'propertyId': propertyId,
            'checkInDate': '2026-11-10',
            'checkOutDate': '2026-11-15',
            'grossAmount': 500.0,
            'paymentMethod': 'Instapay',
            'instapayUsername': 'https://ipn.eg/S/yousefali55/instapay/5i01XT',
            'paymentWindowExpiresAt': '2026-10-26T10:00:00Z',
            'qrCodeUrl': 'https://ipn.eg/S/yousefali55/instapay/5i01XT',
          },
          'bookings' => _page(
            items: [
              {
                'id': bookingId,
                'propertyTitle': 'Downtown Apartment',
                'checkInDate': '2026-11-10',
                'checkOutDate': '2026-11-15',
                'status': 'AwaitingPayment',
                'grossAmount': 750.0,
                'createdAt': '2026-10-25T10:00:00Z',
              },
            ],
          ),
          'bookings/$bookingId' => {
            'id': bookingId,
            'propertyId': propertyId,
            'propertyTitle': 'Downtown Apartment',
            'propertyCity': 'Cairo',
            'propertyAddress': '15 Street 1, Zamalek, Cairo',
            'checkInDate': '2026-11-10',
            'checkOutDate': '2026-11-15',
            'status': 'AwaitingPayment',
            'financialSnapshot': {
              'nightlyPrice': 150.0,
              'numberOfNights': 5,
              'grossAmount': 750.0,
              'serviceFee': 75.0,
              'hostAmount': 675.0,
            },
            'paymentStatus': 'Held',
            'instapayLink': 'https://ipn.eg/smoke',
            'paymentRejectionReason': null,
            'receiptAttempts': 0,
            'collectionStatus': 'AwaitingReceipt',
            'createdAt': '2026-10-25T10:00:00Z',
            'decidedAt': null,
          },
          'host/bookings' => _page(
            items: [
              {
                'id': bookingId,
                'guestName': 'John Doe',
                'propertyTitle': 'Downtown Apartment',
                'checkInDate': '2026-11-10',
                'checkOutDate': '2026-11-15',
                'grossAmount': 750.0,
                'financialSnapshot': {
                  'grossAmount': 750.0,
                  'numberOfNights': 5,
                },
                'createdAt': '2026-10-25T10:00:00Z',
              },
            ],
          ),
          'host/bookings/$bookingId/accept' => {
            'id': bookingId,
            'status': 'Confirmed',
            'paymentStatus': 'Held',
            'decidedAt': '2026-10-25T12:00:00Z',
            'message': 'Booking accepted successfully.',
          },
          'host/bookings/$bookingId/reject' => {
            'id': bookingId,
            'status': 'Rejected',
            'paymentStatus': 'Held',
            'decidedAt': '2026-10-25T12:00:00Z',
            'message': 'Booking rejected.',
          },
          _ => <String, dynamic>{},
        };
        final status =
            options.method == 'POST' &&
                options.path == 'bookings' &&
                responseStatus == 200
            ? 201
            : responseStatus;
        responseStatuses.add(status);
        return ResponseBody.fromString(
          jsonEncode(responseBody ?? response),
          status,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      }, requestBodies);
    service = ApiService(dio);
  });

  test('create booking sends only property ID and date-only values', () async {
    final booking = await BookingRepository(service).createBooking(
      propertyId: propertyId,
      checkInDate: DateTime(2026, 11, 4, 23, 45),
      checkOutDate: DateTime(2026, 11, 10, 0, 15),
    );

    expect(requests.first.method, 'POST');
    expect(requests.first.path, ApiConstants.bookings);
    expect(requests.first.contentType, Headers.jsonContentType);
    expect(requests.first.data, {
      'propertyId': propertyId,
      'checkInDate': '2026-11-04',
      'checkOutDate': '2026-11-10',
    });
    expect(
      jsonEncode(requests.first.data),
      '{"propertyId":"$propertyId","checkInDate":"2026-11-04","checkOutDate":"2026-11-10"}',
    );
    expect(
      (requests.first.data as Map).keys,
      unorderedEquals(['propertyId', 'checkInDate', 'checkOutDate']),
    );
    expect(booking.id, bookingId);
    expect(booking.propertyId, propertyId);
    expect(booking.checkInDate, DateTime(2026, 11, 10));
    expect(booking.checkOutDate, DateTime(2026, 11, 15));
    expect(booking.financialSnapshot.grossAmount, 500);
    expect(booking.financialSnapshot.serviceFee, isNull);
    expect(booking.status, isNull);
    expect(booking.expiresAt, DateTime.parse('2026-10-26T10:00:00Z'));
    expect(booking.paymentMethod, 'Instapay');
    expect(
      booking.instapayUsername,
      'https://ipn.eg/S/yousefali55/instapay/5i01XT',
    );
    expect(booking.qrCodeUrl, 'https://ipn.eg/S/yousefali55/instapay/5i01XT');
    expect(requests, hasLength(1));
    expect(requests.single.method, 'POST');
    expect(requests.single.path, 'bookings');
    expect(requests.single.responseType, ResponseType.json);
    expect(responseStatuses, [201]);
  });

  test('create booking preserves DatesUnavailable 409 details', () async {
    responseStatus = 409;
    responseBody = {
      'type': 'about:blank',
      'title': 'DatesUnavailable',
      'status': 409,
      'detail': 'The selected dates are no longer available.',
    };

    await expectLater(
      BookingRepository(service).createBooking(
        propertyId: propertyId,
        checkInDate: DateTime(2026, 11, 4),
        checkOutDate: DateTime(2026, 11, 10),
      ),
      throwsA(
        isA<BookingApiException>()
            .having((error) => error.code, 'code', 'DatesUnavailable')
            .having((error) => error.statusCode, 'statusCode', 409),
      ),
    );
  });

  test('guest history and detail requests use documented contracts', () async {
    final page = await service.getGuestBookings(2, 20);
    final detail = await service.getBookingDetails(bookingId);

    expect(requests[0].method, 'GET');
    expect(requests[0].path, ApiConstants.bookings);
    expect(requests[0].queryParameters, {'pageNumber': 2, 'pageSize': 20});
    expect(page.items.single.financialSnapshot.grossAmount, 750);
    expect(page.items.single.propertyTitle, 'Downtown Apartment');
    expect(requests[1].method, 'GET');
    expect(requests[1].path, 'bookings/$bookingId');
    expect(detail.propertyTitle, 'Downtown Apartment');
    expect(detail.propertyAddress, '15 Street 1, Zamalek, Cairo');
    expect(detail.instapayLink, 'https://ipn.eg/smoke');
    expect(detail.expiresAt, isNull);
    expect(detail.financialSnapshot.hostAmount, 675);
    expect(detail.paymentReceiptStatus, 'AwaitingReceipt');
  });

  test('booking details keep receipt review state distinct from rejection', () {
    final booking = BookingDetails.fromJson({
      'id': bookingId,
      'propertyId': propertyId,
      'propertyTitle': 'Downtown Apartment',
      'status': 'AwaitingPayment',
      'collectionStatus': 'Rejected',
      'paymentRejectionReason': 'Receipt is unreadable.',
      'receiptAttempts': 1,
    });

    expect(booking.paymentReceiptStatus, 'Rejected');
    expect(booking.paymentRejectionReason, 'Receipt is unreadable.');
    expect(booking.paymentReceiptSubmitted, isNull);
    expect(booking.receiptAttempts, 1);

    final declined = BookingDetails.fromJson({
      'id': bookingId,
      'propertyId': propertyId,
      'propertyTitle': 'Downtown Apartment',
      'status': 'Rejected',
      'rejectionReason': 'Host declined the booking.',
    });
    expect(declined.rejectionReason, 'Host declined the booking.');
    expect(declined.paymentRejectionReason, isNull);
  });

  test('property and booking media paths parse without reordering', () {
    final details = PropertyDetails.fromJson({
      'id': propertyId,
      'title': 'Property',
      'images': [
        {
          'id': 'second',
          'url': '/api/v1/media/properties/$propertyId/second.jpg',
          'displayOrder': 1,
          'isCover': false,
        },
        {
          'id': 'first',
          'url': '/api/v1/media/properties/$propertyId/first.jpg',
          'displayOrder': 0,
          'isCover': true,
        },
      ],
    });
    final guest = BookingDetails.fromJson({
      'id': bookingId,
      'propertyId': propertyId,
      'propertyTitle': 'Property',
      'coverImageUrl': '/api/v1/media/properties/$propertyId/cover.jpg',
    });
    final host = HostBookingRequest.fromJson({
      'id': bookingId,
      'guestName': 'Guest',
      'propertyTitle': 'Property',
      'property': {
        'coverImageUrl': '/api/v1/media/properties/$propertyId/cover.jpg',
      },
    });

    expect(details.images.map((image) => image.id), ['second', 'first']);
    expect(details.images.map((image) => image.displayOrder), [1, 0]);
    expect(
      guest.coverImageUrl,
      '/api/v1/media/properties/$propertyId/cover.jpg',
    );
    expect(
      host.coverImageUrl,
      '/api/v1/media/properties/$propertyId/cover.jpg',
    );
  });

  test('property details read both supported host ID response shapes', () {
    expect(
      PropertyDetails.fromJson({
        'id': propertyId,
        'title': 'Downtown Apartment',
        'hostId': 'host-1',
      }).hostId,
      'host-1',
    );
    expect(
      PropertyDetails.fromJson({
        'id': propertyId,
        'title': 'Downtown Apartment',
        'host': {'id': 'host-2'},
      }).hostId,
      'host-2',
    );
  });

  test(
    'host requests paginate without inventing pending query parameters',
    () async {
      final page = await service.getHostBookings(1, 20);

      expect(requests.single.method, 'GET');
      expect(requests.single.path, ApiConstants.hostBookings);
      expect(requests.single.queryParameters, {
        'pageNumber': 1,
        'pageSize': 20,
      });
      expect(page.items.single.grossAmount, 750);
      expect(page.items.single.numberOfNights, 5);
    },
  );

  test('accept and reject use booking IDs and bodyless POSTs', () async {
    final accepted = await service.acceptHostBooking(bookingId);
    final rejected = await service.rejectHostBooking(bookingId);

    expect(requests.map((request) => request.method), ['POST', 'POST']);
    expect(requests[0].path, 'host/bookings/$bookingId/accept');
    expect(requests[1].path, 'host/bookings/$bookingId/reject');
    expect(requests.map((request) => request.data), everyElement(isNull));
    expect(accepted.status, 'Confirmed');
    expect(accepted.paymentStatus, 'Held');
    expect(rejected.status, 'Rejected');
    expect(rejected.paymentStatus, 'Held');
  });

  test('receipt upload uses the documented multipart file field', () async {
    final pngBytes = Uint8List.fromList([
      0x89,
      0x50,
      0x4e,
      0x47,
      0x0d,
      0x0a,
      0x1a,
      0x0a,
      0x00,
    ]);
    await BookingRepository(service).submitPaymentReceipt(
      bookingId: bookingId,
      receipt: PaymentReceiptFile(
        bytes: pngBytes,
        fileName: 'receipt.png',
        fileExtension: 'png',
        mimeType: 'image/png',
      ),
    );

    expect(requests.single.method, 'POST');
    expect(requests.single.path, 'bookings/$bookingId/payment-receipt');
    expect(
      requests.single.contentType,
      startsWith('multipart/form-data; boundary='),
    );
    final body = latin1.decode(requestBodies.single);
    expect(body, contains('name="file"; filename="receipt.png"'));
    expect(body, contains('content-type: image/png'));
    expect(body, contains(latin1.decode(pngBytes)));
  });

  test('receipt upload maps documented HTTP failure categories', () async {
    final receipt = PaymentReceiptFile(
      bytes: Uint8List.fromList([0x89, 0x50, 0x4e, 0x47]),
      fileName: 'receipt.png',
      fileExtension: 'png',
      mimeType: 'image/png',
    );
    final failures = {
      400: PaymentReceiptFailure.validation,
      401: PaymentReceiptFailure.unauthorized,
      403: PaymentReceiptFailure.unauthorized,
      404: PaymentReceiptFailure.notFound,
      409: PaymentReceiptFailure.conflict,
      413: PaymentReceiptFailure.payloadTooLarge,
      415: PaymentReceiptFailure.unsupportedMediaType,
      422: PaymentReceiptFailure.validation,
      500: PaymentReceiptFailure.server,
      503: PaymentReceiptFailure.server,
    };

    for (final entry in failures.entries) {
      responseStatus = entry.key;
      await expectLater(
        BookingRepository(service)
            .submitPaymentReceipt(bookingId: bookingId, receipt: receipt),
        throwsA(
          isA<PaymentReceiptException>()
              .having((error) => error.failure, 'failure', entry.value)
              .having((error) => error.statusCode, 'statusCode', entry.key),
        ),
      );
    }
  });
}

Map<String, dynamic> _page({required List<Map<String, dynamic>> items}) => {
  'items': items,
  'totalCount': items.length,
  'pageNumber': 1,
  'pageSize': 20,
  'totalPages': 1,
  'hasNextPage': false,
  'hasPreviousPage': false,
};

class _CallbackAdapter implements HttpClientAdapter {
  _CallbackAdapter(this.callback, this.requestBodies);

  final Future<ResponseBody> Function(RequestOptions) callback;
  final List<Uint8List> requestBodies;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (requestStream != null) {
      final body = BytesBuilder();
      await for (final chunk in requestStream) {
        body.add(chunk);
      }
      requestBodies.add(body.takeBytes());
    }
    return callback(options);
  }

  @override
  void close({bool force = false}) {}
}
