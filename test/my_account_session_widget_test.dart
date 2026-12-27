import 'package:dio/dio.dart';
import 'package:egypto/core/di/dependency_injection.dart';
import 'package:egypto/core/networking/api_service.dart';
import 'package:egypto/core/security/refresh_token_service.dart';
import 'package:egypto/core/security/token_storage.dart';
import 'package:egypto/core/theming/app_theme.dart';
import 'package:egypto/features/my_account/data/models/user_profile_model.dart';
import 'package:egypto/features/my_account/data/repository/my_account_repo.dart';
import 'package:egypto/features/my_account/presentation/cubit/my_account_cubit.dart';
import 'package:egypto/features/my_account/screens/my_account_screen.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() async => getIt.reset());

  testWidgets('account reloads session after login on another screen', (
    tester,
  ) async {
    final secureStorage = _MemorySecureStorage();
    final tokenStorage = TokenStorage(secureStorage);
    final repository = _ProfileRepo();
    getIt.registerFactory<MyAccountCubit>(
      () => MyAccountCubit(
        repository,
        tokenStorage,
        RefreshTokenService(
          apiService: ApiService(Dio()),
          tokenStorage: tokenStorage,
        ),
      ),
    );
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(428, 875),
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: S.delegate.supportedLocales,
          home: const _AccountHost(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Become a Host'), findsNothing);

    await tokenStorage.saveToken(
      accessToken: 'login-access',
      refreshToken: 'login-refresh',
    );
    await tester.tap(find.text('Activate account'));
    await tester.pumpAndSettle();

    expect(find.text('Amina Cairo'), findsWidgets);
    expect(repository.profileRequests, 1);
  });
}

class _AccountHost extends StatefulWidget {
  const _AccountHost();

  @override
  State<_AccountHost> createState() => _AccountHostState();
}

class _AccountHostState extends State<_AccountHost> {
  bool _isActive = false;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(child: MyAccountScreen(isActive: _isActive)),
      TextButton(
        onPressed: () => setState(() => _isActive = true),
        child: const Text('Activate account'),
      ),
    ],
  );
}

class _ProfileRepo extends MyAccountRepo {
  _ProfileRepo() : super(ApiService(Dio()));

  int profileRequests = 0;

  @override
  Future<UserProfileModel> getProfile() async {
    profileRequests++;
    return const UserProfileModel(
      firstName: 'Amina',
      lastName: 'Cairo',
      email: 'amina@example.test',
    );
  }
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
}
