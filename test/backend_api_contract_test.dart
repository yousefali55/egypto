import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:egypto/core/networking/api_constants.dart';
import 'package:egypto/core/networking/api_service.dart';
import 'package:egypto/features/admin/data/models/admin_api_requests.dart';
import 'package:egypto/features/admin/data/repository/admin_repo.dart';
import 'package:egypto/features/bookings/data/models/raise_dispute_request.dart';
import 'package:egypto/features/host_properties/data/models/create_property_request.dart';
import 'package:egypto/features/my_account/data/models/update_instapay_identifier_request.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const bookingId = 'c7eaad0d-a4d8-4a2a-a812-46e1ae9b1c67';
  const propertyId = '475f7139-9e73-4a9d-bfc5-44e5d792eff3';
  const payoutId = '788f40a1-82fb-41a2-8732-43fa49e6e10a';
  final requests = <RequestOptions>[];
  final requestBodies = <Uint8List>[];
  late Dio dio;
  late ApiService service;

  setUp(() {
    requests.clear();
    requestBodies.clear();
    dio = Dio(BaseOptions(baseUrl: 'https://test.invalid/api/v1/'))
      ..httpClientAdapter = _CapturingAdapter(requests, requestBodies);
    service = ApiService(dio);
  });

  test(
    'new booking, property, profile, and logout routes match Swagger',
    () async {
      await service.logout();
      await service.updateInstapayIdentifier(
        const UpdateInstapayIdentifierRequest(identifier: 'host@example'),
      );
      await service.getIdentityVerificationStatus();
      await service.getPropertyAvailability(propertyId, 11, 2026);
      await service.getAdminBookings(2, 15);
      await service.getAdminBookingDetails(bookingId);
      await service.getHostProperty(propertyId);
      await service.updateProperty(
        propertyId,
        const UpdatePropertyRequest(
          title: 'Cairo home',
          description: 'A furnished apartment.',
          beds: 2,
          rooms: 3,
          guests: 4,
          bathrooms: 1,
          nightlyPrice: 1200,
          location: PropertyLocationRequest(
            country: 'Egypt',
            governorate: 'Cairo',
            city: 'Cairo',
            district: 'Zamalek',
            street: 'Street 1',
            buildingNumber: '15',
            address: '15 Street 1',
            latitude: 30.06,
            longitude: 31.22,
          ),
          amenityIds: ['amenity-1'],
        ),
      );
      await service.deletePropertyImage(propertyId, 'image-id');
      await service.setPropertyCoverImage(propertyId, 'image-id');
      await service.reorderPropertyImages(
        propertyId,
        const ReorderPropertyImagesRequest(
          imageOrders: [
            PropertyImageOrderRequest(imageId: 'image-id', displayOrder: 0),
          ],
        ),
      );
      await service.raiseDispute(
        const RaiseDisputeRequest(bookingId: bookingId, reason: 'Issue'),
      );

      expect(requests.map((request) => '${request.method} ${request.path}'), [
        'POST auth/logout',
        'PUT profile/instapay-identifier',
        'GET identity/status',
        'GET properties/$propertyId/availability',
        'GET ${ApiConstants.adminBookings}',
        'GET ${ApiConstants.adminBookings}/$bookingId',
        'GET properties/host/$propertyId',
        'PUT properties/$propertyId',
        'DELETE properties/$propertyId/images/image-id',
        'PUT properties/$propertyId/images/image-id/cover',
        'PUT properties/$propertyId/images/reorder',
        'POST disputes',
      ]);
      expect(requests[3].queryParameters, {'month': 11, 'year': 2026});
      expect(requests[4].queryParameters, {'pageNumber': 2, 'pageSize': 15});
      expect(requests[1].data, {'identifier': 'host@example'});
      expect(requests[7].data['location'], {
        'country': 'Egypt',
        'governorate': 'Cairo',
        'city': 'Cairo',
        'district': 'Zamalek',
        'street': 'Street 1',
        'buildingNumber': '15',
        'address': '15 Street 1',
        'latitude': 30.06,
        'longitude': 31.22,
      });
      expect(requests[10].data, {
        'imageOrders': [
          {'imageId': 'image-id', 'displayOrder': 0},
        ],
      });
      expect(requests[11].data, {'bookingId': bookingId, 'reason': 'Issue'});
    },
  );

  test('account deletion uses bodyless DELETE /profile', () async {
    await service.deleteAccount();

    expect(requests, hasLength(1));
    expect(requests.single.method, 'DELETE');
    expect(requests.single.path, 'profile');
    expect(requests.single.data, isNull);
  });

  test(
    'admin financial and manual-review routes use documented contracts',
    () async {
      const evidence = [1, 2, 3];
      final file = MultipartFile.fromBytes(evidence, filename: 'proof.png');

      await service.getAdminDashboardStats();
      await service.getAdminFinancialQueue('payout', 'pending');
      await service.resolveAdminDispute(
        bookingId,
        const ResolveDisputeRequest(resolution: 'refund', notes: 'Reviewed'),
      );
      await service.executeAdminPayout(
        payoutId,
        120,
        'EGP',
        '2026-11-20T12:30:00Z',
        'transfer-1',
        'host@example',
        file,
      );
      await service.executeAdminRefund(
        payoutId,
        null,
        'EGP',
        '2026-11-20T12:30:00Z',
        'refund-1',
        'guest@example',
        MultipartFile.fromBytes(evidence, filename: 'refund.png'),
      );
      await service.getAdminManualReviewPayments();
      await service.acceptAdminManualReview(
        bookingId,
        const AcceptManualReviewRequest(
          acceptedAmount: 120,
          currency: 'EGP',
          transactionTimestamp: '2026-11-20T12:30:00Z',
          externalReference: 'transfer-1',
        ),
      );
      await service.rejectAdminManualReview(
        bookingId,
        const RejectManualFinancialReviewRequest(reason: 'Unclear evidence'),
      );

      expect(requests.map((request) => '${request.method} ${request.path}'), [
        'GET ${ApiConstants.adminDashboardStats}',
        'GET ${ApiConstants.adminFinancialQueue}',
        'POST ${ApiConstants.adminFinancial}/disputes/$bookingId/resolve',
        'POST ${ApiConstants.adminFinancial}/payouts/$payoutId/execute',
        'POST ${ApiConstants.adminFinancial}/refunds/$payoutId/execute',
        'GET ${ApiConstants.adminManualReviewPayments}',
        'POST ${ApiConstants.adminManualReviewPayments}/$bookingId/accept',
        'POST ${ApiConstants.adminManualReviewPayments}/$bookingId/reject',
      ]);
      expect(requests[1].queryParameters, {
        'type': 'payout',
        'status': 'pending',
      });
      expect(requests[2].data, {'resolution': 'refund', 'notes': 'Reviewed'});
      expect(requests[5].data, isNull);
      expect(requests[6].data, {
        'acceptedAmount': 120,
        'currency': 'EGP',
        'transactionTimestamp': '2026-11-20T12:30:00Z',
        'externalReference': 'transfer-1',
      });
      expect(requests[7].data, {'reason': 'Unclear evidence'});

      final payoutBody = latin1.decode(requestBodies[0]);
      expect(payoutBody, contains('name="Amount"'));
      expect(payoutBody, contains('name="Currency"'));
      expect(payoutBody, contains('name="TransactionTimestamp"'));
      expect(payoutBody, contains('name="ExternalReference"'));
      expect(payoutBody, contains('name="RecipientIdentifier"'));
      expect(payoutBody, contains('name="EvidenceFile"; filename="proof.png"'));
      final refundBody = latin1.decode(requestBodies[1]);
      expect(refundBody, contains('name="Currency"'));
      expect(
        refundBody,
        contains('name="EvidenceFile"; filename="refund.png"'),
      );
      expect(refundBody, isNot(contains('name="Amount"')));
    },
  );

  test(
    'media route returns bytes and host bookings accept status filter',
    () async {
      final bytes = await service.getMedia('identity-storage-key');
      await service.getHostBookings(2, 15, status: 'Confirmed');

      expect(bytes, [0xff, 0xd8, 0xff]);
      expect(requests[0].method, 'GET');
      expect(requests[0].path, 'media/identity-storage-key');
      expect(requests[1].path, ApiConstants.hostBookings);
      expect(requests[1].queryParameters, {
        'pageNumber': 2,
        'pageSize': 15,
        'status': 'Confirmed',
      });
    },
  );

  test(
    'identity media storage keys are fetched through the Media endpoint',
    () async {
      final bytes = await AdminRepo(
        service,
        dio,
      ).getIdentityDocumentImage('identity-storage-key');

      expect(bytes, [0xff, 0xd8, 0xff]);
      expect(requests.single.method, 'GET');
      expect(requests.single.path, 'media/identity-storage-key');
    },
  );
}

class _CapturingAdapter implements HttpClientAdapter {
  _CapturingAdapter(this.requests, this.requestBodies);

  final List<RequestOptions> requests;
  final List<Uint8List> requestBodies;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (requestStream != null &&
        options.contentType?.startsWith('multipart/form-data') == true) {
      final body = BytesBuilder();
      await for (final chunk in requestStream) {
        body.add(chunk);
      }
      requestBodies.add(body.takeBytes());
    }

    if (options.path == 'media/identity-storage-key') {
      return ResponseBody.fromBytes(
        [0xff, 0xd8, 0xff],
        200,
        headers: {
          Headers.contentTypeHeader: ['image/jpeg'],
        },
      );
    }
    if (options.path == ApiConstants.hostBookings) {
      return ResponseBody.fromString(
        jsonEncode({
          'items': [],
          'pageNumber': 2,
          'pageSize': 15,
          'totalCount': 0,
          'totalPages': 0,
          'hasNextPage': false,
          'hasPreviousPage': true,
        }),
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    if (options.path.endsWith('/cover') || options.path.endsWith('/reorder')) {
      return ResponseBody.fromString(
        'true',
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    return ResponseBody.fromString(
      jsonEncode({}),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
