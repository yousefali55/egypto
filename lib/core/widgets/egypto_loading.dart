import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Shared loading UI: use [EgyptoLoadingIndicator] inline, [EgyptoLoadingScreen]
/// for a blocking page state, or [EgyptoLoadingOverlay] over an existing page.
class EgyptoLoadingIndicator extends StatefulWidget {
  const EgyptoLoadingIndicator({
    super.key,
    this.size = 18,
    this.spacing = 14,
    this.color,
  }) : assert(size > 0),
       assert(spacing >= 0);

  final double size;
  final double spacing;
  final Color? color;

  @override
  State<EgyptoLoadingIndicator> createState() => _EgyptoLoadingIndicatorState();
}

class _EgyptoLoadingIndicatorState extends State<EgyptoLoadingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final inactiveColor =
        widget.color ??
        (isDark
            ? theme.colorScheme.onSurfaceVariant
            : theme.colorScheme.primary);
    final activeColor =
        widget.color ??
        (isDark ? theme.colorScheme.onSurface : theme.colorScheme.primary);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (index) {
          final phase = (_controller.value * 3 - index + 1.5) % 3;
          final distance = (phase - 1.5).abs();
          final pulse = (1 - distance).clamp(0.0, 1.0);
          final color = Color.lerp(inactiveColor, activeColor, pulse)!;
          final opacity = isDark ? 0.55 + pulse * 0.45 : 0.32 + pulse * 0.68;

          return Padding(
            padding: EdgeInsetsDirectional.only(
              end: index == 2 ? 0 : widget.spacing,
            ),
            child: Transform.scale(
              scale: 0.9 + pulse * 0.1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.transparent,
                  border: Border.all(
                    color: color.withValues(alpha: opacity),
                    width: math.max(1.2, widget.size * 0.065),
                  ),
                ),
                child: SizedBox.square(dimension: widget.size),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Branded blocking loading state for a page that has no existing content yet.
class EgyptoLoadingScreen extends StatelessWidget {
  const EgyptoLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ColoredBox(
      color: theme.scaffoldBackgroundColor,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final heightLimitedWidth =
                math.max(0.0, constraints.maxHeight - 80) * 595 / 842;
            final logoWidth = math.min(
              260.0,
              math.min(constraints.maxWidth * 0.72, heightLimitedWidth),
            ).toDouble();
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    theme.brightness == Brightness.dark
                        ? 'assets/images/logo_dark_splash.png'
                        : 'assets/images/logo_light_splash.png',
                    width: logoWidth,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 8),
                  const EgyptoLoadingIndicator(size: 24, spacing: 18),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Places a modal, back-navigation-blocking Egypto loading state over [child].
class EgyptoLoadingOverlay extends StatelessWidget {
  const EgyptoLoadingOverlay({
    super.key,
    required this.isLoading,
    required this.child,
  });

  final bool isLoading;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final background = Theme.of(context).scaffoldBackgroundColor;
    return PopScope(
      canPop: !isLoading,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AbsorbPointer(absorbing: isLoading, child: child),
          if (isLoading) ...[
            ModalBarrier(dismissible: false, color: background),
            const IgnorePointer(child: EgyptoLoadingScreen()),
          ],
        ],
      ),
    );
  }
}

/// Pull-to-refresh behavior using the shared circles instead of Material's spinner.
class EgyptoRefreshIndicator extends StatefulWidget {
  const EgyptoRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
    this.size = 16,
    this.semanticsLabel,
  });

  final Future<void> Function() onRefresh;
  final Widget child;
  final double size;
  final String? semanticsLabel;

  @override
  State<EgyptoRefreshIndicator> createState() => _EgyptoRefreshIndicatorState();
}

class _EgyptoRefreshIndicatorState extends State<EgyptoRefreshIndicator> {
  final ValueNotifier<bool> _refreshing = ValueNotifier(false);

  @override
  void dispose() {
    _refreshing.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    _refreshing.value = true;
    try {
      await widget.onRefresh();
    } finally {
      if (mounted) _refreshing.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        RefreshIndicator.noSpinner(
          onRefresh: _handleRefresh,
          semanticsLabel: widget.semanticsLabel,
          child: widget.child,
        ),
        ValueListenableBuilder<bool>(
          valueListenable: _refreshing,
          builder: (context, refreshing, _) {
            if (!refreshing) return const SizedBox.shrink();
            return PositionedDirectional(
              top: 8,
              start: 0,
              end: 0,
              child: IgnorePointer(
                child: Center(child: EgyptoLoadingIndicator(size: widget.size)),
              ),
            );
          },
        ),
      ],
    );
  }
}
