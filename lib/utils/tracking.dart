import 'dart:math' as math;

import 'package:latlong2/latlong.dart';

import '../models/order_model.dart';

import 'app_constants.dart';
import 'app_strings.dart';

/// Pure tracking maths (no Flutter / Firebase), unit-tested.
class Tracking {
  Tracking._();

  static const int stepReceived = 0;
  static const int stepPreparing = 1;
  static const int stepPickedUp = 2;
  static const int stepArriving = 3;
  static const int stepCount = 4;

  /// Whole minutes since [orderedAt] (never negative).
  static int elapsedMins(DateTime orderedAt, DateTime now) =>
      math.max(0, now.difference(orderedAt).inMinutes);

  /// Timeline step from the order status:
  /// - new (and cancelled) → 0 received;
  /// - processing → 1 preparing, then 2 picked up / 3 arriving soon after
  ///   [AppConstants.stepPickedUpAfterProcessingMin] /
  ///   [AppConstants.stepArrivingAfterProcessingMin] minutes since
  ///   [statusUpdatedAt] (null = just changed);
  /// - delivered → [stepCount]: every step done.
  static int stepFor(String status, DateTime? statusUpdatedAt, DateTime now) {
    switch (status) {
      case OrderStatus.delivered:
        return stepCount;
      case OrderStatus.processing:
        final mins = statusUpdatedAt == null
            ? 0
            : elapsedMins(statusUpdatedAt, now);
        if (mins >= AppConstants.stepArrivingAfterProcessingMin) {
          return stepArriving;
        }
        if (mins >= AppConstants.stepPickedUpAfterProcessingMin) {
          return stepPickedUp;
        }
        return stepPreparing;
      default:
        return stepReceived;
    }
  }

  /// max(0, expected − elapsed).
  static int remainingMins(int expectedMins, int elapsedMins) =>
      math.max(0, expectedMins - elapsedMins);

  /// Simulated courier progress along the route: 0 until minute 10 (at the
  /// canteen), then linear to 1 at [expectedMins]. Uses fractional minutes.
  static double courierFraction(Duration elapsed, int expectedMins) {
    const start = AppConstants.stepPickedUpFromMin;
    final span = expectedMins - start;
    if (span <= 0) return elapsed.inSeconds >= start * 60 ? 1 : 0;
    final mins = elapsed.inMilliseconds / Duration.millisecondsPerMinute;
    return ((mins - start) / span).clamp(0.0, 1.0);
  }

  /// "Ordered At 27 Nov, 2:05pm" (dd MMM, h:mma, lowercase am / pm).
  static String orderedAtText(DateTime at) {
    final t = at.toLocal();
    final day = t.day.toString().padLeft(2, '0');
    final month = AppStrings.monthsShort[t.month - 1];
    final hour12 = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final minute = t.minute.toString().padLeft(2, '0');
    final suffix = t.hour < 12 ? AppStrings.am : AppStrings.pm;
    return AppStrings.orderedAt('$day $month, $hour12:$minute$suffix');
  }

  static const Distance _distance = Distance();

  /// Point at [fraction] (0–1) of the polyline's LENGTH (not of its point
  /// count). Empty → null; one point → that point.
  static LatLng? pointAlong(List<LatLng> points, double fraction) {
    if (points.isEmpty) return null;
    if (points.length == 1) return points.first;
    final f = fraction.clamp(0.0, 1.0);
    final segments = <double>[];
    var total = 0.0;
    for (var i = 1; i < points.length; i++) {
      final d = _distance.as(LengthUnit.Meter, points[i - 1], points[i]);
      segments.add(d);
      total += d;
    }
    if (total == 0) return points.first;
    var target = total * f;
    for (var i = 0; i < segments.length; i++) {
      final seg = segments[i];
      if (target <= seg || i == segments.length - 1) {
        final t = seg == 0 ? 0.0 : (target / seg).clamp(0.0, 1.0);
        final a = points[i];
        final b = points[i + 1];
        return LatLng(
          a.latitude + (b.latitude - a.latitude) * t,
          a.longitude + (b.longitude - a.longitude) * t,
        );
      }
      target -= seg;
    }
    return points.last;
  }
}
