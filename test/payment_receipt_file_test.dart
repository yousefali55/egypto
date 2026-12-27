import 'dart:typed_data';

import 'package:egypto/features/bookings/data/models/payment_receipt_error.dart';
import 'package:egypto/features/bookings/data/models/payment_receipt_file.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  test('reads PNG bytes without relying on a filesystem path', () async {
    final bytes = Uint8List.fromList([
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
    final receipt = await PaymentReceiptFile.fromXFile(
      XFile.fromData(bytes, name: 'receipt.png'),
    );

    expect(receipt.bytes, bytes);
    expect(receipt.fileName, 'payment-receipt.png');
    expect(receipt.fileExtension, 'png');
    expect(receipt.mimeType, 'image/png');
  });

  test('normalizes JPEG filename to match its actual image bytes', () async {
    final receipt = await PaymentReceiptFile.fromXFile(
      XFile.fromData(
        Uint8List.fromList([0xff, 0xd8, 0xff, 0x00]),
        name: 'receipt.png',
      ),
    );

    expect(receipt.fileName, 'payment-receipt.jpg');
    expect(receipt.fileExtension, 'jpg');
    expect(receipt.mimeType, 'image/jpeg');
  });

  test('rejects content that is not JPEG or PNG', () async {
    await expectLater(
      PaymentReceiptFile.fromXFile(
        XFile.fromData(Uint8List.fromList([0x00, 0x01]), name: 'receipt.jpg'),
      ),
      throwsA(
        isA<PaymentReceiptException>().having(
          (error) => error.failure,
          'failure',
          PaymentReceiptFailure.unsupportedFormat,
        ),
      ),
    );
  });

  test(
    'rejects images larger than the client-side limit before reading',
    () async {
      final file = XFile.fromData(
        Uint8List(PaymentReceiptFile.maxSizeInBytes + 1),
        name: 'large.png',
      );

      await expectLater(
        PaymentReceiptFile.fromXFile(file),
        throwsA(
          isA<PaymentReceiptException>().having(
            (error) => error.failure,
            'failure',
            PaymentReceiptFailure.fileTooLarge,
          ),
        ),
      );
    },
  );
}
