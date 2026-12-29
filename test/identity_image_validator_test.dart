import 'dart:io';

import 'package:egypto/features/my_account/data/identity_image_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory directory;
  late IdentityImageValidator validator;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('egypto-id-validation-');
    validator = IdentityImageValidator();
  });

  tearDown(() async {
    await directory.delete(recursive: true);
  });

  test('detects JPEG bytes even when the extension claims PNG', () async {
    final file = File('${directory.path}/mislabeled.png');
    await file.writeAsBytes([0xff, 0xd8, 0xff, 0x00]);

    final image = await validator.validate(file.path);

    expect(image.mediaType.toString(), 'image/jpeg');
    expect(image.extension, 'jpeg');
  });

  test('detects PNG and WebP signatures', () async {
    final png = File('${directory.path}/front.jpg');
    await png.writeAsBytes([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]);
    final webp = File('${directory.path}/back.bin');
    await webp.writeAsBytes([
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
    ]);

    expect(
      (await validator.validate(png.path)).mediaType.toString(),
      'image/png',
    );
    expect(
      (await validator.validate(webp.path)).mediaType.toString(),
      'image/webp',
    );
  });

  test('rejects missing, empty, unsupported, and oversized files', () async {
    final empty = File('${directory.path}/empty.jpg');
    await empty.create();
    final unsupported = File('${directory.path}/unsupported.jpg');
    await unsupported.writeAsBytes([0x00, 0x01, 0x02]);
    final oversized = File('${directory.path}/oversized.jpg');
    final handle = await oversized.open(mode: FileMode.write);
    await handle.writeFrom([0xff, 0xd8, 0xff]);
    await handle.truncate(IdentityImageValidator.maximumBytes + 1);
    await handle.close();

    await expectLater(
      validator.validate('${directory.path}/missing.jpg'),
      throwsA(
        isA<IdentityImageValidationException>().having(
          (error) => error.failure,
          'failure',
          IdentityImageValidationFailure.unavailable,
        ),
      ),
    );
    await expectLater(
      validator.validate(empty.path),
      throwsA(
        isA<IdentityImageValidationException>().having(
          (error) => error.failure,
          'failure',
          IdentityImageValidationFailure.empty,
        ),
      ),
    );
    await expectLater(
      validator.validate(unsupported.path),
      throwsA(
        isA<IdentityImageValidationException>().having(
          (error) => error.failure,
          'failure',
          IdentityImageValidationFailure.unsupportedFormat,
        ),
      ),
    );
    await expectLater(
      validator.validate(oversized.path),
      throwsA(
        isA<IdentityImageValidationException>().having(
          (error) => error.failure,
          'failure',
          IdentityImageValidationFailure.tooLarge,
        ),
      ),
    );
  });
}
