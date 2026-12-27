import 'package:egypto/egypto_app.dart';
import 'package:egypto/features/onboarding/data/cubit/on_boarding_cubit.dart';
import 'package:egypto/features/onboarding/screens/onboarding_screen.dart';
import 'package:egypto/utils/prefs_helper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'onboarding completion persists without clearing other preferences',
    () async {
      SharedPreferences.setMockInitialValues({'boolOtp': true});
      await PrefsHelper.init();

      expect(PrefsHelper.hasCompletedOnboarding(), isFalse);
      expect(PrefsHelper.getBoolOtp(), isTrue);

      expect(await PrefsHelper.setOnboardingCompleted(), isTrue);
      await PrefsHelper.init();

      expect(PrefsHelper.hasCompletedOnboarding(), isTrue);
      expect(PrefsHelper.getBoolOtp(), isTrue);
    },
  );

  testWidgets('first-launch app root displays the existing onboarding flow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(428, 875);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final dependencies = GetIt.instance;
    await dependencies.reset();
    dependencies.registerFactory<OnBoardingCubit>(() => OnBoardingCubit());

    await tester.pumpWidget(const EgyptoApp(showOnboarding: true));

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text('Search Easily'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await dependencies.reset();
  });
}
