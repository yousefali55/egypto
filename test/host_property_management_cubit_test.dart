import 'package:dio/dio.dart';
import 'package:egypto/core/networking/api_service.dart';
import 'package:egypto/features/host_properties/data/models/create_property_request.dart';
import 'package:egypto/features/host_properties/data/repository/host_properties_repo.dart';
import 'package:egypto/features/host_properties/presentation/cubit/host_property_management_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('loads property and preserves known amenity selections', () async {
    final repository = _HostPropertiesRepo()
      ..property = {
        'property': {
          'id': propertyId,
          'title': 'Cairo home',
          'amenityIds': ['amenity-1'],
        },
      };
    final cubit = HostPropertyManagementCubit(repository, propertyId);
    addTearDown(cubit.close);

    await cubit.load();

    expect(cubit.state.property?['title'], 'Cairo home');
    expect(cubit.state.selectedAmenityIds, {'amenity-1'});
    expect(cubit.state.amenitySelectionAvailable, isTrue);
    expect(cubit.state.amenities.map((amenity) => amenity.id), ['amenity-1']);
    expect(cubit.state.loadError, isNull);
  });

  test(
    'omits amenity IDs when the detail response did not return them',
    () async {
      final repository = _HostPropertiesRepo()
        ..property = {
          'id': propertyId,
          'title': 'Cairo home',
          'images': [
            {
              'id': imageId,
              'url': '/api/v1/media/properties/$propertyId/image.jpg',
            },
          ],
        };
      final cubit = HostPropertyManagementCubit(repository, propertyId);
      addTearDown(cubit.close);
      await cubit.load();

      final updated = await cubit.updateProperty(_request(amenityIds: null));

      expect(updated, isTrue);
      expect(cubit.state.amenitySelectionAvailable, isFalse);
      expect(
        repository.updatedRequests.single.toJson().containsKey('amenityIds'),
        isFalse,
      );
      expect(cubit.state.lastOperation, HostPropertyOperation.update);
    },
  );

  test('image operations and availability use the property ID', () async {
    final repository = _HostPropertiesRepo()
      ..property = {
        'id': propertyId,
        'title': 'Cairo home',
        'images': [
          {
            'id': imageId,
            'url': '/api/v1/media/properties/$propertyId/image.jpg',
          },
          {
            'id': 'second-image',
            'url': '/api/v1/media/properties/$propertyId/second.jpg',
          },
        ],
      };
    final cubit = HostPropertyManagementCubit(repository, propertyId);
    addTearDown(cubit.close);
    await cubit.load();

    expect(await cubit.setCoverImage(imageId), isTrue);
    expect(await cubit.deleteImage(imageId), isTrue);
    expect(
      await cubit.reorderImages(
        const ReorderPropertyImagesRequest(
          imageOrders: [
            PropertyImageOrderRequest(imageId: imageId, displayOrder: 0),
            PropertyImageOrderRequest(imageId: 'second-image', displayOrder: 1),
          ],
        ),
      ),
      isTrue,
    );
    expect(await cubit.uploadImages(['image-a.png']), isTrue);
    await cubit.loadAvailability(month: 11, year: 2026);

    expect(repository.coverImageIds, [imageId]);
    expect(repository.deletedImageIds, [imageId]);
    expect(
      repository.reorderRequests.single.imageOrders.map(
        (order) => order.imageId,
      ),
      [imageId, 'second-image'],
    );
    expect(repository.uploadedPaths.single, ['image-a.png']);
    expect(repository.availabilityQueries, [(propertyId, 11, 2026)]);
    expect(cubit.state.availability, [
      {'date': '2026-11-01', 'available': true},
    ]);
  });

  test('rejects reorder requests that omit a property image', () async {
    final repository = _HostPropertiesRepo()
      ..property = {
        'id': propertyId,
        'images': [
          {'id': imageId},
          {'id': 'another-image'},
        ],
      };
    final cubit = HostPropertyManagementCubit(repository, propertyId);
    addTearDown(cubit.close);
    await cubit.load();

    final result = await cubit.reorderImages(
      const ReorderPropertyImagesRequest(
        imageOrders: [
          PropertyImageOrderRequest(imageId: imageId, displayOrder: 0),
        ],
      ),
    );

    expect(result, isFalse);
    expect(repository.reorderRequests, isEmpty);
    expect(cubit.state.operationError, isA<FormatException>());
  });

  test(
    'rejects duplicate display orders before calling the repository',
    () async {
      final repository = _HostPropertiesRepo()
        ..property = {
          'id': propertyId,
          'images': [
            {'id': imageId},
            {'id': 'second-image'},
          ],
        };
      final cubit = HostPropertyManagementCubit(repository, propertyId);
      addTearDown(cubit.close);
      await cubit.load();

      final result = await cubit.reorderImages(
        const ReorderPropertyImagesRequest(
          imageOrders: [
            PropertyImageOrderRequest(imageId: imageId, displayOrder: 0),
            PropertyImageOrderRequest(imageId: 'second-image', displayOrder: 0),
          ],
        ),
      );

      expect(result, isFalse);
      expect(repository.reorderRequests, isEmpty);
      expect(cubit.state.operationError, isA<FormatException>());
    },
  );

  test(
    'exposes availability failures without replacing them with empty data',
    () async {
      final repository = _HostPropertiesRepo()
        ..property = {'id': propertyId}
        ..availabilityError = StateError('offline');
      final cubit = HostPropertyManagementCubit(repository, propertyId);
      addTearDown(cubit.close);

      await cubit.loadAvailability(month: 11, year: 2026);

      expect(cubit.state.availabilityError, isA<StateError>());
      expect(cubit.state.availability, isNull);
    },
  );
}

const propertyId = 'c0a80101-0000-4000-8000-000000000001';
const imageId = 'c0a80101-0000-4000-8000-000000000002';

UpdatePropertyRequest _request({required List<String>? amenityIds}) =>
    UpdatePropertyRequest(
      title: 'Cairo home',
      description: 'Updated description',
      beds: 2,
      rooms: 3,
      guests: 4,
      bathrooms: 1,
      nightlyPrice: 1200,
      location: const PropertyLocationRequest(
        country: 'Egypt',
        governorate: 'Cairo',
        city: 'Cairo',
        address: 'Street 1',
        latitude: 30.06,
        longitude: 31.22,
      ),
      amenityIds: amenityIds,
    );

class _HostPropertiesRepo extends HostPropertiesRepo {
  _HostPropertiesRepo() : super(ApiService(Dio()));

  Map<String, dynamic> property = {'id': propertyId};
  Object? availabilityError;
  final List<UpdatePropertyRequest> updatedRequests = [];
  final List<String> coverImageIds = [];
  final List<String> deletedImageIds = [];
  final List<ReorderPropertyImagesRequest> reorderRequests = [];
  final List<List<String>> uploadedPaths = [];
  final List<(String, int, int)> availabilityQueries = [];

  @override
  Future<Map<String, dynamic>> getHostProperty(String id) async => property;

  @override
  Future<List<Amenity>> getAmenities() async => const [
    Amenity(id: 'amenity-1', name: 'Wi-Fi'),
  ];

  @override
  Future<void> updateProperty(String id, UpdatePropertyRequest request) async {
    updatedRequests.add(request);
  }

  @override
  Future<void> setPropertyCoverImage(String id, String imageId) async {
    coverImageIds.add(imageId);
  }

  @override
  Future<void> deletePropertyImage(String id, String imageId) async {
    deletedImageIds.add(imageId);
  }

  @override
  Future<void> reorderPropertyImages(
    String id,
    ReorderPropertyImagesRequest request,
  ) async {
    reorderRequests.add(request);
  }

  @override
  Future<void> uploadPropertyImages(
    String id,
    List<String> paths, {
    Set<String> alreadyUploadedPaths = const {},
    void Function(String)? onImageUploaded,
    void Function(PropertyImageMetadata)? onImageMetadataReceived,
    ProgressCallback? onSendProgress,
  }) async {
    uploadedPaths.add(paths);
    onSendProgress?.call(10, 10);
  }

  @override
  Future<Object?> getPropertyAvailability({
    required String propertyId,
    required int month,
    required int year,
  }) async {
    availabilityQueries.add((propertyId, month, year));
    final error = availabilityError;
    if (error != null) throw error;
    return [
      {'date': '2026-11-01', 'available': true},
    ];
  }
}
