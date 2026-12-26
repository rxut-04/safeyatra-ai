import 'package:latlong2/latlong.dart';

enum GeoZoneType { safe, restricted, danger }

/// Maps to UML GeoFence class (Fig 8.4): zoneId, riskLevel, isInside(location).
class GeoFenceZone {
  final String zoneId;
  final String name;
  final String description;
  final GeoZoneType zoneType;
  final int riskLevel; // 1 (safe) to 5 (extreme danger)
  final double centerLat;
  final double centerLng;
  final double radiusMeters;
  final bool isActive;

  const GeoFenceZone({
    required this.zoneId,
    required this.name,
    required this.description,
    required this.zoneType,
    required this.riskLevel,
    required this.centerLat,
    required this.centerLng,
    required this.radiusMeters,
    this.isActive = true,
  });

  LatLng get center => LatLng(centerLat, centerLng);

  static const Distance _distance = Distance();

  /// Checks whether [location] falls inside this geofence radius.
  bool isInside(LatLng location) {
    if (!isActive) return false;
    final meters = _distance.as(LengthUnit.Meter, center, location);
    return meters <= radiusMeters;
  }

  double distanceMetersFrom(LatLng location) =>
      _distance.as(LengthUnit.Meter, center, location);

  GeoFenceZone copyWith({bool? isActive}) => GeoFenceZone(
        zoneId: zoneId,
        name: name,
        description: description,
        zoneType: zoneType,
        riskLevel: riskLevel,
        centerLat: centerLat,
        centerLng: centerLng,
        radiusMeters: radiusMeters,
        isActive: isActive ?? this.isActive,
      );

  factory GeoFenceZone.fromJson(Map<String, dynamic> json) {
    final typeStr = json['zone_type']?.toString() ??
        json['zoneType']?.toString() ??
        'safe';
    return GeoFenceZone(
      zoneId: json['zone_id']?.toString() ?? json['zoneId']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Zone',
      description: json['description']?.toString() ?? '',
      zoneType: GeoZoneType.values.firstWhere(
        (z) => z.name == typeStr,
        orElse: () => GeoZoneType.safe,
      ),
      riskLevel: (json['risk_level'] ?? json['riskLevel'] ?? 1) as int,
      centerLat:
          ((json['center_lat'] ?? json['centerLat']) as num).toDouble(),
      centerLng:
          ((json['center_lng'] ?? json['centerLng']) as num).toDouble(),
      radiusMeters:
          ((json['radius_meters'] ?? json['radiusMeters'] ?? 300) as num)
              .toDouble(),
      isActive: (json['is_active'] ?? json['isActive'] ?? true) as bool,
    );
  }

  Map<String, dynamic> toJson() => {
        'zoneId': zoneId,
        'name': name,
        'description': description,
        'zoneType': zoneType.name,
        'riskLevel': riskLevel,
        'centerLat': centerLat,
        'centerLng': centerLng,
        'radiusMeters': radiusMeters,
        'isActive': isActive,
      };
}
