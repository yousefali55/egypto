import 'package:egypto/core/di/dependency_injection.dart';
import 'package:egypto/core/navigation/app_route_observer.dart';
import 'package:egypto/core/navigation/screens/main_navigation_screen.dart';
import 'package:egypto/core/theming/app_theme.dart';
import 'package:egypto/features/onboarding/data/cubit/on_boarding_cubit.dart';
import 'package:egypto/features/onboarding/screens/onboarding_screen.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EgyptoApp extends StatelessWidget {
  const EgyptoApp({super.key, required this.showOnboarding});

  final bool showOnboarding;

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(428, 875),
      minTextAdapt: true,
      splitScreenMode: true,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        navigatorObservers: [appRouteObserver],
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        supportedLocales: S.delegate.supportedLocales,
        localizationsDelegates: const [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: showOnboarding
            ? BlocProvider(
                create: (_) => getIt<OnBoardingCubit>(),
                child: const OnboardingScreen(),
              )
            : const MainNavigationScreen(),
      ),
    );
  }
}
