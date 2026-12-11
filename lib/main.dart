import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app/bindings/app_binding.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/role_router.dart';
import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'utils/app_strings.dart';
import 'utils/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Registered before the bindings run (their lazyPut keeps this one), so
  // the role read here is cached for the route middlewares.
  final auth = Get.put<AuthService>(AuthService(), permanent: true);
  final initialRoute = await RoleRouter.initialRoute(auth);

  runApp(SmartCanteenApp(initialRoute: initialRoute));
}

class SmartCanteenApp extends StatelessWidget {
  const SmartCanteenApp({super.key, required this.initialRoute});

  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialBinding: AppBinding(),
      initialRoute: initialRoute,
      getPages: AppPages.pages,
    );
  }
}
