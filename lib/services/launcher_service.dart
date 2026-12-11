import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

/// Phone calls and Google Maps through url_launcher. Android needs the
/// `<queries>` tel / https entries in AndroidManifest.xml.
class LauncherService {
  /// Opens the dialer for [phone]; false if no app can handle it.
  Future<bool> call(String phone) async {
    try {
      return await launchUrl(Uri(scheme: 'tel', path: phone));
    } catch (_) {
      return false;
    }
  }

  /// Google Maps directions URL to [destination] (admin Profile).
  static Uri directionsUri(LatLng destination) => Uri.parse(
    'https://www.google.com/maps/dir/?api=1&destination='
    '${destination.latitude},${destination.longitude}',
  );

  /// Opens Google Maps directions to [destination] in the external app
  /// (Maps, or the browser); false if nothing could open it.
  Future<bool> openDirections(LatLng destination) async {
    try {
      return await launchUrl(
        directionsUri(destination),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      return false;
    }
  }
}
