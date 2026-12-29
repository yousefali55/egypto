import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:egypto/core/networking/api_service.dart';
import 'package:egypto/features/my_account/data/models/identity_verification_status_response.dart';
import 'package:egypto/features/my_account/data/repository/my_account_repo.dart';
import 'package:egypto/features/my_account/presentation/identity_verification/identity_image_picker.dart';
import 'package:egypto/features/my_account/presentation/identity_verification/identity_verification_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  late Directory tempDirectory;
  late Map<IdentityImageSlot, XFile> images;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp('egypto-identity-');
    images = {};
    for (final slot in IdentityImageSlot.values) {
      final file = File('${tempDirectory.path}/${slot.name}.jpg');
      final signature = switch (slot) {
        IdentityImageSlot.selfie => [0xff, 0xd8, 0xff],
        IdentityImageSlot.nationalIdFront => [
          0x89,
          0x50,
          0x4e,
          0x47,
          0x0d,
          0x0a,
          0x1a,
          0x0a,
        ],
        IdentityImageSlot.nationalIdBack => [
          0x52,
          0x49,
          0x46,
          0x46,
          0x00,
          0x00,
          0x00,
          0x00,
          0x57,
          0x45,
          0x42,
          0x50,
        ],
      };
      await file.writeAsBytes([
        ...signature,
        ...utf8.encode('image-${slot.name}'),
      ]);
      images[slot] = XFile(file.path);
    }
  });

  tearDown(() async {
    await tempDirectory.delete(recursive: true);
  });

  test(
    'submits exact multipart field names and retries after network failure',
    () async {
      final adapter = _RecordingAdapter(failFirstRequest: true);
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1/'))
        ..httpClientAdapter = adapter;
      final picker = _FakeImagePicker(images);
      final cubit = IdentityVerificationCubit(
        MyAccountRepo(ApiService(dio)),
        picker,
      );
      addTearDown(cubit.close);

      await _selectAllImages(cubit);
      expect(cubit.state.isReview, isTrue);
      expect(cubit.state.canSubmit, isFalse);

      cubit.setConfirmed(true);
      expect(cubit.state.canSubmit, isTrue);
      cubit.goToStep(0);
      await cubit.chooseImage(IdentityImageSlot.selfie, ImageSource.camera);
      expect(cubit.state.confirmed, isFalse);
      cubit.goToStep(3);

      await cubit.submit();
      expect(cubit.state.stage, IdentityVerificationStage.editing);
      expect(cubit.state.canSubmit, isFalse);
      cubit.setConfirmed(true);
      await cubit.submit();
      expect(cubit.state.error, IdentityVerificationError.network);
      expect(cubit.state.images.length, 3);
      expect(adapter.requestCount, 1);

      await cubit.submit();
      expect(cubit.state.stage, IdentityVerificationStage.submitted);
      expect(adapter.requestCount, 2);
      expect(adapter.lastMethod, 'POST');
      expect(adapter.lastUri, '/api/v1/identity');
      expect(adapter.lastContentType, startsWith('multipart/form-data;'));
      expect(adapter.multipartFieldNames, [
        'Selfie',
        'NationalIdFront',
        'NationalIdBack',
      ]);
      expect(adapter.multipartMimeTypes, [
        'image/jpeg',
        'image/png',
        'image/webp',
      ]);
      expect(adapter.lastBody, contains('name="Selfie"'));
      expect(adapter.lastBody, contains('name="NationalIdFront"'));
      expect(adapter.lastBody, contains('name="NationalIdBack"'));
      expect(adapter.lastBody, contains('image-selfie'));
      expect(adapter.lastBody, contains('image-nationalIdFront'));
      expect(adapter.lastBody, contains('image-nationalIdBack'));
      expect(adapter.statusRequestCount, 2);
      expect(cubit.state.identityStatus, IdentityVerificationStatus.pending);
      expect(
        picker.picks,
        contains((IdentityImageSlot.selfie, ImageSource.camera)),
      );
    },
  );

  test(
    'does not submit until all three images and explicit confirmation exist',
    () async {
      final adapter = _RecordingAdapter();
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1/'))
        ..httpClientAdapter = adapter;
      final picker = _FakeImagePicker(images);
      final cubit = IdentityVerificationCubit(
        MyAccountRepo(ApiService(dio)),
        picker,
      );
      addTearDown(cubit.close);
      await cubit.loadStatus();

      await cubit.chooseImage(IdentityImageSlot.selfie, ImageSource.camera);
      cubit.nextStep();
      await cubit.chooseImage(
        IdentityImageSlot.nationalIdFront,
        ImageSource.gallery,
      );
      cubit.nextStep();
      await cubit.chooseImage(
        IdentityImageSlot.nationalIdBack,
        ImageSource.gallery,
      );
      cubit.nextStep();

      expect(cubit.state.isReview, isTrue);
      expect(cubit.state.canSubmit, isFalse);
      await cubit.submit();
      expect(adapter.requestCount, 0);

      cubit.setConfirmed(true);
      await Future.wait([cubit.submit(), cubit.submit()]);
      expect(cubit.state.stage, IdentityVerificationStage.submitted);
      expect(adapter.requestCount, 1);
      expect(picker.picks, [
        (IdentityImageSlot.selfie, ImageSource.camera),
        (IdentityImageSlot.nationalIdFront, ImageSource.gallery),
        (IdentityImageSlot.nationalIdBack, ImageSource.gallery),
      ]);
    },
  );

  test('preserves selected images after a server validation error', () async {
    final adapter = _RecordingAdapter(
      responseStatus: 400,
      responseBody: '{"detail":"unsupported image"}',
    );
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1/'))
      ..httpClientAdapter = adapter;
    final cubit = IdentityVerificationCubit(
      MyAccountRepo(ApiService(dio)),
      _FakeImagePicker(images),
    );
    addTearDown(cubit.close);

    await _selectAllImages(cubit);
    cubit.setConfirmed(true);
    await cubit.submit();

    expect(cubit.state.error, IdentityVerificationError.validation);
    expect(cubit.state.images.length, 3);
    expect(cubit.state.canSubmit, isTrue);
  });

  test(
    'maps an upload-level size rejection separately from image validation',
    () async {
      final adapter = _RecordingAdapter(responseStatus: 413);
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1/'))
        ..httpClientAdapter = adapter;
      final cubit = IdentityVerificationCubit(
        MyAccountRepo(ApiService(dio)),
        _FakeImagePicker(images),
      );
      addTearDown(cubit.close);

      await _selectAllImages(cubit);
      cubit.setConfirmed(true);
      await cubit.submit();

      expect(cubit.state.error, IdentityVerificationError.uploadTooLarge);
    },
  );

  test(
    'does not send images if a selected file disappears before submit',
    () async {
      final adapter = _RecordingAdapter();
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1/'))
        ..httpClientAdapter = adapter;
      final cubit = IdentityVerificationCubit(
        MyAccountRepo(ApiService(dio)),
        _FakeImagePicker(images),
      );
      addTearDown(cubit.close);

      await _selectAllImages(cubit);
      cubit.setConfirmed(true);
      await File(images[IdentityImageSlot.nationalIdBack]!.path).delete();

      await cubit.submit();

      expect(adapter.requestCount, 0);
      expect(cubit.state.error, IdentityVerificationError.imageUnavailable);
      expect(cubit.state.stage, IdentityVerificationStage.editing);
    },
  );

  test(
    'pending and verified status block image selection and submission',
    () async {
      for (final status in ['Pending', 'Verified']) {
        final adapter = _RecordingAdapter(statusValue: status);
        final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1/'))
          ..httpClientAdapter = adapter;
        final picker = _FakeImagePicker(images);
        final cubit = IdentityVerificationCubit(
          MyAccountRepo(ApiService(dio)),
          picker,
        );
        await cubit.loadStatus();

        expect(cubit.state.canEdit, isFalse);
        expect(cubit.state.canSubmit, isFalse);
        await cubit.chooseImage(IdentityImageSlot.selfie, ImageSource.gallery);
        await cubit.submit();
        expect(picker.picks, isEmpty);
        expect(adapter.requestCount, 0);
        await cubit.close();
      }
    },
  );

  test('coalesces simultaneous status loads', () async {
    final adapter = _RecordingAdapter(
      statusDelay: const Duration(milliseconds: 5),
    );
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1/'))
      ..httpClientAdapter = adapter;
    final cubit = IdentityVerificationCubit(
      MyAccountRepo(ApiService(dio)),
      _FakeImagePicker(images),
    );
    addTearDown(cubit.close);

    await Future.wait([cubit.loadStatus(), cubit.loadStatus()]);

    expect(adapter.statusRequestCount, 1);
    expect(cubit.state.identityStatus, IdentityVerificationStatus.notSubmitted);
  });
}

Future<void> _selectAllImages(IdentityVerificationCubit cubit) async {
  await cubit.loadStatus();
  for (final slot in IdentityImageSlot.values.take(3)) {
    await cubit.chooseImage(slot, ImageSource.gallery);
    cubit.nextStep();
  }
}

class _FakeImagePicker implements IdentityImagePicker {
  _FakeImagePicker(this.images);

  final Map<IdentityImageSlot, XFile> images;
  final picks = <(IdentityImageSlot, ImageSource)>[];

  @override
  Future<XFile?> pick({
    required IdentityImageSlot slot,
    required ImageSource source,
  }) async => _pick(slot, source);

  XFile? _pick(IdentityImageSlot slot, ImageSource source) {
    picks.add((slot, source));
    return images[slot];
  }
}

class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter({
    this.failFirstRequest = false,
    this.responseStatus = 204,
    this.responseBody = '',
    this.statusValue = 'NotSubmitted',
    this.statusDelay = Duration.zero,
  });

  final bool failFirstRequest;
  final int responseStatus;
  final String responseBody;
  String statusValue;
  final Duration statusDelay;
  int requestCount = 0;
  int statusRequestCount = 0;
  String? lastMethod;
  String? lastUri;
  String? lastContentType;
  List<String> multipartFieldNames = const [];
  List<String> multipartMimeTypes = const [];
  String lastBody = '';

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.method == 'GET' &&
        options.uri.path.endsWith('/identity/status')) {
      statusRequestCount++;
      if (statusDelay > Duration.zero) await Future<void>.delayed(statusDelay);
      return ResponseBody.fromString(
        jsonEncode({
          'status': statusValue,
          'submittedAt': null,
          'reviewedAt': null,
        }),
        200,
        headers: {
          'content-type': ['application/json'],
        },
      );
    }

    requestCount++;
    if (failFirstRequest && requestCount == 1) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
      );
    }
    lastMethod = options.method;
    lastUri = options.uri.path;
    lastContentType = options.headers['content-type']?.toString();
    final formData = options.data as FormData;
    multipartFieldNames = formData.files.map((part) => part.key).toList();
    multipartMimeTypes = formData.files
        .map((part) => part.value.contentType.toString())
        .toList();
    final body = <int>[];
    if (requestStream != null) {
      await for (final chunk in requestStream) {
        body.addAll(chunk);
      }
    }
    lastBody = utf8.decode(body, allowMalformed: true);
    if (responseStatus >= 200 && responseStatus < 300) {
      statusValue = 'Pending';
    }
    return ResponseBody.fromString(
      responseBody,
      responseStatus,
      headers: {
        'content-type': ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
