import 'package:flutter/material.dart';
import 'package:egypto/core/widgets/egypto_loading.dart';

class AppSkeltonizer extends StatelessWidget {
  final bool enabled;
  final Widget child;
  const AppSkeltonizer({super.key, required this.enabled, required this.child});

  @override
  Widget build(BuildContext context) {
    return EgyptoLoadingOverlay(
      isLoading: enabled,
      child: child,
    );
  }
}
