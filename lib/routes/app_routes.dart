import 'package:get/get.dart';
import '../screens/admin/control_room_screen.dart';
import '../screens/ai_chat/safety_assistant_screen.dart';
import '../screens/auth/auth_screen.dart';
import '../screens/main_navigation_screen.dart';
import '../screens/splash/splash_screen.dart';

class AppRoutes {
  static const String splash = '/splash';
  static const String auth = '/auth';
  static const String main = '/main';
  static const String controlRoom = '/control-room';
  static const String assistant = '/assistant';

  static List<GetPage> getRoutes() => [
        GetPage(name: splash, page: () => const SplashScreen()),
        GetPage(name: auth, page: () => const AuthScreen()),
        GetPage(name: main, page: () => const MainNavigationScreen()),
        GetPage(name: controlRoom, page: () => const ControlRoomScreen()),
        GetPage(name: assistant, page: () => const SafetyAssistantScreen()),
      ];
}
