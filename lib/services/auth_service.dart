import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_storage/get_storage.dart';
import 'package:uuid/uuid.dart';
import '../models/tourist_user.dart';
import 'blockchain_service.dart';
import 'neon_db_service.dart';

class AuthService {
  static const _kUserJson = 'auth_tourist_user_v1';

  final _secure = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
  final _box = GetStorage();
  final _db = NeonDbService();
  final _uuid = const Uuid();

  Future<TouristUser?> getStoredUser() async {
    try {
      final raw = await _secure.read(key: _kUserJson);
      if (raw != null && raw.isNotEmpty) {
        return TouristUser.fromJson(Map<String, dynamic>.from(jsonDecode(raw)));
      }
    } catch (_) {}
    final fallback = _box.read(_kUserJson);
    if (fallback is Map) {
      return TouristUser.fromJson(Map<String, dynamic>.from(fallback));
    }
    return null;
  }

  Future<void> persistUser(TouristUser user) async {
    final encoded = jsonEncode(user.toJson());
    _box.write(_kUserJson, user.toJson());
    try {
      await _secure.write(key: _kUserJson, value: encoded);
    } catch (_) {}
  }

  Future<void> clearSession() async {
    _box.remove(_kUserJson);
    try {
      await _secure.delete(key: _kUserJson);
    } catch (_) {}
  }

  Future<TouristUser> register({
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
    final userId = _uuid.v4();
    final issued = await BlockchainService.to.issueDigitalId(
      userId: userId,
      name: name,
      phone: phone,
      nationality: nationality,
    );

    final contacts = <EmergencyContact>[
      if (emergencyContactName != null &&
          emergencyContactName.trim().isNotEmpty &&
          emergencyContactPhone != null &&
          emergencyContactPhone.trim().isNotEmpty)
        EmergencyContact(
          id: _uuid.v4(),
          name: emergencyContactName.trim(),
          phone: emergencyContactPhone.trim(),
          relation: 'Primary SOS',
        ),
    ];

    final user = TouristUser(
      userId: userId,
      name: name.trim(),
      email: email.trim(),
      phoneNumber: phone.trim(),
      role: role,
      digitalId: issued.digitalId,
      nationality: nationality.trim().isEmpty ? 'Indian' : nationality.trim(),
      badgeNo: badgeNo?.trim(),
      blockchainIdHash: issued.block.blockHash,
      emergencyContacts: contacts,
    );

    if (NeonDbService.isConfigured) {
      try {
        await _db.execute(
          '''INSERT INTO tourist_users
             (user_id, name, email, phone_number, password_hash, role, digital_id, nationality, badge_no)
             VALUES (\$1::uuid, \$2, \$3, \$4, crypt(\$5, gen_salt('bf', 8)), \$6, \$7, \$8, \$9)
             ON CONFLICT (phone_number) DO UPDATE SET
               name = EXCLUDED.name,
               role = EXCLUDED.role,
               nationality = EXCLUDED.nationality''',
          params: [
            user.userId,
            user.name,
            user.email,
            user.phoneNumber,
            password,
            user.role.name,
            user.digitalId,
            user.nationality,
            user.badgeNo,
          ],
        );
        for (final c in contacts) {
          await _db.execute(
            '''INSERT INTO emergency_contacts (contact_id, user_id, name, phone, relation)
               VALUES (\$1::uuid, \$2::uuid, \$3, \$4, \$5)
               ON CONFLICT (contact_id) DO NOTHING''',
            params: [c.id, user.userId, c.name, c.phone, c.relation],
          );
        }
      } catch (e) {
        debugPrint('[AuthService] Neon register fallback: $e');
      }
    }

    await persistUser(user);
    return user;
  }

  Future<TouristUser?> login({
    required String phone,
    required String password,
  }) async {
    if (NeonDbService.isConfigured) {
      try {
        final row = await _db.queryOne(
          '''SELECT * FROM tourist_users
             WHERE phone_number = \$1 AND password_hash = crypt(\$2, password_hash)''',
          params: [phone.trim(), password],
        );
        if (row != null) {
          var user = TouristUser.fromJson(row);
          final contactRows = await _db.query(
            'SELECT contact_id AS id, name, phone, relation FROM emergency_contacts WHERE user_id = \$1::uuid',
            params: [user.userId],
          );
          if (contactRows.isNotEmpty) {
            user = user.copyWith(
              emergencyContacts:
                  contactRows.map(EmergencyContact.fromJson).toList(),
            );
          }
          await persistUser(user);
          return user;
        }
      } catch (e) {
        debugPrint('[AuthService] Neon login fallback: $e');
      }
    }

    final existing = await getStoredUser();
    if (existing != null && existing.phoneNumber == phone.trim()) {
      return existing;
    }
    return null;
  }

  Future<void> addEmergencyContactToDb(
    String userId,
    EmergencyContact contact,
  ) async {
    if (!NeonDbService.isConfigured) return;
    try {
      await _db.execute(
        '''INSERT INTO emergency_contacts (contact_id, user_id, name, phone, relation)
           VALUES (\$1::uuid, \$2::uuid, \$3, \$4, \$5)
           ON CONFLICT (contact_id) DO NOTHING''',
        params: [contact.id, userId, contact.name, contact.phone, contact.relation],
      );
    } catch (e) {
      debugPrint('[AuthService] addEmergencyContactToDb skipped: $e');
    }
  }

  Future<void> removeEmergencyContactFromDb(String contactId) async {
    if (!NeonDbService.isConfigured) return;
    try {
      await _db.execute(
        'DELETE FROM emergency_contacts WHERE contact_id = \$1::uuid',
        params: [contactId],
      );
    } catch (e) {
      debugPrint('[AuthService] removeEmergencyContactFromDb skipped: $e');
    }
  }
}
