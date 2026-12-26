import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'config/constants.dart';
import 'config/theme.dart';
import 'routes/app_bindings.dart';
import 'routes/app_routes.dart';
import 'screens/splash/splash_screen.dart';
import 'services/blockchain_service.dart';
import 'services/geofence_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  await Hive.initFlutter();

  Get.put<BlockchainService>(BlockchainService(), permanent: true);
  Get.put<GeoFenceService>(GeoFenceService(), permanent: true);

  runApp(const SmartTouristApp());
}

class SmartTouristApp extends StatelessWidget {
  const SmartTouristApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      builder: (context, child) {
        return Theme(
          data: AppTheme.themeFor(context),
          child: child ?? const SizedBox.shrink(),
        );
      },
      initialBinding: AppBindings(),
      home: const SplashScreen(),
      getPages: AppRoutes.getRoutes(),
      defaultTransition: Transition.cupertino,
      transitionDuration: const Duration(milliseconds: 220),
    );
  }
}
