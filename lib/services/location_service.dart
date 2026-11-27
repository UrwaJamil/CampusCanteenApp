import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../utils/app_constants.dart';

/// Result of asking for the device location.
enum LocationStatus { ok, serviceDisabled, denied, deniedForever, error }

class LocationResult {
  const LocationResult(this.status, [this.position]);
  final LocationStatus status;
  final LatLng? position;
}

/// Device location through geolocator (permission request included).
/// Static plugin calls happen only inside the methods, so building the
/// service never touches the platform (keeps widget tests plugin-free).
class LocationService {
  /// Checks services + permission (asks once if needed), then reads the
  /// position (times out after [AppConstants.locationTimeout]).
  Future<LocationResult> currentLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const LocationResult(LocationStatus.serviceDisabled);
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        return const LocationResult(LocationStatus.deniedForever);
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.unableToDetermine) {
        return const LocationResult(LocationStatus.denied);
      }
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          timeLimit: AppConstants.locationTimeout,
        ),
      );
      return LocationResult(LocationStatus.ok, LatLng(p.latitude, p.longitude));
    } catch (_) {
      return const LocationResult(LocationStatus.error);
    }
  }

  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();
}
