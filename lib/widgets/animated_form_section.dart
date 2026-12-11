import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

import '../utils/app_sizes.dart';

/// Part of a form that appears / disappears with a smooth size animation
/// (Sign Up address block and admin code), safe inside [AuthScaffold].
///
/// AuthScaffold sizes its column with IntrinsicHeight. A plain AnimatedSize
/// reports its NEW child's intrinsic height at once, so while a section
/// shrinks it is still taller than reported and the column overflows for
/// the length of the animation (seen on small phones). This section
/// reports at least the height it had in the last layout, so the reported
/// height is never smaller than the animated one.
class AnimatedFormSection extends StatelessWidget {
  const AnimatedFormSection({
    super.key,
    required this.child,
    this.duration = AppSizes.accountToggleDuration,
  });

  final Widget child;
  final Duration duration;

  @override
  Widget build(BuildContext context) => _AtLeastLastHeight(
    child: AnimatedSize(
      duration: duration,
      curve: Curves.easeInOut,
      alignment: Alignment.topCenter,
      child: child,
    ),
  );
}

class _AtLeastLastHeight extends SingleChildRenderObjectWidget {
  const _AtLeastLastHeight({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderAtLeastLastHeight();
}

class _RenderAtLeastLastHeight extends RenderProxyBox {
  double _lastHeight = 0;

  @override
  void performLayout() {
    super.performLayout();
    if (size.height == _lastHeight) return;
    _lastHeight = size.height;
    // One more layout after the height changed, so the reported height
    // catches up with the final size once the animation stops.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (attached) markNeedsLayout();
    });
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      math.max(super.computeMinIntrinsicHeight(width), _lastHeight);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      math.max(super.computeMaxIntrinsicHeight(width), _lastHeight);
}
