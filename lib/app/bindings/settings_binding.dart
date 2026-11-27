import 'package:get/get.dart';

import '../../controllers/add_new_address_controller.dart';
import '../../controllers/address_controller.dart';
import '../../controllers/password_manager_controller.dart';
import '../../controllers/settings_controller.dart';
import '../../services/address_service.dart';
import '../../services/auth_service.dart';
import '../../services/profile_service.dart';

// lazyPut never replaces an existing registration (tests pre-register
// in-memory fakes of the services).

class SettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProfileService>(() => ProfileService(), fenix: true);
    Get.lazyPut<SettingsController>(
      () => SettingsController(
        Get.find<AuthService>(),
        Get.find<ProfileService>(),
      ),
    );
  }
}

class PasswordManagerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PasswordManagerController>(
      () => PasswordManagerController(Get.find<AuthService>()),
    );
  }
}

class AddressBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AddressService>(() => AddressService(), fenix: true);
    Get.lazyPut<AddressController>(
      () => AddressController(
        Get.find<AuthService>(),
        Get.find<AddressService>(),
      ),
    );
  }
}

class AddNewAddressBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AddressService>(() => AddressService(), fenix: true);
    Get.lazyPut<AddNewAddressController>(
      () => AddNewAddressController(
        Get.find<AuthService>(),
        Get.find<AddressService>(),
      ),
    );
  }
}
