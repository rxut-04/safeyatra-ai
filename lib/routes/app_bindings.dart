import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../controllers/control_room_controller.dart';
import '../controllers/navigation_controller.dart';
import '../controllers/safety_monitoring_controller.dart';

class AppBindings extends Bindings {
  @override
  void dependencies() {
    Get.put<NavigationController>(NavigationController(), permanent: true);
    Get.put<AuthController>(AuthController(), permanent: true);
    Get.put<SafetyMonitoringController>(
      SafetyMonitoringController(),
      permanent: true,
    );
    Get.lazyPut<ControlRoomController>(
      () => ControlRoomController(),
      fenix: true,
    );
  }
}
