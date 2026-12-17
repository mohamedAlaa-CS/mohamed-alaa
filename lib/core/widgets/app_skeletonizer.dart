import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../theme/app_colors.dart';

/// Shared [Skeletonizer] wrapper styled with the Editorial Light palette.
class AppSkeletonizer extends StatelessWidget {
  const AppSkeletonizer({
    super.key,
    required this.enabled,
    required this.child,
  });

  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: enabled,
      effect: const ShimmerEffect(
        baseColor: AppColors.warmBeige,
        highlightColor: AppColors.warmPaper,
        duration: Duration(milliseconds: 1200),
      ),
      child: child,
    );
  }
}
