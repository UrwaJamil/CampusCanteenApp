import 'package:latlong2/latlong.dart';

/// Business constants (not design values).
class AppConstants {
  AppConstants._();

  /// App id (Android applicationId), sent as the map tiles user agent.
  static const String appId = 'com.smartcanteen.smart_canteen';

  /// Flat delivery charge in PKR added to every order. Figma shows a
  /// placeholder amount; 100 is the agreed value until pricing comes from
  /// the backend.
  static const int deliveryCharges = 100;

  /// Order ids are random 7-digit numbers (1000000–9999999).
  static const int orderIdMin = 1000000;
  static const int orderIdRange = 9000000;

  /// Saving an order waits for the server; give up after this (offline).
  /// The doc id is the order id, so a retry overwrites, never duplicates.
  static const Duration orderSaveTimeout = Duration(seconds: 15); // assumed

  /// Profile: show the Figma sample orders (lib/data/sample_orders.dart) in
  /// a tab that has no real orders yet. Set to false to switch them off;
  /// the tabs then show "No ongoing orders" / "No past orders".
  static const bool showSampleOrders = true;

  /// Profile: how often ongoing / history is recomputed (only while at
  /// least one order is ongoing).
  static const Duration orderStatusRefresh = Duration(minutes: 1);

  /// Profile photo: picked from the gallery at max 300 x 300, JPEG 70,
  /// stored base64 in users/{uid}.photoBase64 (max 500 KB encoded; the
  /// whole Firestore doc limit is 1 MiB).
  static const double photoMaxSize = 300;
  static const int photoQuality = 70;
  static const int photoMaxBase64Length = 500 * 1024;

  // ───────── Track Order ─────────

  /// KFUEIT campus centre, Abu Dhabi Road, Rahim Yar Khan. PLACEHOLDER:
  /// refine to the canteen building later.
  static const LatLng canteenLocation = LatLng(28.3808, 70.3745);

  /// PLACEHOLDERS until restaurants / couriers come from the backend.
  static const String canteenName = 'Uttora Coffee House';
  static const String courierName = 'Robert F.';
  static const String courierPhone = '+920000000000';

  /// CARTO light basemap (free, closest to the Figma map style).
  static const String mapTileUrl =
      'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png';
  static const List<String> mapTileSubdomains = ['a', 'b', 'c', 'd'];
  static const String mapAttributionOsm = 'OpenStreetMap contributors';
  static const String mapAttributionCarto = 'CARTO';

  /// Public OSRM demo server (road route, GeoJSON geometry).
  static const String osrmBaseUrl =
      'https://router.project-osrm.org/route/v1/driving';
  static const Duration routeTimeout = Duration(seconds: 10);

  /// Device location: give up after this (assumed).
  static const Duration locationTimeout = Duration(seconds: 10);

  /// Timeline / courier timing (minutes since the order).
  static const int stepPreparingFromMin = 2;
  static const int stepPickedUpFromMin = 10; // courier leaves the canteen
  static const int stepArrivingFromMin = 17;

  /// Sample orders are shown as placed this long ago.
  static const Duration sampleOrderAge = Duration(minutes: 2);

  /// Refresh of the remaining minutes + timeline, and of the simulated
  /// courier.
  static const Duration trackRefresh = Duration(seconds: 30);
  static const Duration courierTick = Duration(seconds: 5);

  /// Map zoom when there is only one point to show (assumed).
  static const double mapSinglePointZoom = 16;
  static const double mapMaxFitZoom = 17; // assumed
}
