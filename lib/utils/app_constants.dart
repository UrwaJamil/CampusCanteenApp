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

  /// Version of the Figma example data (`SeedData`) written to Firestore by
  /// `SeedService` (1: menu, deal, customers, orders, reviews; 2: + Bessie
  /// Cooper's 3 reviews and the seeding admin's empty profile fields).
  /// The admin Dashboard seeds automatically while
  /// `meta/seed.version` is lower: raise it when SeedData changes.
  static const int seedVersion = 2;

  /// The ONLY accounts that get Figma example data (compared with
  /// `AuthService.normalizePhone`, so "03000000000" == "+923000000000").
  /// Demo admin (Urwa Jamil): the store seed + the "Zara Store" profile.
  /// Demo user (Ajwa Irfan): 8 sample orders (`seed_u_1..8`). Every other
  /// account starts empty. Change the numbers here.
  static const String demoAdminPhone = '03000000000';
  static const String demoUserPhone = '03001111111';

  /// Admin side (placeholders until a settings screen exists).
  static const String canteenDisplayName = 'Smart Canteen';
  static const String canteenCity = 'Italy'; // PLACEHOLDER
  static const String universityName =
      'Begum Nusrat Bhutto Women University, Sukkur';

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

  /// Timeline (Track Order), driven by the order status:
  /// new → step 0 · processing → step 1, then step 2 / 3 after these many
  /// minutes since statusUpdatedAt (assumed: the old 10 / 17 min from the
  /// order minus the 2 min "received" phase) · delivered → all done.
  static const int stepPickedUpAfterProcessingMin = 8;
  static const int stepArrivingAfterProcessingMin = 15;

  /// Simulated courier: leaves the canteen this many minutes after the
  /// order (only once the status reached step 2).
  static const int stepPickedUpFromMin = 10;

  /// Refresh of the remaining minutes + timeline, and of the simulated
  /// courier.
  static const Duration trackRefresh = Duration(seconds: 30);
  static const Duration courierTick = Duration(seconds: 5);

  /// Map zoom when there is only one point to show (assumed).
  static const double mapSinglePointZoom = 16;
  static const double mapMaxFitZoom = 17; // assumed

  /// Admin menu photo: gallery image max 600 wide, JPEG 70, stored base64
  /// in `products/{id}.imageBase64`, max 700 KB encoded.
  static const double menuPhotoMaxWidth = 600;
  static const int menuPhotoQuality = 70;
  static const int menuPhotoMaxBase64Length = 700 * 1024;
}
