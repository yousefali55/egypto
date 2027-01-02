import 'package:egypto/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = S.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      appBar: AppBar(title: Text(strings.messages)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(24.w, 20.h, 24.w, 110.h),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _ConversationIllustration(isRtl: isRtl),
                  SizedBox(height: 28.h),
                  Text(
                    strings.messagesComingSoonTitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontSize: 27.sp,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    strings.messagesComingSoonDescription,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontSize: 16.sp,
                      height: 1.55,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ConversationIllustration extends StatelessWidget {
  const _ConversationIllustration({required this.isRtl});

  final bool isRtl;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final surface = theme.colorScheme.surfaceContainerHighest;
    return SizedBox(
      width: 220.w,
      height: 190.h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 18.h,
            left: isRtl ? 20.w : null,
            right: isRtl ? null : 20.w,
            child: Container(
              width: 96.w,
              height: 78.h,
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(24.r),
              ),
              child: Icon(
                Icons.chat_bubble_outline_rounded,
                size: 38.sp,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Positioned(
            bottom: 18.h,
            right: isRtl ? 20.w : null,
            left: isRtl ? null : 20.w,
            child: Container(
              width: 112.w,
              height: 88.h,
              decoration: BoxDecoration(
                color: primary.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(28.r),
              ),
              child: Icon(Icons.forum_outlined, size: 44.sp, color: primary),
            ),
          ),
          Positioned(
            top: 8.h,
            right: isRtl ? 58.w : null,
            left: isRtl ? null : 58.w,
            child: Container(
              width: 12.w,
              height: 12.w,
              decoration: BoxDecoration(
                color: primary.withValues(alpha: 0.55),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
