import 'package:flutter/material.dart';

import '../../core/theme/app_sizes.dart';

/// Fades [child] in and lifts it a few pixels when it first appears; the
/// [index]-th row starts a little later, so a list settles in calmly.
class FadeIn extends StatelessWidget {
  const FadeIn({super.key, required this.child, this.index = 0});

  final Widget child;

  /// Position in the list; only the first few rows are staggered.
  final int index;

  @override
  Widget build(BuildContext context) {
    final delay = AppSizes.fadeInStagger * index.clamp(0, 6);
    final total = AppSizes.fadeInDuration + delay;
    final start = delay.inMilliseconds / total.inMilliseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      curve: Interval(start, 1, curve: Curves.easeOutCubic),
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 8 * (1 - value)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
