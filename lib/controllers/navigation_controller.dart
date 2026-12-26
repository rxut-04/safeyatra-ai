import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

class NavigationController extends GetxController {
  static NavigationController get to => Get.find<NavigationController>();

  final RxInt currentIndex = 0.obs;
  final Rx<LatLng?> focusedMapPoint = Rx<LatLng?>(null);

  void changePage(int index) {
    currentIndex.value = index;
  }

  void openMapAt(LatLng point) {
    focusedMapPoint.value = point;
    currentIndex.value = 1;
  }
}
