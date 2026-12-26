import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import '../models/tourist_user.dart';
import '../services/auth_service.dart';

class AuthController extends GetxController {
  static AuthController get to => Get.find<AuthController>();

  final _auth = AuthService();
  final _uuid = const Uuid();

  final Rx<TouristUser?> currentUser = Rx<TouristUser?>(null);
  final RxBool isLoading = false.obs;

  Future<bool> restoreSession() async {
    final stored = await _auth.getStoredUser();
    currentUser.value = stored;
    return stored != null;
  }

  Future<void> registerUser({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String nationality,
    UserRole role = UserRole.tourist,
    String? badgeNo,
    String? emergencyContactName,
    String? emergencyContactPhone,
  }) async {
    isLoading.value = true;
    try {
      final user = await _auth.register(
        name: name,
        email: email,
        phone: phone,
        password: password,
        nationality: nationality,
        role: role,
        badgeNo: badgeNo,
        emergencyContactName: emergencyContactName,
        emergencyContactPhone: emergencyContactPhone,
      );
      currentUser.value = user;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> loginUser({
    required String phone,
    required String password,
  }) async {
    isLoading.value = true;
    try {
      final user = await _auth.login(phone: phone, password: password);
      if (user != null) {
        currentUser.value = user;
        return true;
      }
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> switchRole(UserRole role) async {
    final u = currentUser.value;
    if (u == null) return;
    final updated = u.copyWith(
      role: role,
      badgeNo: role == UserRole.police ? (u.badgeNo ?? 'MH-POL-407') : u.badgeNo,
    );
    currentUser.value = updated;
    await _auth.persistUser(updated);
  }

  Future<void> addEmergencyContact({
    required String name,
    required String phone,
    required String relation,
  }) async {
    final u = currentUser.value;
    if (u == null) return;
    final contact = EmergencyContact(
      id: _uuid.v4(),
      name: name.trim(),
      phone: phone.trim(),
      relation: relation.trim(),
    );
    final updated = u.copyWith(
      emergencyContacts: [...u.emergencyContacts, contact],
    );
    currentUser.value = updated;
    await _auth.persistUser(updated);
    await _auth.addEmergencyContactToDb(u.userId, contact);
  }

  Future<void> removeEmergencyContact(String id) async {
    final u = currentUser.value;
    if (u == null) return;
    final updated = u.copyWith(
      emergencyContacts:
          u.emergencyContacts.where((c) => c.id != id).toList(),
    );
    currentUser.value = updated;
    await _auth.persistUser(updated);
    await _auth.removeEmergencyContactFromDb(id);
  }

  Future<void> logout() async {
    await _auth.clearSession();
    currentUser.value = null;
  }
}
