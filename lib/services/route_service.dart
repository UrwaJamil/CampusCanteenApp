import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../utils/app_constants.dart';

/// Why a road route is missing (the map then draws a dashed straight line).
enum RouteFailureReason { offline, server }

class RouteFailure implements Exception {
  const RouteFailure(this.reason);
  final RouteFailureReason reason;
}

/// Road route from the public OSRM server:
/// GET {osrm}/{fromLng},{fromLat};{toLng},{toLat}?overview=full&geometries=geojson
/// The http client is created per call unless injected (tests).
class RouteService {
  RouteService({this._client});

  final http.Client? _client;

  static Uri routeUri(LatLng from, LatLng to) => Uri.parse(
    '${AppConstants.osrmBaseUrl}/'
    '${from.longitude},${from.latitude};${to.longitude},${to.latitude}'
    '?overview=full&geometries=geojson',
  );

  /// Road points canteen → delivery. Throws [RouteFailure].
  Future<List<LatLng>> fetchRoute(LatLng from, LatLng to) async {
    final client = _client ?? http.Client();
    try {
      final response = await client
          .get(routeUri(from, to))
          .timeout(AppConstants.routeTimeout);
      if (response.statusCode != HttpStatus.ok) {
        throw const RouteFailure(RouteFailureReason.server);
      }
      return parseOsrm(response.body);
    } on SocketException {
      throw const RouteFailure(RouteFailureReason.offline);
    } on TimeoutException {
      throw const RouteFailure(RouteFailureReason.offline);
    } on http.ClientException {
      throw const RouteFailure(RouteFailureReason.offline);
    } on FormatException {
      throw const RouteFailure(RouteFailureReason.server);
    } finally {
      if (_client == null) client.close();
    }
  }

  /// OSRM JSON → points. GeoJSON coordinates are [lng, lat]. Throws
  /// [FormatException] if `code` isn't "Ok" or there is no usable route.
  static List<LatLng> parseOsrm(String body) {
    final json = jsonDecode(body);
    if (json is! Map || json['code'] != 'Ok') {
      throw const FormatException('OSRM: no route');
    }
    final routes = json['routes'];
    if (routes is! List || routes.isEmpty) {
      throw const FormatException('OSRM: no routes');
    }
    final coords = (routes.first as Map)['geometry']?['coordinates'];
    if (coords is! List || coords.length < 2) {
      throw const FormatException('OSRM: no geometry');
    }
    return [
      for (final c in coords)
        if (c is List && c.length >= 2)
          LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()),
    ];
  }
}
