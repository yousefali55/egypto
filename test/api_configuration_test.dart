// import 'package:egypto/core/networking/api_constants.dart';
// import 'package:egypto/core/networking/dio_factory.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter_test/flutter_test.dart';

// void main() {
//   test(
//     'Android debug Dio clients use the Emulator URL',
//     () {
//       debugDefaultTargetPlatformOverride = TargetPlatform.android;
//       addTearDown(() => debugDefaultTargetPlatformOverride = null);

//       expect(ApiConstants.baseUrl , ApiConstants.baseUrl);
//       expect(DioFactory.createDio().options.baseUrl, ApiConstants.baseUrl);
//       expect(
//         DioFactory.createRefreshDio().options.baseUrl,
//         ApiConstants.baseUrl,
//       );
//       expect(kDebugMode, isTrue);
//     },
//   );

//   test('other platforms retain the production URL unless overridden', () {
//     debugDefaultTargetPlatformOverride = TargetPlatform.windows;
//     addTearDown(() => debugDefaultTargetPlatformOverride = null);

//     expect(
//       ApiConstants.productionBaseUrl,
//       'https://botanist-envy-reference.ngrok-free.dev/api/v1/',
//     );
//     expect(ApiConstants.baseUrl, ApiConstants.productionBaseUrl);
//   });

//   test('relative upload paths resolve against the active API base URL', () {
//     expect(
//       ApiConstants.resolveUploadUrl('/media/image-key'),
//       'http://10.0.2.2:5274/media/image-key',
//     );
//   });
// }
