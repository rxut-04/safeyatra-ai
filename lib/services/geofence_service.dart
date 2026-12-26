import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:latlong2/latlong.dart';
import 'package:uuid/uuid.dart';
import '../models/geofence_zone.dart';
import 'neon_db_service.dart';

/// GeoFenceService — Manages safe, restricted, and dangerous zones.
class GeoFenceService extends GetxService {
  static GeoFenceService get to => Get.find<GeoFenceService>();

  static const _storageKey = 'geofence_zones_v1';
  final _box = GetStorage();
  final _db = NeonDbService();
  final _uuid = const Uuid();

  final RxList<GeoFenceZone> zones = <GeoFenceZone>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadZones();
  }

  void _loadZones() {
    final raw = _box.read(_storageKey);
    if (raw is List && raw.isNotEmpty) {
      zones.assignAll(
        raw
            .map((e) => GeoFenceZone.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
      );
    } else {
      zones.assignAll(_defaultZones);
      _saveLocal();
    }
    syncFromNeon();
  }

  void _saveLocal() {
    _box.write(_storageKey, zones.map((z) => z.toJson()).toList());
  }

  Future<void> syncFromNeon() async {
    if (!NeonDbService.isConfigured) return;
    try {
      final rows = await _db.query(
        'SELECT * FROM geofence_zones WHERE is_active = TRUE ORDER BY risk_level DESC',
      );
      if (rows.isNotEmpty) {
        zones.assignAll(rows.map(GeoFenceZone.fromJson).toList());
        _saveLocal();
      }
    } catch (e) {
      debugPrint('[GeoFenceService] Neon sync skipped: $e');
    }
  }

  /// Returns all active zones currently containing [location].
  List<GeoFenceZone> checkLocation(LatLng location) {
    return zones.where((z) => z.isInside(location)).toList();
  }

  Future<void> addZone({
    required String name,
    required String description,
    required GeoZoneType zoneType,
    required int riskLevel,
    required double lat,
    required double lng,
    double radiusMeters = 350,
  }) async {
    final zone = GeoFenceZone(
      zoneId: _uuid.v4(),
      name: name,
      description: description,
      zoneType: zoneType,
      riskLevel: riskLevel,
      centerLat: lat,
      centerLng: lng,
      radiusMeters: radiusMeters,
      isActive: true,
    );
    zones.insert(0, zone);
    _saveLocal();

    if (NeonDbService.isConfigured) {
      try {
        await _db.execute(
          '''INSERT INTO geofence_zones
             (zone_id, name, zone_type, risk_level, center_lat, center_lng, radius_meters, is_active)
             VALUES (\$1::uuid, \$2, \$3, \$4, \$5, \$6, \$7, TRUE)''',
          params: [
            zone.zoneId,
            zone.name,
            zone.zoneType.name,
            zone.riskLevel,
            zone.centerLat,
            zone.centerLng,
            zone.radiusMeters,
          ],
        );
      } catch (e) {
        debugPrint('[GeoFenceService] Neon insert skipped: $e');
      }
    }
  }

  void toggleZone(String zoneId) {
    final idx = zones.indexWhere((z) => z.zoneId == zoneId);
    if (idx == -1) return;
    zones[idx] = zones[idx].copyWith(isActive: !zones[idx].isActive);
    _saveLocal();
  }

  static final List<GeoFenceZone> _defaultZones = [
    const GeoFenceZone(
      zoneId: 'zone-safe-ramkund',
      name: 'Ramkund Safe Tourist Hub',
      description: '24/7 Police Aid Post, CCTV & Medical Kiosk coverage',
      zoneType: GeoZoneType.safe,
      riskLevel: 1,
      centerLat: 19.9974,
      centerLng: 73.7898,
      radiusMeters: 420,
    ),
    const GeoFenceZone(
      zoneId: 'zone-restricted-forest',
      name: 'Anjaneri Steep Ridge Trail',
      description: 'Restricted after dusk — steep terrain & low signal',
      zoneType: GeoZoneType.restricted,
      riskLevel: 3,
      centerLat: 19.9225,
      centerLng: 73.5750,
      radiusMeters: 500,
    ),
    const GeoFenceZone(
      zoneId: 'zone-danger-river',
      name: 'Godavari Deep Floodplain Sector',
      description: 'Dangerous currents & unguarded embankment — stay clear',
      zoneType: GeoZoneType.danger,
      riskLevel: 5,
      centerLat: 20.0055,
      centerLng: 73.8020,
      radiusMeters: 350,
    ),
    const GeoFenceZone(
      zoneId: 'zone-safe-trimbak',
      name: 'Trimbakeshwar Heritage Safe Zone',
      description: 'Patrolled tourist corridor with emergency booth',
      zoneType: GeoZoneType.safe,
      riskLevel: 1,
      centerLat: 19.9322,
      centerLng: 73.5308,
      radiusMeters: 450,
    ),
  ];
}
