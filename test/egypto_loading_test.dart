import 'dart:async';

import 'package:egypto/core/widgets/egypto_loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders three hollow circles with a repeating pulse', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: const Center(child: EgyptoLoadingIndicator(size: 12, spacing: 6)),
      ),
    );

    final circles = tester.widgetList<DecoratedBox>(
      find.descendant(
        of: find.byType(EgyptoLoadingIndicator),
        matching: find.byType(DecoratedBox),
      ),
    );
    expect(circles, hasLength(3));
    for (final circle in circles) {
      final decoration = circle.decoration as BoxDecoration;
      expect(decoration.shape, BoxShape.circle);
      expect(decoration.color, Colors.transparent);
      expect(decoration.border, isNotNull);
    }

    final firstColor =
        (circles.first.decoration as BoxDecoration).border!.top.color;
    await tester.pump(const Duration(milliseconds: 500));
    final nextCircles = tester.widgetList<DecoratedBox>(
      find.descendant(
        of: find.byType(EgyptoLoadingIndicator),
        matching: find.byType(DecoratedBox),
      ),
    );
    final nextColor =
        (nextCircles.first.decoration as BoxDecoration).border!.top.color;
    expect(nextColor, isNot(firstColor));

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('selects the matching logo and background for each theme', (
    tester,
  ) async {
    final lightTheme = ThemeData(
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(primary: Color(0xFF174A36)),
      scaffoldBackgroundColor: const Color(0xFFF8F9FB),
    );
    final darkTheme = ThemeData(
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(primary: Color(0xFF174A36)),
      scaffoldBackgroundColor: const Color(0xFF0E141A),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Theme(data: lightTheme, child: const EgyptoLoadingScreen()),
      ),
    );
    expect(
      (tester.widget<Image>(find.byType(Image)).image as AssetImage).assetName,
      'assets/images/logo_light_splash.png',
    );
    expect(
      tester
          .widget<ColoredBox>(
            find.descendant(
              of: find.byType(EgyptoLoadingScreen),
              matching: find.byType(ColoredBox),
            ),
          )
          .color,
      lightTheme.scaffoldBackgroundColor,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Theme(data: darkTheme, child: const EgyptoLoadingScreen()),
      ),
    );
    expect(
      (tester.widget<Image>(find.byType(Image)).image as AssetImage).assetName,
      'assets/images/logo_dark_splash.png',
    );
    expect(
      tester
          .widget<ColoredBox>(
            find.descendant(
              of: find.byType(EgyptoLoadingScreen),
              matching: find.byType(ColoredBox),
            ),
          )
          .color,
      darkTheme.scaffoldBackgroundColor,
    );

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('scales the logo for short viewports', (tester) async {
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: EgyptoLoadingScreen()));
    await tester.pump();

    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('loading overlay blocks taps on the underlying screen', (
    tester,
  ) async {
    var tapCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: EgyptoLoadingOverlay(
          isLoading: true,
          child: Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => tapCount++,
                child: const Text('Underlying action'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Underlying action'), warnIfMissed: false);
    expect(tapCount, 0);
    expect(
      find.descendant(
        of: find.byType(EgyptoLoadingOverlay),
        matching: find.byType(ModalBarrier),
      ),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('refresh loading indicator is removed when refresh completes', (
    tester,
  ) async {
    final refreshCompletion = Completer<void>();
    var refreshStarted = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EgyptoRefreshIndicator(
            onRefresh: () {
              refreshStarted = true;
              return refreshCompletion.future;
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [SizedBox(height: 800)],
            ),
          ),
        ),
      ),
    );

    await tester.drag(find.byType(ListView), const Offset(0, 360));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    expect(refreshStarted, isTrue);
    expect(find.byType(EgyptoLoadingIndicator), findsOneWidget);

    refreshCompletion.complete();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    expect(find.byType(EgyptoLoadingIndicator), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'refresh completion after unmount does not update disposed state',
    (tester) async {
      final refreshCompletion = Completer<void>();
      var refreshStarted = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EgyptoRefreshIndicator(
              onRefresh: () {
                refreshStarted = true;
                return refreshCompletion.future;
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [SizedBox(height: 800)],
              ),
            ),
          ),
        ),
      );

      await tester.drag(find.byType(ListView), const Offset(0, 360));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      expect(refreshStarted, isTrue);

      await tester.pumpWidget(const SizedBox.shrink());
      refreshCompletion.complete();
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );
}
