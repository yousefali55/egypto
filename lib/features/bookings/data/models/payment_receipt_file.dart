import 'dart:typed_data';

import 'package:egypto/features/bookings/data/models/payment_receipt_error.dart';
import 'package:image_picker/image_picker.dart';

class PaymentReceiptFile {
  const PaymentReceiptFile({
    required this.bytes,
    required this.fileName,
    required this.fileExtension,
    required this.mimeType,
  });

  static const int maxSizeInBytes = 10 * 1024 * 1024;

  final Uint8List bytes;
  final String fileName;
  final String fileExtension;
  final String mimeType;

  int get sizeInBytes => bytes.length;

  static Future<PaymentReceiptFile> fromXFile(XFile file) async {
    final sourceName = _basename(file.name);
    final sourceExtension = _extension(sourceName);
    late final int fileLength;
    late final Uint8List bytes;

    try {
      fileLength = await file.length();
      if (fileLength > maxSizeInBytes) {
        throw PaymentReceiptException(
          failure: PaymentReceiptFailure.fileTooLarge,
          fileName: sourceName,
          fileExtension: sourceExtension,
          fileSize: fileLength,
        );
      }
      bytes = await file.readAsBytes();
    } on PaymentReceiptException {
      rethrow;
    } on Object catch (error) {
      throw PaymentReceiptException(
        failure: PaymentReceiptFailure.fileRead,
        cause: error,
        fileName: sourceName,
        fileExtension: sourceExtension,
      );
    }

    if (fileLength <= 0 || bytes.isEmpty || bytes.length != fileLength) {
      throw PaymentReceiptException(
        failure: PaymentReceiptFailure.fileRead,
        fileName: sourceName,
        fileExtension: sourceExtension,
        fileSize: bytes.length,
      );
    }

    final mimeType = _imageMimeType(bytes);
    if (mimeType == null) {
      throw PaymentReceiptException(
        failure: PaymentReceiptFailure.unsupportedFormat,
        fileName: sourceName,
        fileExtension: sourceExtension,
        fileSize: bytes.length,
      );
    }

    final requiredExtension = mimeType == 'image/png' ? 'png' : 'jpg';
    final matchingName = mimeType == 'image/png'
        ? sourceExtension == 'png'
        : sourceExtension == 'jpg' || sourceExtension == 'jpeg';
    final uploadName = matchingName
        ? sourceName
        : 'payment-receipt.$requiredExtension';

    return PaymentReceiptFile(
      bytes: bytes,
      fileName: uploadName,
      fileExtension: _extension(uploadName),
      mimeType: mimeType,
    );
  }

  static String _basename(String value) =>
      value.replaceAll('\\', '/').split('/').last;

  static String _extension(String fileName) {
    final dot = fileName.lastIndexOf('.');
    return dot < 0 ? '' : fileName.substring(dot + 1).toLowerCase();
  }

  static String? _imageMimeType(Uint8List bytes) {
    const pngSignature = [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a];
    var isPng = bytes.length >= pngSignature.length;
    for (var index = 0; isPng && index < pngSignature.length; index++) {
      isPng = bytes[index] == pngSignature[index];
    }
    if (isPng) {
      return 'image/png';
    }
    if (bytes.length >= 3 &&
        bytes[0] == 0xff &&
        bytes[1] == 0xd8 &&
        bytes[2] == 0xff) {
      return 'image/jpeg';
    }
    return null;
  }
}
