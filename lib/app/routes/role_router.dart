import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../services/seed_service.dart';
import 'app_routes.dart';

/// Picks the landing route from `users/{uid}.role`.
class RoleRouter {
  RoleRouter._();

  /// 'admin' → the admin shell; anything else (incl. old accounts with no
  /// role) → the user home.
  static String homeFor(String? role) =>
      role == UserModel.roleAdmin ? AppRoutes.adminShell : AppRoutes.home;

  /// App start: signed out → Sign In; signed in → [loadRole] and
  /// [homeFor]. If the role can't be read (Firestore falls back to its
  /// offline cache first), the account is treated as a user.
  static Future<String> initialRoute(AuthService auth) async {
    final uid = auth.currentUid;
    if (uid == null) return AppRoutes.signIn;
    try {
      final role = await auth.loadRole(uid);
      SeedService.runAfterSignIn(uid);
      return homeFor(role);
    } catch (_) {
      return AppRoutes.home;
    }
  }
}
