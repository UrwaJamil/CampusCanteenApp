import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';

import 'package:smart_canteen/models/order_model.dart';
import 'package:smart_canteen/services/route_service.dart';
import 'package:smart_canteen/utils/app_constants.dart';
import 'package:smart_canteen/utils/tracking.dart';

String _osrm(List<List<double>> lngLat, {String code = 'Ok'}) => jsonEncode({
  'code': code,
  'routes': [
    {
      'distance': 1234.5,
      'duration': 300,
      'geometry': {'type': 'LineString', 'coordinates': lngLat},
    },
  ],
});

void main() {
  group('stepFor / remainingMins', () {
    final t0 = DateTime(2026, 11, 27, 14);
    DateTime at(int mins) => t0.add(Duration(minutes: mins));

    test('new → received, delivered → all done, cancelled → received', () {
      expect(
        Tracking.stepFor(OrderStatus.newOrder, t0, at(60)),
        Tracking.stepReceived,
      );
      expect(
        Tracking.stepFor(OrderStatus.delivered, t0, at(0)),
        Tracking.stepCount,
      );
      expect(
        Tracking.stepFor(OrderStatus.cancelled, t0, at(5)),
        Tracking.stepReceived,
      );
    });

    test('processing: preparing, then by minutes since statusUpdatedAt', () {
      const p = OrderStatus.processing;
      expect(Tracking.stepFor(p, t0, at(0)), Tracking.stepPreparing);
      expect(Tracking.stepFor(p, t0, at(7)), Tracking.stepPreparing);
      expect(Tracking.stepFor(p, t0, at(8)), Tracking.stepPickedUp);
      expect(Tracking.stepFor(p, t0, at(14)), Tracking.stepPickedUp);
      expect(Tracking.stepFor(p, t0, at(15)), Tracking.stepArriving);
      expect(Tracking.stepFor(p, t0, at(90)), Tracking.stepArriving);
      // Pending statusUpdatedAt = just changed.
      expect(Tracking.stepFor(p, null, at(90)), Tracking.stepPreparing);
    });

    test('remaining = max(0, expected − elapsed)', () {
      expect(Tracking.remainingMins(20, 0), 20);
      expect(Tracking.remainingMins(20, 2), 18);
      expect(Tracking.remainingMins(20, 20), 0);
      expect(Tracking.remainingMins(20, 35), 0);
    });

    test('elapsed minutes: whole minutes, never negative', () {
      final at = DateTime(2026, 11, 27, 10);
      expect(Tracking.elapsedMins(at, DateTime(2026, 11, 27, 10, 2, 59)), 2);
      expect(Tracking.elapsedMins(at, DateTime(2026, 11, 27, 9, 50)), 0);
    });

    test('courier fraction: canteen until minute 10, then linear', () {
      double f(int mins) =>
          Tracking.courierFraction(Duration(minutes: mins), 20);
      expect(f(0), 0);
      expect(f(10), 0);
      expect(f(15), 0.5);
      expect(f(20), 1);
      expect(f(40), 1);
      expect(
        Tracking.courierFraction(const Duration(minutes: 12, seconds: 30), 20),
        closeTo(0.25, 1e-9),
      );
      // Degenerate: expected ≤ 10 → jumps at minute 10.
      expect(Tracking.courierFraction(const Duration(minutes: 5), 8), 0);
      expect(Tracking.courierFraction(const Duration(minutes: 10), 8), 1);
    });
  });

  group('orderedAtText', () {
    test('"Ordered At dd MMM, h:mma" with lowercase am / pm', () {
      expect(
        Tracking.orderedAtText(DateTime(2026, 11, 27, 14, 5)),
        'Ordered At 27 Nov, 2:05pm',
      );
      expect(
        Tracking.orderedAtText(DateTime(2026, 3, 6, 0, 7)),
        'Ordered At 06 Mar, 12:07am',
      );
      expect(
        Tracking.orderedAtText(DateTime(2026, 9, 6, 12)),
        'Ordered At 06 Sep, 12:00pm',
      );
      expect(
        Tracking.orderedAtText(DateTime(2026, 12, 31, 23, 59)),
        'Ordered At 31 Dec, 11:59pm',
      );
    });
  });

  group('pointAlong (interpolate by distance)', () {
    test('empty / single point', () {
      expect(Tracking.pointAlong(const [], 0.5), isNull);
      expect(
        Tracking.pointAlong(const [LatLng(1, 2)], 0.7),
        const LatLng(1, 2),
      );
    });

    test('straight segment: halfway, ends, clamped', () {
      const line = [LatLng(0, 0), LatLng(0, 2)];
      final mid = Tracking.pointAlong(line, 0.5)!;
      expect(mid.latitude, closeTo(0, 1e-9));
      expect(mid.longitude, closeTo(1, 1e-6));
      expect(Tracking.pointAlong(line, 0), const LatLng(0, 0));
      expect(Tracking.pointAlong(line, 1), const LatLng(0, 2));
      expect(Tracking.pointAlong(line, -1), const LatLng(0, 0));
      expect(Tracking.pointAlong(line, 2), const LatLng(0, 2));
    });

    test('by LENGTH, not by point count', () {
      // Segments of 1° and 2° along the equator: halfway (1.5°) lies
      // inside the second segment.
      const line = [LatLng(0, 0), LatLng(0, 1), LatLng(0, 3)];
      final p = Tracking.pointAlong(line, 0.5)!;
      expect(p.longitude, closeTo(1.5, 1e-3));
      final q = Tracking.pointAlong(line, 1 / 3)!;
      expect(q.longitude, closeTo(1, 1e-3));
    });

    test('zero-length route stays on its point', () {
      const line = [LatLng(5, 5), LatLng(5, 5)];
      expect(Tracking.pointAlong(line, 0.5), const LatLng(5, 5));
    });
  });

  group('OSRM', () {
    const canteen = AppConstants.canteenLocation;
    const home = LatLng(28.42, 70.30);

    test('route URL: lng,lat;lng,lat + overview / geojson', () {
      final uri = RouteService.routeUri(canteen, home);
      expect(
        uri.toString(),
        'https://router.project-osrm.org/route/v1/driving/'
        '70.3745,28.3808;70.3,28.42?overview=full&geometries=geojson',
      );
    });

    test('parse: GeoJSON [lng, lat] → LatLng(lat, lng)', () {
      final points = RouteService.parseOsrm(
        _osrm([
          [70.3745, 28.3808],
          [70.35, 28.4],
          [70.3, 28.42],
        ]),
      );
      expect(points, const [
        LatLng(28.3808, 70.3745),
        LatLng(28.4, 70.35),
        LatLng(28.42, 70.3),
      ]);
    });

    test('parse errors → FormatException', () {
      expect(
        () => RouteService.parseOsrm(_osrm([], code: 'NoRoute')),
        throwsFormatException,
      );
      expect(
        () => RouteService.parseOsrm(jsonEncode({'code': 'Ok', 'routes': []})),
        throwsFormatException,
      );
      expect(
        () => RouteService.parseOsrm(
          _osrm([
            [70.3, 28.4],
          ]),
        ),
        throwsFormatException,
      );
      expect(() => RouteService.parseOsrm('not json'), throwsFormatException);
    });

    test('fetchRoute: 200 → points, requests the OSRM URL', () async {
      late Uri requested;
      final service = RouteService(
        client: MockClient((request) async {
          requested = request.url;
          return http.Response(
            _osrm([
              [70.3745, 28.3808],
              [70.3, 28.42],
            ]),
            200,
          );
        }),
      );
      final points = await service.fetchRoute(canteen, home);
      expect(points, hasLength(2));
      expect(requested, RouteService.routeUri(canteen, home));
    });

    test('fetchRoute failures → RouteFailure(server / offline)', () async {
      Future<RouteFailureReason> reason(MockClient client) async {
        try {
          await RouteService(client: client).fetchRoute(canteen, home);
        } on RouteFailure catch (e) {
          return e.reason;
        }
        fail('expected RouteFailure');
      }

      expect(
        await reason(MockClient((_) async => http.Response('oops', 500))),
        RouteFailureReason.server,
      );
      expect(
        await reason(MockClient((_) async => http.Response('nope', 200))),
        RouteFailureReason.server,
      );
      expect(
        await reason(
          MockClient((_) async => throw const SocketException('offline')),
        ),
        RouteFailureReason.offline,
      );
      expect(
        await reason(
          MockClient((_) async => throw http.ClientException('offline')),
        ),
        RouteFailureReason.offline,
      );
    });
  });

  group('Order location fields', () {
    const base = OrderModel(
      orderId: 1947034,
      items: [OrderItem(name: 'Noodle Ex', price: 500, quantity: 3, image: '')],
      itemsCount: 3,
      subtotal: 1500,
      deliveryCharges: 0,
      total: 1500,
      address: '',
      instructions: '',
      paymentMethod: 'card',
    );

    test('withDelivery → deliveryLat / deliveryLng in the Firestore map', () {
      final order = base.withDelivery(const LatLng(28.4, 70.3));
      expect(order.deliveryLocation, const LatLng(28.4, 70.3));
      final map = order.toMap();
      expect(map['deliveryLat'], 28.4);
      expect(map['deliveryLng'], 70.3);
      expect(map.containsKey('courierLat'), isFalse);

      final none = base.withDelivery(null).toMap();
      expect(none['deliveryLat'], isNull);
      expect(none['deliveryLng'], isNull);
    });

    test('fromMap reads delivery + courier coordinates', () {
      final back = OrderModel.fromMap({
        ...base.toMap()..remove('createdAt'),
        'deliveryLat': 28.4,
        'deliveryLng': 70.3,
        'courierLat': 28.39,
        'courierLng': 70.33,
      });
      expect(back.deliveryLocation, const LatLng(28.4, 70.3));
      expect(back.courierLocation, const LatLng(28.39, 70.33));
      final empty = OrderModel.fromMap(const {});
      expect(empty.deliveryLocation, isNull);
      expect(empty.courierLocation, isNull);
    });
  });
}
