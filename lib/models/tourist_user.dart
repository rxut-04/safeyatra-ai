class EmergencyContact {
  final String id;
  final String name;
  final String phone;
  final String relation;

  const EmergencyContact({
    required this.id,
    required this.name,
    required this.phone,
    this.relation = 'Family',
  });

  factory EmergencyContact.fromJson(Map<String, dynamic> json) =>
      EmergencyContact(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        phone: json['phone']?.toString() ?? '',
        relation: json['relation']?.toString() ?? 'Family',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'relation': relation,
      };
}

enum UserRole { tourist, police, admin }

/// Maps to UML User / Tourist / PoliceOfficer / Admin hierarchy (Fig 8.4).
class TouristUser {
  final String userId;
  final String name;
  final String email;
  final String phoneNumber;
  final UserRole role;
  final String digitalId;
  final String nationality;
  final String? badgeNo;
  final String? blockchainIdHash;
  final List<EmergencyContact> emergencyContacts;

  const TouristUser({
    required this.userId,
    required this.name,
    required this.email,
    required this.phoneNumber,
    this.role = UserRole.tourist,
    required this.digitalId,
    this.nationality = 'Indian',
    this.badgeNo,
    this.blockchainIdHash,
    this.emergencyContacts = const [],
  });

  bool get isPolice => role == UserRole.police;
  bool get isAdmin => role == UserRole.admin;
  bool get isControlRoom => isPolice || isAdmin;

  TouristUser copyWith({
    String? name,
    String? email,
    UserRole? role,
    String? digitalId,
    String? nationality,
    String? badgeNo,
    String? blockchainIdHash,
    List<EmergencyContact>? emergencyContacts,
  }) {
    return TouristUser(
      userId: userId,
      name: name ?? this.name,
      email: email ?? this.email,
      phoneNumber: phoneNumber,
      role: role ?? this.role,
      digitalId: digitalId ?? this.digitalId,
      nationality: nationality ?? this.nationality,
      badgeNo: badgeNo ?? this.badgeNo,
      blockchainIdHash: blockchainIdHash ?? this.blockchainIdHash,
      emergencyContacts: emergencyContacts ?? this.emergencyContacts,
    );
  }

  factory TouristUser.fromJson(Map<String, dynamic> json) {
    final roleStr = json['role']?.toString() ?? 'tourist';
    final role = UserRole.values.firstWhere(
      (r) => r.name == roleStr,
      orElse: () => UserRole.tourist,
    );
    final contactsRaw = json['emergencyContacts'];
    final contacts = contactsRaw is List
        ? contactsRaw
            .map((e) => EmergencyContact.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <EmergencyContact>[];

    return TouristUser(
      userId: json['userId']?.toString() ?? json['user_id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Tourist',
      email: json['email']?.toString() ?? '',
      phoneNumber:
          json['phoneNumber']?.toString() ?? json['phone_number']?.toString() ?? '',
      role: role,
      digitalId:
          json['digitalId']?.toString() ?? json['digital_id']?.toString() ?? '',
      nationality: json['nationality']?.toString() ?? 'Indian',
      badgeNo: json['badgeNo']?.toString() ?? json['badge_no']?.toString(),
      blockchainIdHash: json['blockchainIdHash']?.toString(),
      emergencyContacts: contacts,
    );
  }

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'name': name,
        'email': email,
        'phoneNumber': phoneNumber,
        'role': role.name,
        'digitalId': digitalId,
        'nationality': nationality,
        'badgeNo': badgeNo,
        'blockchainIdHash': blockchainIdHash,
        'emergencyContacts': emergencyContacts.map((e) => e.toJson()).toList(),
      };
}
