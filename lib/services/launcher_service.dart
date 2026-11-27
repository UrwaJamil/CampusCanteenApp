import 'package:url_launcher/url_launcher.dart';

/// Phone calls through url_launcher (tel: intent). Android needs the
/// `<queries>` tel entry in AndroidManifest.xml.
class LauncherService {
  /// Opens the dialer for [phone]; false if no app can handle it.
  Future<bool> call(String phone) async {
    try {
      return await launchUrl(Uri(scheme: 'tel', path: phone));
    } catch (_) {
      return false;
    }
  }
}
