enum PaymentReceiptFailure {
  galleryAccess,
  galleryPermissionDenied,
  unsupportedFormat,
  fileTooLarge,
  fileRead,
  multipartConstruction,
  network,
  validation,
  unauthorized,
  notFound,
  conflict,
  payloadTooLarge,
  unsupportedMediaType,
  server,
  unknown,
}

class PaymentReceiptException implements Exception {
  const PaymentReceiptException({
    required this.failure,
    this.statusCode,
    this.cause,
    this.fileName,
    this.fileExtension,
    this.fileSize,
    this.mimeType,
  });

  final PaymentReceiptFailure failure;
  final int? statusCode;
  final Object? cause;
  final String? fileName;
  final String? fileExtension;
  final int? fileSize;
  final String? mimeType;
}
