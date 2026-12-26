enum EmergencySeverity { red, yellow, green }

enum IncidentStatus { open, dispatched, resolved }

/// Maps to UML Incident & Alert classes (Fig 8.4).
class Incident {
  final String incidentId;
  final String touristId;
  final String touristName;
  final String digitalId;
  final EmergencySeverity severity;
  final String category;
  final String description;
  final double latitude;
  final double longitude;
  final String? audioNotePath;
  final String? videoPath;
  final int riskScore;
  final IncidentStatus status;
  final String? assignedOfficerBadge;
  final String blockchainHash;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Incident({
    required this.incidentId,
    required this.touristId,
    required this.touristName,
    required this.digitalId,
    required this.severity,
    required this.category,
    required this.description,
    required this.latitude,
    required this.longitude,
    this.audioNotePath,
    this.videoPath,
    this.riskScore = 0,
    this.status = IncidentStatus.open,
    this.assignedOfficerBadge,
    required this.blockchainHash,
    required this.createdAt,
    required this.updatedAt,
  });

  Incident copyWith({
    IncidentStatus? status,
    String? assignedOfficerBadge,
    String? blockchainHash,
    DateTime? updatedAt,
  }) {
    return Incident(
      incidentId: incidentId,
      touristId: touristId,
      touristName: touristName,
      digitalId: digitalId,
      severity: severity,
      category: category,
      description: description,
      latitude: latitude,
      longitude: longitude,
      audioNotePath: audioNotePath,
      videoPath: videoPath,
      riskScore: riskScore,
      status: status ?? this.status,
      assignedOfficerBadge: assignedOfficerBadge ?? this.assignedOfficerBadge,
      blockchainHash: blockchainHash ?? this.blockchainHash,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory Incident.fromJson(Map<String, dynamic> json) {
    final sevStr = json['severity']?.toString() ?? 'yellow';
    final statusStr = json['status']?.toString() ?? 'open';
    return Incident(
      incidentId:
          json['incident_id']?.toString() ?? json['incidentId']?.toString() ?? '',
      touristId:
          json['user_id']?.toString() ?? json['touristId']?.toString() ?? '',
      touristName: json['tourist_name']?.toString() ??
          json['touristName']?.toString() ??
          'Tourist',
      digitalId:
          json['digital_id']?.toString() ?? json['digitalId']?.toString() ?? '',
      severity: EmergencySeverity.values.firstWhere(
        (s) => s.name == sevStr,
        orElse: () => EmergencySeverity.yellow,
      ),
      category: json['category']?.toString() ?? 'General',
      description: json['description']?.toString() ?? '',
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      audioNotePath:
          json['audio_note_path']?.toString() ?? json['audioNotePath']?.toString(),
      videoPath: json['video_path']?.toString() ?? json['videoPath']?.toString(),
      riskScore: (json['risk_score'] ?? json['riskScore'] ?? 0) as int,
      status: IncidentStatus.values.firstWhere(
        (s) => s.name == statusStr,
        orElse: () => IncidentStatus.open,
      ),
      assignedOfficerBadge: json['assigned_officer_badge']?.toString() ??
          json['assignedOfficerBadge']?.toString(),
      blockchainHash: json['blockchain_hash']?.toString() ??
          json['blockchainHash']?.toString() ??
          '',
      createdAt: DateTime.tryParse(
            json['created_at']?.toString() ?? json['createdAt']?.toString() ?? '',
          ) ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(
            json['updated_at']?.toString() ?? json['updatedAt']?.toString() ?? '',
          ) ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'incidentId': incidentId,
        'touristId': touristId,
        'touristName': touristName,
        'digitalId': digitalId,
        'severity': severity.name,
        'category': category,
        'description': description,
        'latitude': latitude,
        'longitude': longitude,
        'audioNotePath': audioNotePath,
        'videoPath': videoPath,
        'riskScore': riskScore,
        'status': status.name,
        'assignedOfficerBadge': assignedOfficerBadge,
        'blockchainHash': blockchainHash,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };
}
