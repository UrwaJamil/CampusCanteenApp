import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../services/auth_service.dart';
import '../routes/app_routes.dart';

/// Admin-only routes: signed out → Sign In; signed in but not an admin
/// (role not loaded or 'user') → the user home.
///
/// Routing only: the real protection is the Firestore rules.
class AdminMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final auth = Get.find<AuthService>();
    if (auth.currentUid == null) {
      return const RouteSettings(name: AppRoutes.signIn);
    }
    if (!auth.isAdmin) return const RouteSettings(name: AppRoutes.home);
    return null;
  }
}

/// User-only routes (home with its Cart tab, shopping, checkout, track
/// order): admins are sent to the admin shell.
class UserOnlyMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    if (Get.find<AuthService>().isAdmin) {
      return const RouteSettings(name: AppRoutes.adminShell);
    }
    return null;
  }
}
