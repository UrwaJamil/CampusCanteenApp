import 'package:get/get.dart';

import '../../controllers/admin_edit_profile_controller.dart';
import '../../services/auth_service.dart';
import '../../services/photo_service.dart';
import '../../services/profile_service.dart';

/// Admin Edit Profile (/admin/edit-profile).
class AdminEditProfileBinding extends Bindings {
  @override
  void dependencies() {
    // lazyPut never replaces an existing registration (tests pre-register fakes).
    Get.lazyPut<ProfileService>(() => ProfileService(), fenix: true);
    Get.lazyPut<PhotoService>(() => PhotoService(), fenix: true);
    Get.lazyPut<AdminEditProfileController>(
      () => AdminEditProfileController(
        Get.find<AuthService>(),
        Get.find<ProfileService>(),
        Get.find<PhotoService>(),
      ),
    );
  }
}
