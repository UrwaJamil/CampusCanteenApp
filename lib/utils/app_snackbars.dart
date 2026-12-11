import 'package:get/get.dart';

import 'app_colors.dart';
import 'app_strings.dart';

/// Bottom snackbars in the app's two looks: default (confirmation) and red
/// (error / not allowed). Used by the admin menu controllers.
class AppSnackbars {
  AppSnackbars._();

  static void info(String title, String message) =>
      Get.snackbar(title, message, snackPosition: SnackPosition.BOTTOM);

  static void error(String message, {String title = AppStrings.errorTitle}) =>
      Get.snackbar(
        title,
        message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.error,
        colorText: AppColors.white,
      );
}
