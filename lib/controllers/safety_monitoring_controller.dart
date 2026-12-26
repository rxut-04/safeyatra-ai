import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:latlong2/latlong.dart';
import 'package:uuid/uuid.dart';
import '../config/constants.dart';
import '../models/blockchain_record.dart';
import '../models/geofence_zone.dart';
import '../models/incident_model.dart';
import '../models/trip_model.dart';
import '../services/ai_risk_engine.dart';
import '../services/blockchain_service.dart';
import '../services/geofence_service.dart';
import '../services/neon_db_service.dart';
import 'auth_controller.dart';

class SafetyMonitoringController extends GetxController {
  static SafetyMonitoringController get to =>
      Get.find<SafetyMonitoringController>();

  static const _incidentsKey = 'safety_incidents_v1';

  final _box = GetStorage();
  final _db = NeonDbService();
  final _uuid = const Uuid();
  final _riskEngine = AIRiskEngine();

  final Rx<Trip?> activeTrip = Rx<Trip?>(null);
  final Rx<LatLng> currentLocation = const LatLng(
    AppConstants.defaultMapLat,
    AppConstants.defaultMapLng,
  ).obs;
  final RxList<LocationUpdate> trajectory = <LocationUpdate>[].obs;
  final RxList<GeoFenceZone> currentZones = <GeoFenceZone>[].obs;
  final Rx<EmergencySeverity> touristStatus = EmergencySeverity.green.obs;
  final Rx<RiskAssessment> riskAssessment = const RiskAssessment(
    score: 8,
    level: 'Low',
    anomalyDetected: false,
    reasons: ['Normal movement pattern inside safe corridor'],
  ).obs;
  final RxList<Incident> incidents = <Incident>[].obs;
  final RxString activeGeoFenceWarning = ''.obs;

  Timer? _loopTimer;

  @override
  void onInit() {
    super.onInit();
    _loadIncidents();
    _evaluateAt(currentLocation.value, speedMps: 1.2);
  }

  @override
  void onClose() {
    _loopTimer?.cancel();
    super.onClose();
  }

  void _loadIncidents() {
    final raw = _box.read(_incidentsKey);
    if (raw is List) {
      incidents.assignAll(
        raw.map((e) => Incident.fromJson(Map<String, dynamic>.from(e))).toList(),
      );
    }
    _syncIncidentsFromNeon();
  }

  void _saveIncidents() {
    _box.write(_incidentsKey, incidents.map((i) => i.toJson()).toList());
  }

  Future<void> _syncIncidentsFromNeon() async {
    if (!NeonDbService.isConfigured) return;
    try {
      final rows = await _db.query(
        'SELECT * FROM incidents ORDER BY created_at DESC LIMIT 50',
      );
      if (rows.isNotEmpty) {
        incidents.assignAll(rows.map(Incident.fromJson).toList());
        _saveIncidents();
      }
    } catch (e) {
      debugPrint('[SafetyMonitoring] Neon sync skipped: $e');
    }
  }

  /// Phase 1: Start Trip & Periodic Monitoring Loop (Fig 8.2 / Fig 8.3)
  Future<void> startTrip({String title = 'Sahyadri Heritage Trip'}) async {
    final user = AuthController.to.currentUser.value;
    final trip = Trip(
      tripId: _uuid.v4(),
      userId: user?.userId ?? '',
      title: title,
      startDate: DateTime.now(),
      isActive: true,
    );
    activeTrip.value = trip;
    if (NeonDbService.isConfigured && user != null) {
      try {
        await _db.execute(
          '''INSERT INTO trips (trip_id, user_id, title, status)
             VALUES (\$1::uuid, \$2::uuid, \$3, 'active')
             ON CONFLICT (trip_id) DO NOTHING''',
          params: [trip.tripId, user.userId, trip.title],
        );
      } catch (e) {
        debugPrint('[SafetyMonitoring] Trip insert skipped: $e');
      }
    }
    _loopTimer?.cancel();
    await _pollRealGps();
    _loopTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => _pollRealGps(),
    );
  }

  void endTrip() {
    _loopTimer?.cancel();
    final trip = activeTrip.value;
    if (trip != null) {
      activeTrip.value = trip.copyWith(
        endDate: DateTime.now(),
        isActive: false,
      );
      if (NeonDbService.isConfigured) {
        _db.execute(
          "UPDATE trips SET status = 'completed', end_date = NOW() WHERE trip_id = \$1::uuid",
          params: [trip.tripId],
        ).catchError((_) {});
      }
    }
  }

  Future<void> _pollRealGps() async {
    try {
      final perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.always ||
          perm == LocationPermission.whileInUse) {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.medium,
            timeLimit: Duration(seconds: 6),
          ),
        );
        _evaluateAt(
          LatLng(pos.latitude, pos.longitude),
          speedMps: pos.speed,
        );
        return;
      }
    } catch (_) {}
    _evaluateAt(currentLocation.value, speedMps: 0.8);
  }

  void _evaluateAt(LatLng point, {double speedMps = 1.0}) {
    currentLocation.value = point;
    trajectory.add(
      LocationUpdate(
        latitude: point.latitude,
        longitude: point.longitude,
        speedMps: speedMps,
        timestamp: DateTime.now(),
      ),
    );
    if (trajectory.length > 20) trajectory.removeAt(0);

    final matched = GeoFenceService.to.checkLocation(point);
    currentZones.assignAll(matched);

    final dangerOrRestricted = matched
        .where((z) => z.zoneType != GeoZoneType.safe)
        .toList();
    if (dangerOrRestricted.isNotEmpty) {
      final z = dangerOrRestricted.first;
      activeGeoFenceWarning.value =
          '${z.zoneType == GeoZoneType.danger ? 'DANGER ZONE' : 'RESTRICTED ZONE'}: ${z.name}';
    } else {
      activeGeoFenceWarning.value = '';
    }

    riskAssessment.value = _riskEngine.evaluate(
      recentUpdates: trajectory,
      breachedZones: matched,
      currentStatus: touristStatus.value,
    );

    _riskEngine
        .evaluateAsync(
      recentUpdates: List.of(trajectory),
      breachedZones: matched,
      currentStatus: touristStatus.value,
    )
        .then((remote) {
      riskAssessment.value = remote;
      final trip = activeTrip.value;
      final user = AuthController.to.currentUser.value;
      if (NeonDbService.isConfigured &&
          trip != null &&
          trip.isActive &&
          user != null) {
        _db.execute(
          '''INSERT INTO location_updates
             (trip_id, user_id, latitude, longitude, speed_mps, risk_score)
             VALUES (\$1::uuid, \$2::uuid, \$3, \$4, \$5, \$6)''',
          params: [
            trip.tripId,
            user.userId,
            point.latitude,
            point.longitude,
            speedMps,
            remote.score,
          ],
        ).catchError((_) {});
      }
    });
  }

  /// Demo helper: jump GPS into the Danger Zone to showcase Geofence + AI Risk Alert.
  void simulateDangerZoneBreach() {
    touristStatus.value = EmergencySeverity.yellow;
    _evaluateAt(const LatLng(20.0055, 73.8020), speedMps: 31.0);
  }

  /// Demo helper: mark Green Safe / Resting (suppresses idle anomaly).
  Future<Incident> markSafeResting({String note = 'Resting at safe hotel'}) async {
    touristStatus.value = EmergencySeverity.green;
    _evaluateAt(const LatLng(19.9974, 73.7898), speedMps: 0);
    return submitIncident(
      severity: EmergencySeverity.green,
      category: 'Safe / Resting',
      description: note,
    );
  }

  /// Phase 2: Create Incident + Log Hash to Blockchain + Persist to Neon.
  Future<Incident> submitIncident({
    required EmergencySeverity severity,
    required String category,
    required String description,
    String? audioNotePath,
    String? videoPath,
  }) async {
    touristStatus.value = severity;
    final user = AuthController.to.currentUser.value;
    final incidentId = _uuid.v4();
    final loc = currentLocation.value;
    final now = DateTime.now();

    final block = await BlockchainService.to.storeHash(
      recordType: BlockchainRecordType.incidentCreate,
      entityId: incidentId,
      summary:
          '${severity.name.toUpperCase()} Alert: $category (${user?.digitalId ?? 'GUEST'})',
      payload: {
        'incidentId': incidentId,
        'digitalId': user?.digitalId ?? 'GUEST',
        'severity': severity.name,
        'category': category,
        'lat': loc.latitude,
        'lng': loc.longitude,
        'riskScore': riskAssessment.value.score,
      },
    );

    final incident = Incident(
      incidentId: incidentId,
      touristId: user?.userId ?? 'guest',
      touristName: user?.name ?? 'Tourist',
      digitalId: user?.digitalId ?? 'DID-GUEST',
      severity: severity,
      category: category,
      description: description,
      latitude: loc.latitude,
      longitude: loc.longitude,
      audioNotePath: audioNotePath,
      videoPath: videoPath,
      riskScore: riskAssessment.value.score,
      status: severity == EmergencySeverity.green
          ? IncidentStatus.resolved
          : IncidentStatus.open,
      blockchainHash: block.blockHash,
      createdAt: now,
      updatedAt: now,
    );

    incidents.insert(0, incident);
    _saveIncidents();

    if (NeonDbService.isConfigured) {
      try {
        await _db.execute(
          '''INSERT INTO incidents
             (incident_id, tourist_name, digital_id, severity, category, description,
              latitude, longitude, audio_note_path, video_path, risk_score, status, blockchain_hash)
             VALUES (\$1::uuid, \$2, \$3, \$4, \$5, \$6, \$7, \$8, \$9, \$10, \$11, \$12, \$13)''',
          params: [
            incident.incidentId,
            incident.touristName,
            incident.digitalId,
            incident.severity.name,
            incident.category,
            incident.description,
            incident.latitude,
            incident.longitude,
            incident.audioNotePath,
            incident.videoPath,
            incident.riskScore,
            incident.status.name,
            incident.blockchainHash,
          ],
        );
      } catch (e) {
        debugPrint('[SafetyMonitoring] Neon incident insert skipped: $e');
      }
    }

    return incident;
  }

  Future<void> updateIncidentStatus({
    required String incidentId,
    required IncidentStatus newStatus,
    String? officerBadge,
  }) async {
    final idx = incidents.indexWhere((i) => i.incidentId == incidentId);
    if (idx == -1) return;

    final recordType = newStatus == IncidentStatus.resolved
        ? BlockchainRecordType.incidentClose
        : BlockchainRecordType.incidentUpdate;

    final block = await BlockchainService.to.storeHash(
      recordType: recordType,
      entityId: incidentId,
      summary: 'Incident ${newStatus.name} by ${officerBadge ?? 'Control Room'}',
      payload: {
        'incidentId': incidentId,
        'status': newStatus.name,
        'officerBadge': officerBadge,
      },
    );

    incidents[idx] = incidents[idx].copyWith(
      status: newStatus,
      assignedOfficerBadge: officerBadge ?? incidents[idx].assignedOfficerBadge,
      blockchainHash: block.blockHash,
      updatedAt: DateTime.now(),
    );
    _saveIncidents();

    if (NeonDbService.isConfigured) {
      try {
        await _db.execute(
          '''UPDATE incidents
             SET status = \$1, assigned_officer_badge = \$2, blockchain_hash = \$3, updated_at = NOW()
             WHERE incident_id = \$4::uuid''',
          params: [
            newStatus.name,
            officerBadge,
            block.blockHash,
            incidentId,
          ],
        );
      } catch (e) {
        debugPrint('[SafetyMonitoring] Neon update skipped: $e');
      }
    }
  }
}
