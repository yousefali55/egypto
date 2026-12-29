import 'dart:io';

import 'package:http_parser/http_parser.dart';

enum IdentityImageValidationFailure {
  unavailable,
  empty,
  unsupportedFormat,
  tooLarge,
}

class IdentityImageValidationException implements Exception {
  const IdentityImageValidationException(this.failure);

  final IdentityImageValidationFailure failure;
}

class ValidatedIdentityImage {
  const ValidatedIdentityImage({
    required this.size,
    required this.mediaType,
    required this.extension,
  });

  final int size;
  final MediaType mediaType;
  final String extension;
}

class IdentityImageValidator {
  static const int maximumBytes = 5 * 1024 * 1024;

  Future<ValidatedIdentityImage> validate(String path) async {
    final file = File(path);
    try {
      if (!await file.exists()) {
        throw const IdentityImageValidationException(
          IdentityImageValidationFailure.unavailable,
        );
      }

      final size = await file.length();
      if (size == 0) {
        throw const IdentityImageValidationException(
          IdentityImageValidationFailure.empty,
        );
      }
      if (size > maximumBytes) {
        throw const IdentityImageValidationException(
          IdentityImageValidationFailure.tooLarge,
        );
      }

      RandomAccessFile? handle;
      late final List<int> header;
      try {
        handle = await file.open();
        header = await handle.read(12);
      } finally {
        await handle?.close();
      }

      if (_matches(header, const [0xff, 0xd8, 0xff])) {
        return ValidatedIdentityImage(
          size: size,
          mediaType: MediaType('image', 'jpeg'),
          extension: 'jpeg',
        );
      }
      if (_matches(header, const [
        0x89,
        0x50,
        0x4e,
        0x47,
        0x0d,
        0x0a,
        0x1a,
        0x0a,
      ])) {
        return ValidatedIdentityImage(
          size: size,
          mediaType: MediaType('image', 'png'),
          extension: 'png',
        );
      }
      if (_matches(header, const [0x52, 0x49, 0x46, 0x46]) &&
          _matches(header.skip(8).toList(), const [0x57, 0x45, 0x42, 0x50])) {
        return ValidatedIdentityImage(
          size: size,
          mediaType: MediaType('image', 'webp'),
          extension: 'webp',
        );
      }

      throw const IdentityImageValidationException(
        IdentityImageValidationFailure.unsupportedFormat,
      );
    } on IdentityImageValidationException {
      rethrow;
    } on FileSystemException {
      throw const IdentityImageValidationException(
        IdentityImageValidationFailure.unavailable,
      );
    }
  }

  bool _matches(List<int> bytes, List<int> signature) {
    if (bytes.length < signature.length) return false;
    for (var index = 0; index < signature.length; index++) {
      if (bytes[index] != signature[index]) return false;
    }
    return true;
  }
}
