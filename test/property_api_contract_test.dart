import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:egypto/core/networking/auth_intercptors.dart';
import 'package:egypto/core/networking/api_error_handler.dart';
import 'package:egypto/core/networking/api_service.dart';
import 'package:egypto/core/security/refresh_token_service.dart';
import 'package:egypto/core/security/token_storage.dart';
import 'package:egypto/core/networking/api_constants.dart';
import 'package:egypto/features/admin/data/repository/admin_repo.dart';
import 'package:egypto/features/admin/data/models/admin_api_requests.dart';
import 'package:egypto/features/admin/presentation/cubit/admin_cubit.dart';
import 'package:egypto/features/admin/presentation/widgets/admin_document_image.dart';
import 'package:egypto/features/host_properties/data/models/create_property_request.dart';
import 'package:egypto/features/host_properties/data/repository/host_properties_repo.dart';
import 'package:egypto/features/home/data/models/search_properties_filters.dart';
import 'package:egypto/features/home/data/repository/home_properties_repo.dart';
import 'package:egypto/features/admin/data/models/admin_pending_page.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' as intl;

void main() {
  const propertyId = '475f7139-9e73-4a9d-bfc5-44e5d792eff3';

  test('server media paths resolve without altering API prefixes', () {
    final origin = Uri.parse(ApiConstants.baseUrl).origin;

    expect(
      ApiConstants.resolveMediaUrl(
        '/api/v1/media/properties/$propertyId/photo.jpg',
      ),
      '$origin/api/v1/media/properties/$propertyId/photo.jpg',
    );
    expect(
      ApiConstants.resolveMediaUrl('media/properties/$propertyId/photo.jpg'),
      '${ApiConstants.baseUrl}media/properties/$propertyId/photo.jpg',
    );
    expect(
      ApiConstants.resolveMediaUrl('/media/properties/$propertyId/photo.jpg'),
      '${ApiConstants.baseUrl}media/properties/$propertyId/photo.jpg',
    );
    expect(
      ApiConstants.resolveMediaUrl(
        'api/v1/media/properties/$propertyId/photo.jpg',
      ),
      '$origin/api/v1/media/properties/$propertyId/photo.jpg',
    );
    expect(
      ApiConstants.resolveMediaUrl('https://cdn.example.test/photo.jpg'),
      'https://cdn.example.test/photo.jpg',
    );
    expect(
      ApiConstants.resolveMediaUrl(
        '$origin/api/v1/media/properties/$propertyId/photo.jpg',
      ),
      '$origin/api/v1/media/properties/$propertyId/photo.jpg',
    );
    expect(
      ApiConstants.resolveMediaUrl('properties/$propertyId/photo.jpg'),
      isNull,
    );
    expect(ApiConstants.resolveMediaUrl('file:///photo.jpg'), isNull);
  });

  test(
    'property media is anonymous while identity media remains protected',
    () async {
      final storage = TokenStorage(_MemorySecureStorage());
      await storage.saveToken(
        accessToken: 'current-access-token',
        refreshToken: 'refresh-token',
      );
      final options = BaseOptions(baseUrl: 'https://test.invalid/api/v1/');
      final refreshDio = Dio(options)
        ..httpClientAdapter = _CallbackAdapter((_) async => _response({}));
      final refreshService = RefreshTokenService(
        apiService: ApiService(refreshDio),
        tokenStorage: storage,
      );
      final requests = <RequestOptions>[];
      final dio = Dio(options)
        ..httpClientAdapter = _CallbackAdapter((request) async {
          requests.add(request);
          return _response(Uint8List.fromList([1, 2, 3]));
        });
      dio.interceptors.add(
        AuthInterceptor(
          tokenStorage: storage,
          refreshTokenService: refreshService,
          dio: dio,
        ),
      );

      final service = ApiService(dio);
      await service.getMedia('properties/$propertyId/photo.jpg');
      await service.getMedia('identity-storage-key');

      expect(requests.map((request) => request.method), ['GET', 'GET']);
      expect(requests.first.headers.containsKey('Authorization'), isFalse);
      expect(
        requests.last.headers['Authorization'],
        'Bearer current-access-token',
      );
    },
  );

  test(
    'search date query values stay ASCII in Arabic and English locales',
    () async {
      final requests = <RequestOptions>[];
      final service = _service((options) async {
        requests.add(options);
        return _response({
          'items': [],
          'pageNumber': 1,
          'totalPages': 0,
          'totalCount': 0,
          'hasPreviousPage': false,
          'hasNextPage': false,
        });
      });
      final previousLocale = intl.Intl.defaultLocale;

      try {
        final filters = SearchPropertiesFilters(
          checkIn: DateTime(2026, 12, 31),
          checkOut: DateTime(2027, 1, 27),
        );
        for (final locale in ['ar', 'en']) {
          intl.Intl.defaultLocale = locale;
          final parameters = filters.toQueryParameters();
          expect(parameters, {
            'checkIn': '2026-12-31',
            'checkOut': '2027-01-27',
          });
          await service.searchProperties(parameters);
        }

        expect(requests, hasLength(2));
        for (final request in requests) {
          expect(request.queryParameters, {
            'checkIn': '2026-12-31',
            'checkOut': '2027-01-27',
          });
          expect(request.uri.query, contains('checkIn=2026-12-31'));
          expect(request.uri.query, contains('checkOut=2027-01-27'));
        }

        intl.Intl.defaultLocale = 'ar';
        expect(
          SearchPropertiesFilters(
            checkIn: DateTime(2026, 1, 2),
            checkOut: DateTime(2026, 1, 9),
          ).toQueryParameters(),
          {'checkIn': '2026-01-02', 'checkOut': '2026-01-09'},
        );
      } finally {
        intl.Intl.defaultLocale = previousLocale;
      }
    },
  );

  test('authentication requests are not retried after HTTP 429', () async {
    var requestCount = 0;
    final storage = TokenStorage(_MemorySecureStorage());
    final options = BaseOptions(baseUrl: 'https://test.invalid/api/v1/');
    final refreshDio = Dio(options)
      ..httpClientAdapter = _CallbackAdapter((_) async => _response({}));
    final refreshService = RefreshTokenService(
      apiService: ApiService(refreshDio),
      tokenStorage: storage,
    );
    final dio = Dio(options)
      ..httpClientAdapter = _CallbackAdapter((_) async {
        requestCount++;
        return ResponseBody.fromString(
          jsonEncode({'title': 'TooManyRequests'}),
          429,
          headers: {
            Headers.contentTypeHeader: ['application/problem+json'],
            'retry-after': ['45'],
          },
        );
      });
    dio.interceptors.add(
      AuthInterceptor(
        tokenStorage: storage,
        refreshTokenService: refreshService,
        dio: dio,
      ),
    );

    await expectLater(
      dio.post<dynamic>('auth/login', data: const {}),
      throwsA(
        isA<DioException>().having(
          (error) => error.response?.statusCode,
          'statusCode',
          429,
        ),
      ),
    );
    expect(requestCount, 1);
  });

  test('cover and reorder mutations require server confirmation', () async {
    final requests = <RequestOptions>[];
    final repository = HostPropertiesRepo(
      _service((options) async {
        requests.add(options);
        return _response(true);
      }),
    );

    await repository.setPropertyCoverImage(propertyId, 'cover-image');
    await repository.reorderPropertyImages(
      propertyId,
      const ReorderPropertyImagesRequest(
        imageOrders: [
          PropertyImageOrderRequest(imageId: 'cover-image', displayOrder: 0),
          PropertyImageOrderRequest(imageId: 'second-image', displayOrder: 1),
        ],
      ),
    );

    expect(requests.map((request) => request.method), ['PUT', 'PUT']);
    expect(requests.map((request) => request.path), [
      'properties/$propertyId/images/cover-image/cover',
      'properties/$propertyId/images/reorder',
    ]);
    expect(requests.last.data, {
      'imageOrders': [
        {'imageId': 'cover-image', 'displayOrder': 0},
        {'imageId': 'second-image', 'displayOrder': 1},
      ],
    });
  });

  test('reorder HTTP 400 and 404 failures remain explicit', () async {
    for (final statusCode in [400, 404]) {
      final repository = HostPropertiesRepo(
        _service(
          (_) async => ResponseBody.fromString(
            jsonEncode({
              'title': statusCode == 400 ? 'Bad Request' : 'Not Found',
            }),
            statusCode,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          ),
        ),
      );

      await expectLater(
        repository.reorderPropertyImages(
          propertyId,
          const ReorderPropertyImagesRequest(imageOrders: []),
        ),
        throwsA(
          isA<AppException>().having(
            (error) => error.diagnostics?.statusCode,
            'HTTP status',
            statusCode,
          ),
        ),
      );
    }
  });

  test('activation is a bodyless POST to the documented endpoint', () async {
    RequestOptions? captured;
    final service = _service((options) async {
      captured = options;
      return _response({});
    });

    await service.activateHost();

    expect(captured?.method, 'POST');
    expect(captured?.path, 'profile/activate-host');
    expect(captured?.data, isNull);
  });

  test(
    'activation carries the stored access token through AuthInterceptor',
    () async {
      final storage = TokenStorage(_MemorySecureStorage());
      await storage.saveToken(
        accessToken: 'current-access-token',
        refreshToken: 'refresh-token',
      );
      final baseOptions = BaseOptions(baseUrl: 'https://test.invalid/api/v1/');
      final refreshDio = Dio(baseOptions)
        ..httpClientAdapter = _CallbackAdapter((_) async => _response({}));
      final refreshService = RefreshTokenService(
        apiService: ApiService(refreshDio),
        tokenStorage: storage,
      );
      RequestOptions? captured;
      final dio = Dio(baseOptions)
        ..httpClientAdapter = _CallbackAdapter((options) async {
          captured = options;
          return _response({});
        });
      dio.interceptors.add(
        AuthInterceptor(
          tokenStorage: storage,
          refreshTokenService: refreshService,
          dio: dio,
        ),
      );

      await ApiService(dio).activateHost();

      expect(captured?.headers['Authorization'], 'Bearer current-access-token');
    },
  );

  test(
    'create, batch image upload, and submit use documented contracts',
    () async {
      final requests = <RequestOptions>[];
      final service = _service((options) async {
        requests.add(options);
        return _response(
          options.path == 'properties'
              ? {'id': propertyId}
              : {'status': 'Pending'},
        );
      });
      const request = CreatePropertyRequest(
        title: 'Listing',
        description: 'Details',
        beds: 1,
        rooms: 1,
        guests: 2,
        bathrooms: 1,
        nightlyPrice: 500,
        location: PropertyLocationRequest(
          country: 'Egypt',
          governorate: 'Cairo',
          city: 'Cairo',
          address: 'Street 1',
          latitude: 30.0444,
          longitude: 31.2357,
        ),
        amenityIds: ['00000000-0000-0000-0000-000000000001'],
      );

      final created = await service.createProperty(request.toJson());
      expect((created as Map<String, dynamic>)['id'], propertyId);
      expect(requests[0].method, 'POST');
      expect(requests[0].path, 'properties');
      expect(requests[0].data, request.toJson());

      await service.uploadPropertyImages(propertyId, [
        MultipartFile.fromBytes(
          [0xff, 0xd8, 0xff, 1],
          filename: 'one.jpg',
          contentType: DioMediaType('image', 'jpeg'),
        ),
        MultipartFile.fromBytes(
          [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a],
          filename: 'two.png',
          contentType: DioMediaType('image', 'png'),
        ),
      ], null);
      final upload = requests[1];
      expect(upload.method, 'POST');
      expect(upload.path, 'properties/$propertyId/images');
      expect(
        upload.contentType,
        startsWith(Headers.multipartFormDataContentType),
      );
      final formData = upload.data as FormData;
      expect(formData.files.map((entry) => entry.key), ['Files', 'Files']);
      expect(
        formData.files.map((entry) => entry.value.contentType.toString()),
        ['image/jpeg', 'image/png'],
      );

      final submitted = await service.submitProperty(propertyId);
      expect((submitted as Map<String, dynamic>)['status'], 'Pending');
      expect(requests[2].method, 'POST');
      expect(requests[2].path, 'properties/$propertyId/submit');
      expect(requests[2].data, isNull);
    },
  );

  test('host properties sends the documented pagination query', () async {
    RequestOptions? captured;
    final service = _service((options) async {
      captured = options;
      return _response({
        'items': [],
        'pageNumber': 2,
        'totalPages': 2,
        'totalCount': 0,
        'hasPreviousPage': true,
        'hasNextPage': false,
      });
    });

    await service.getHostProperties(2, 20);

    expect(captured?.method, 'GET');
    expect(captured?.path, 'properties/host');
    expect(captured?.queryParameters, {'pageNumber': 2, 'pageSize': 20});
  });

  test('property search sends only selected documented filters', () async {
    final requests = <RequestOptions>[];
    final service = _service((options) async {
      requests.add(options);
      return _response({
        'items': [],
        'pageNumber': 1,
        'totalPages': 0,
        'totalCount': 0,
        'hasPreviousPage': false,
        'hasNextPage': false,
      });
    });
    final checkIn = DateTime(2026, 11, 10);
    final checkOut = DateTime(2026, 11, 15);
    final combinations = <SearchPropertiesFilters>[
      const SearchPropertiesFilters(),
      const SearchPropertiesFilters(city: 'Port Said'),
      const SearchPropertiesFilters(guests: 4),
      const SearchPropertiesFilters(city: 'Port Said', guests: 4),
      SearchPropertiesFilters(checkIn: checkIn, checkOut: checkOut),
      SearchPropertiesFilters(
        city: 'Port Said',
        checkIn: checkIn,
        checkOut: checkOut,
      ),
      SearchPropertiesFilters(guests: 4, checkIn: checkIn, checkOut: checkOut),
      SearchPropertiesFilters(
        city: 'Port Said',
        guests: 4,
        checkIn: checkIn,
        checkOut: checkOut,
      ),
    ];

    for (final filters in combinations) {
      await service.searchProperties(filters.toQueryParameters());
    }

    expect(requests.map((request) => request.method), everyElement('GET'));
    expect(
      requests.map((request) => request.path),
      everyElement(ApiConstants.searchProperties),
    );
    expect(requests[0].queryParameters, isEmpty);
    expect(requests[1].queryParameters, {'city': 'Port Said'});
    expect(requests[2].queryParameters, {'guests': 4});
    expect(requests[3].queryParameters, {'city': 'Port Said', 'guests': 4});
    expect(requests[4].queryParameters, {
      'checkIn': '2026-11-10',
      'checkOut': '2026-11-15',
    });
    expect(requests[5].queryParameters, {
      'city': 'Port Said',
      'checkIn': '2026-11-10',
      'checkOut': '2026-11-15',
    });
    expect(requests[6].queryParameters, {
      'guests': 4,
      'checkIn': '2026-11-10',
      'checkOut': '2026-11-15',
    });
    expect(requests[7].queryParameters, {
      'city': 'Port Said',
      'guests': 4,
      'checkIn': '2026-11-10',
      'checkOut': '2026-11-15',
    });
  });

  test(
    'property search filters omit empty values and reject invalid ranges',
    () {
      expect(
        const SearchPropertiesFilters(city: '  ').toQueryParameters(),
        isEmpty,
      );
      expect(
        () =>
            SearchPropertiesFilters(checkIn: DateTime(2026, 11, 10))
                .toQueryParameters(),
        throwsArgumentError,
      );
      expect(
        () => SearchPropertiesFilters(
          checkIn: DateTime(2026, 11, 10),
          checkOut: DateTime(2026, 11, 10),
        ).toQueryParameters(),
        throwsArgumentError,
      );
      expect(
        () => const SearchPropertiesFilters(guests: 0).toQueryParameters(),
        throwsArgumentError,
      );
    },
  );

  test('property search repository sends the requested page', () async {
    RequestOptions? captured;
    final service = _service((options) async {
      captured = options;
      return _response({
        'items': [],
        'pageNumber': 2,
        'pageSize': 15,
        'totalPages': 3,
        'totalCount': 31,
        'hasPreviousPage': true,
        'hasNextPage': true,
      });
    });

    await HomePropertiesRepo(service).searchProperties(
      filters: const SearchPropertiesFilters(city: 'Cairo'),
      pageNumber: 2,
      pageSize: 15,
    );

    expect(captured?.method, 'GET');
    expect(captured?.path, ApiConstants.searchProperties);
    expect(captured?.queryParameters, {
      'city': 'Cairo',
      'pageNumber': 2,
      'pageSize': 15,
    });
  });

  test(
    'Admin routes match the published bodyless endpoint contracts',
    () async {
      const userId = '00000000-0000-4000-8000-000000000001';
      final requests = <RequestOptions>[];
      final service = _service((options) async {
        requests.add(options);
        return _response({});
      });

      await service.getAdminPendingIdentity(2, 20);
      await service.getAdminIdentityDetails(userId);
      await service.approveAdminIdentity(userId);
      await service.rejectAdminIdentity(userId);
      await service.getAdminPendingProperties(2, 20);
      await service.getAdminPropertyDetails(propertyId);
      await service.approveAdminProperty(propertyId);
      await service.rejectAdminProperty(propertyId);
      await service.getAdminPendingPayments();
      await service.getAdminPaymentReceipt(userId);
      await service.approveAdminPayment(
        userId,
        const ConfirmReceiptRequest(
          actualAmount: 1250,
          currency: 'EGP',
          transactionTimestamp: '2026-11-20T12:30:00Z',
          externalReference: 'receipt-123',
        ),
      );
      await service.rejectAdminPayment(
        userId,
        const RejectReceiptRequest(reason: 'Receipt details are unreadable.'),
      );

      expect(requests.map((request) => request.method), [
        'GET',
        'GET',
        'POST',
        'POST',
        'GET',
        'GET',
        'POST',
        'POST',
        'GET',
        'GET',
        'POST',
        'POST',
      ]);
      expect(requests.map((request) => request.path), [
        'admin/identity/pending',
        'admin/identity/$userId',
        'admin/identity/$userId/approve',
        'admin/identity/$userId/reject',
        'admin/properties/pending',
        'admin/properties/$propertyId',
        'admin/properties/$propertyId/approve',
        'admin/properties/$propertyId/reject',
        'admin/payments/pending',
        'admin/payments/$userId/receipt',
        'admin/payments/$userId/approve',
        'admin/payments/$userId/reject',
      ]);
      expect(requests[0].queryParameters, {'pageNumber': 2, 'pageSize': 20});
      expect(requests[4].queryParameters, {'pageNumber': 2, 'pageSize': 20});
      for (final request
          in requests.take(8).where((request) => request.method == 'POST')) {
        expect(request.data, isNull);
      }
      expect(requests[10].data, {
        'actualAmount': 1250,
        'currency': 'EGP',
        'transactionTimestamp': '2026-11-20T12:30:00Z',
        'externalReference': 'receipt-123',
      });
      expect(requests[11].data, {'Reason': 'Receipt details are unreadable.'});
    },
  );

  test('Admin pending page preserves raw response fields and pagination', () {
    final page = AdminPendingPage.fromJson({
      'items': [
        {'userId': 'user-1', 'status': 'Pending', 'documentUrl': '/id.jpg'},
      ],
      'pageNumber': 2,
      'totalPages': 3,
      'totalCount': 41,
      'hasPreviousPage': true,
      'hasNextPage': true,
    });

    expect(page.pageNumber, 2);
    expect(page.totalPages, 3);
    expect(page.totalCount, 41);
    expect(page.hasPreviousPage, isTrue);
    expect(page.hasNextPage, isTrue);
    expect(page.items.single['documentUrl'], '/id.jpg');
  });

  test('Admin payment endpoints carry the stored bearer token', () async {
    const bookingId = 'c7eaad0d-a4d8-4a2a-a812-46e1ae9b1c67';
    final storage = TokenStorage(_MemorySecureStorage());
    await storage.saveToken(
      accessToken: 'admin-access-token',
      refreshToken: 'refresh-token',
    );
    final baseOptions = BaseOptions(baseUrl: 'https://test.invalid/api/v1/');
    final refreshDio = Dio(baseOptions)
      ..httpClientAdapter = _CallbackAdapter((_) async => _response({}));
    final refreshService = RefreshTokenService(
      apiService: ApiService(refreshDio),
      tokenStorage: storage,
    );
    final requests = <RequestOptions>[];
    final dio = Dio(baseOptions)
      ..httpClientAdapter = _CallbackAdapter((options) async {
        requests.add(options);
        return _response({});
      });
    dio.interceptors.add(
      AuthInterceptor(
        tokenStorage: storage,
        refreshTokenService: refreshService,
        dio: dio,
      ),
    );
    final service = ApiService(dio);

    await service.getAdminPendingPayments();
    await service.getAdminPaymentReceipt(bookingId);
    await service.approveAdminPayment(
      bookingId,
      const ConfirmReceiptRequest(
        actualAmount: 100,
        currency: 'EGP',
        transactionTimestamp: '2026-11-20T12:30:00Z',
        externalReference: 'receipt-123',
      ),
    );
    await service.rejectAdminPayment(
      bookingId,
      const RejectReceiptRequest(reason: 'Invalid receipt.'),
    );

    expect(
      requests.map((request) => request.headers['Authorization']),
      everyElement('Bearer admin-access-token'),
    );
    final rejectionRequest = requests.last;
    expect(rejectionRequest.method, 'POST');
    expect(rejectionRequest.path, 'admin/payments/$bookingId/reject');
    expect(rejectionRequest.data, {'Reason': 'Invalid receipt.'});
    expect(
      rejectionRequest.headers['content-type'],
      contains('application/json'),
    );
    expect(
      requests
          .where((request) => request.method == 'POST')
          .map((request) => request.data),
      [
        {
          'actualAmount': 100,
          'currency': 'EGP',
          'transactionTimestamp': '2026-11-20T12:30:00Z',
          'externalReference': 'receipt-123',
        },
        {'Reason': 'Invalid receipt.'},
      ],
    );
  });

  test(
    'pending payments parser preserves nested backend response fields',
    () async {
      final service = _service((options) async {
        if (options.path == 'admin/payments/pending') {
          return _response({
            'data': {
              'items': [
                {
                  'bookingId': propertyId,
                  'guest': {
                    'name': 'Guest Name',
                    'email': 'guest@example.test',
                  },
                  'property': {'title': 'Cairo Apartment'},
                  'financialSnapshot': {'grossAmount': 1250.5},
                  'receiptSubmittedAt': '2026-11-20T12:30:00Z',
                  'paymentStatus': 'PendingReview',
                },
              ],
            },
          });
        }
        return _response({});
      });

      final payments = await AdminRepo(service, Dio()).getPendingPayments();

      expect(payments, hasLength(1));
      expect(payments.single['bookingId'], propertyId);
      expect((payments.single['guest'] as Map)['email'], 'guest@example.test');
      expect((payments.single['property'] as Map)['title'], 'Cairo Apartment');
      expect(
        (payments.single['financialSnapshot'] as Map)['grossAmount'],
        1250.5,
      );
      expect(payments.single['paymentStatus'], 'PendingReview');
    },
  );

  test(
    'Admin payment receipt returns binary bytes and content type by booking ID',
    () async {
      const bookingId = 'c7eaad0d-a4d8-4a2a-a812-46e1ae9b1c67';
      RequestOptions? captured;
      final service = _service((options) async {
        captured = options;
        return ResponseBody.fromBytes(
          [0xff, 0xd8, 0xff],
          200,
          headers: {
            Headers.contentTypeHeader: ['image/jpeg'],
          },
        );
      });

      final receipt = await AdminRepo(
        service,
        Dio(),
      ).getPaymentReceipt(bookingId);

      expect(captured?.method, 'GET');
      expect(captured?.path, 'admin/payments/$bookingId/receipt');
      expect(receipt['receiptAvailable'], isTrue);
      expect(receipt['receiptBytes'], orderedEquals([0xff, 0xd8, 0xff]));
      expect(receipt['contentType'], 'image/jpeg');
    },
  );

  test(
    'payment decisions remove the item and reload the pending endpoint',
    () async {
      const bookingId = 'c7eaad0d-a4d8-4a2a-a812-46e1ae9b1c67';
      final requests = <RequestOptions>[];
      var pendingRequests = 0;
      final service = _service((options) async {
        requests.add(options);
        if (options.path == 'admin/payments/pending') {
          pendingRequests++;
          return _response({
            'items': pendingRequests.isOdd
                ? [
                    {'bookingId': bookingId, 'paymentStatus': 'PendingReview'},
                  ]
                : <Map<String, dynamic>>[],
          });
        }
        return _response({});
      });
      final cubit = AdminCubit(AdminRepo(service, Dio()));
      addTearDown(cubit.close);

      await cubit.loadPendingPayments();
      expect(cubit.state.payments, hasLength(1));
      expect(
        await cubit.approvePayment(
          bookingId,
          const ConfirmReceiptRequest(
            actualAmount: 10,
            currency: 'EGP',
            transactionTimestamp: '2026-11-20T12:30:00Z',
            externalReference: 'receipt-123',
          ),
        ),
        isTrue,
      );
      expect(cubit.state.payments, isEmpty);
      expect(pendingRequests, 2);

      await cubit.loadPendingPayments();
      expect(cubit.state.payments, hasLength(1));
      expect(
        await cubit.rejectPayment(bookingId, 'Duplicate receipt.'),
        isTrue,
      );
      expect(cubit.state.payments, isEmpty);
      expect(pendingRequests, 4);
      expect(
        requests
            .where((request) => request.method == 'POST')
            .map((request) => request.path),
        [
          'admin/payments/$bookingId/approve',
          'admin/payments/$bookingId/reject',
        ],
      );
    },
  );

  test('Admin payment HTTP errors retain decision-specific categories', () {
    const expected = {
      400: AppErrorType.validation,
      401: AppErrorType.unauthorized,
      403: AppErrorType.forbidden,
      404: AppErrorType.notFound,
      409: AppErrorType.conflict,
      500: AppErrorType.server,
      503: AppErrorType.server,
    };

    for (final entry in expected.entries) {
      final request = RequestOptions(path: 'admin/payments/example/approve');
      final error = DioException(
        requestOptions: request,
        type: DioExceptionType.badResponse,
        response: Response(requestOptions: request, statusCode: entry.key),
      );
      expect(
        ApiErrorHandler.handle(error).errorType,
        entry.value,
        reason: 'HTTP ${entry.key}',
      );
    }
  });

  test('identity detail response maps all nested document URLs', () async {
    const userId = '52c7b677-d6ae-42c8-b1b2-674102799b14';
    const selfie = '/uploads/selfie.jpg';
    const front = '/uploads/front.jpg';
    const back = '/uploads/back.jpg';
    RequestOptions? captured;
    final repository = AdminRepo(
      _service((options) async {
        captured = options;
        return _response({
          'userId': userId,
          'firstName': 'Yousef',
          'lastName': 'Ali',
          'email': 'yousef@example.test',
          'status': 'Pending',
          'submittedAt': '2026-10-23T15:42:40.617609Z',
          'documents': {
            'selfieViewUrl': selfie,
            'nationalIdFrontViewUrl': front,
            'nationalIdBackViewUrl': back,
          },
        });
      }),
      Dio(),
    );

    final details = await repository.getIdentityDetails(userId);

    expect(captured?.method, 'GET');
    expect(captured?.path, 'admin/identity/$userId');
    expect(details.userId, userId);
    expect(details.fullName, 'Yousef Ali');
    expect(details.status, 'Pending');
    expect(details.documents.selfieViewUrl, selfie);
    expect(details.documents.nationalIdFrontViewUrl, front);
    expect(details.documents.nationalIdBackViewUrl, back);
  });

  test('identity document requests use root-relative image URLs', () async {
    RequestOptions? captured;
    final imageDio = Dio(BaseOptions(baseUrl: ApiConstants.baseUrl))
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            captured = options;
            handler.resolve(
              Response<List<int>>(
                requestOptions: options,
                data: [0xff, 0xd8, 0xff],
                headers: Headers.fromMap({
                  Headers.contentTypeHeader: ['image/jpeg'],
                }),
              ),
            );
          },
        ),
      );
    final repository = AdminRepo(
      _service((options) async => _response({})),
      imageDio,
    );

    final bytes = await repository.getIdentityDocumentImage(
      '/uploads/identity.jpg',
    );

    expect(captured?.uri.origin, Uri.parse(ApiConstants.baseUrl).origin);
    expect(captured?.uri.path, '/uploads/identity.jpg');
    expect(bytes, [0xff, 0xd8, 0xff]);
  });

  test(
    'Admin document paths resolve at API origin without changing absolute URLs',
    () {
      final origin = Uri.parse(ApiConstants.baseUrl).origin;

      expect(
        resolveAdminDocumentUrl('/uploads/id-front.jpg'),
        '$origin/uploads/id-front.jpg',
      );
      expect(
        resolveAdminDocumentUrl('uploads/id-back.jpg'),
        '$origin/uploads/id-back.jpg',
      );
      expect(
        resolveAdminDocumentUrl('https://cdn.example.test/id.jpg'),
        'https://cdn.example.test/id.jpg',
      );
      expect(resolveAdminDocumentUrl(''), isNull);
      expect(resolveAdminDocumentUrl(null), isNull);
      expect(resolveAdminDocumentUrl('file:///uploads/id.jpg'), isNull);
      expect(resolveAdminDocumentUrl('https:///uploads/id.jpg'), isNull);
    },
  );

  test(
    'status lookup finds the created ID across host-property pages',
    () async {
      final requestedPages = <int>[];
      final service = _service((options) async {
        final pageNumber = options.queryParameters['pageNumber'] as int;
        requestedPages.add(pageNumber);
        return _response({
          'items': pageNumber == 2
              ? [
                  {
                    'id': propertyId,
                    'title': 'Listing',
                    'status': 'Published',
                    'nightlyPrice': 500,
                    'city': 'Cairo',
                  },
                ]
              : [],
          'pageNumber': pageNumber,
          'totalPages': 2,
          'totalCount': 21,
          'hasPreviousPage': pageNumber > 1,
          'hasNextPage': pageNumber == 1,
        });
      });

      final status = await HostPropertiesRepo(service)
          .getPropertyStatus(propertyId);

      expect(status, 'Published');
      expect(requestedPages, [1, 2]);
    },
  );

  test(
    'image retry uploads only unconfirmed files as singleton Files arrays',
    () async {
      final directory = await Directory.systemTemp.createTemp('egypto-images-');
      addTearDown(() => directory.delete(recursive: true));
      final first = await File('${directory.path}/first.jpg')
          .writeAsBytes([0xff, 0xd8, 0xff, 1]);
      final second = await File('${directory.path}/second.png')
          .writeAsBytes([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, 1]);
      final requests = <RequestOptions>[];
      final repository = HostPropertiesRepo(
        _service((options) async {
          requests.add(options);
          return _response([
            {
              'id': 'image-id',
              'url': '/api/v1/media/properties/$propertyId/second.png',
              'displayOrder': 1,
              'isCover': false,
            },
          ]);
        }),
      );
      final confirmed = <String>[];
      final metadata = <PropertyImageMetadata>[];

      await repository.uploadPropertyImages(
        propertyId,
        [first.path, second.path],
        alreadyUploadedPaths: {first.path},
        onImageUploaded: confirmed.add,
        onImageMetadataReceived: metadata.add,
      );

      expect(confirmed, [second.path]);
      expect(requests, hasLength(1));
      expect(requests.single.path, 'properties/$propertyId/images');
      final formData = requests.single.data as FormData;
      expect(formData.files.map((entry) => entry.key), ['Files']);
      expect(formData.files, hasLength(1));
      expect(formData.files.single.value.contentType.toString(), 'image/png');
      expect(
        metadata.single.url,
        '/api/v1/media/properties/$propertyId/second.png',
      );
      expect(metadata.single.displayOrder, 1);
      expect(metadata.single.isCover, isFalse);
    },
  );

  test('sends multiple selected images as repeated Files parts', () async {
    final directory = await Directory.systemTemp.createTemp('egypto-images-');
    addTearDown(() => directory.delete(recursive: true));
    final first = await File('${directory.path}/first.jpg')
        .writeAsBytes([0xff, 0xd8, 0xff, 1]);
    final second = await File('${directory.path}/second.webp').writeAsBytes([
      0x52,
      0x49,
      0x46,
      0x46,
      0,
      0,
      0,
      0,
      0x57,
      0x45,
      0x42,
      0x50,
    ]);
    RequestOptions? request;
    final repository = HostPropertiesRepo(
      _service((options) async {
        request = options;
        return _response([
          {
            'id': 'first-image',
            'url': '/api/v1/media/properties/$propertyId/first.jpg',
            'displayOrder': 0,
            'isCover': true,
          },
          {
            'id': 'second-image',
            'url': '/api/v1/media/properties/$propertyId/second.webp',
            'displayOrder': 1,
            'isCover': false,
          },
        ]);
      }),
    );
    final images = <PropertyImageMetadata>[];

    await repository.uploadPropertyImages(propertyId, [
      first.path,
      second.path,
    ], onImageMetadataReceived: images.add);

    final formData = request!.data as FormData;
    expect(formData.files.map((entry) => entry.key), ['Files', 'Files']);
    expect(formData.files.map((entry) => entry.value.contentType.toString()), [
      'image/jpeg',
      'image/webp',
    ]);
    expect(images.map((image) => image.url), [
      '/api/v1/media/properties/$propertyId/first.jpg',
      '/api/v1/media/properties/$propertyId/second.webp',
    ]);
    expect(images.map((image) => image.isCover), [true, false]);
  });

  test(
    'sniffs content type and rejects invalid or oversized images locally',
    () async {
      final directory = await Directory.systemTemp.createTemp('egypto-image-');
      addTearDown(() => directory.delete(recursive: true));
      final mislabeledPng = await File('${directory.path}/photo.jpg')
          .writeAsBytes([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, 1]);
      final invalidImage = await File('${directory.path}/not-an-image.jpg')
          .writeAsBytes([1, 2, 3]);
      final oversizedImage = File('${directory.path}/large.jpg');
      final oversizedHandle = await oversizedImage.open(mode: FileMode.write);
      await oversizedHandle.writeFrom([0xff, 0xd8, 0xff]);
      await oversizedHandle.truncate(5 * 1024 * 1024 + 1);
      await oversizedHandle.close();

      final requests = <RequestOptions>[];
      final repository = HostPropertiesRepo(
        _service((options) async {
          requests.add(options);
          return _response([
            {
              'id': 'image-id',
              'url': '/api/v1/media/properties/$propertyId/photo.png',
              'displayOrder': 0,
              'isCover': true,
            },
          ]);
        }),
      );

      await repository.uploadPropertyImages(propertyId, [mislabeledPng.path]);
      final formData = requests.single.data as FormData;
      expect(formData.files.single.value.contentType.toString(), 'image/png');

      for (final path in [invalidImage.path, oversizedImage.path]) {
        await expectLater(
          repository.uploadPropertyImages(propertyId, [path]),
          throwsA(
            isA<AppException>().having(
              (error) => error.errorType,
              'errorType',
              AppErrorType.invalidUpload,
            ),
          ),
        );
      }
      expect(requests, hasLength(1));
    },
  );

  test(
    'rejects more than ten property images before accessing files',
    () async {
      final repository = HostPropertiesRepo(
        _service((_) async {
          fail('An invalid image count must not send a request.');
        }),
      );

      await expectLater(
        repository.uploadPropertyImages(
          propertyId,
          List.generate(11, (index) => 'image-$index'),
        ),
        throwsA(
          isA<AppException>().having(
            (error) => error.errorType,
            'errorType',
            AppErrorType.invalidUpload,
          ),
        ),
      );
    },
  );
}

ApiService _service(Future<ResponseBody> Function(RequestOptions) callback) {
  final dio = Dio(BaseOptions(baseUrl: 'https://test.invalid/api/v1/'))
    ..httpClientAdapter = _CallbackAdapter(callback);
  return ApiService(dio);
}

ResponseBody _response(Object body) => ResponseBody.fromString(
  jsonEncode(body),
  200,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

class _CallbackAdapter implements HttpClientAdapter {
  _CallbackAdapter(this.callback);

  final Future<ResponseBody> Function(RequestOptions) callback;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await requestStream?.drain<void>();
    return callback(options);
  }

  @override
  void close({bool force = false}) {}
}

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
