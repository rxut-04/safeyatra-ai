import 'package:get/get.dart';
import '../models/geofence_zone.dart';
import '../models/incident_model.dart';
import '../services/geofence_service.dart';
import 'auth_controller.dart';
import 'safety_monitoring_controller.dart';

/// Powers the Police Officer & Admin Control Room Dashboard (Fig 8.1 / 8.4).
class ControlRoomController extends GetxController {
  static ControlRoomController get to => Get.find<ControlRoomController>();

  SafetyMonitoringController get _safety => SafetyMonitoringController.to;

  List<Incident> get redIncidents => _safety.incidents
      .where((i) =>
          i.severity == EmergencySeverity.red &&
          i.status != IncidentStatus.resolved)
      .toList();

  List<Incident> get yellowIncidents => _safety.incidents
      .where((i) =>
          i.severity == EmergencySeverity.yellow &&
          i.status != IncidentStatus.resolved)
      .toList();

  List<Incident> get allIncidents => _safety.incidents;

  Future<void> acceptAndDispatch(String incidentId) async {
    final badge =
        AuthController.to.currentUser.value?.badgeNo ?? 'MH-POL-407';
    await _safety.updateIncidentStatus(
      incidentId: incidentId,
      newStatus: IncidentStatus.dispatched,
      officerBadge: badge,
    );
  }

  Future<void> resolveIncident(String incidentId) async {
    final badge =
        AuthController.to.currentUser.value?.badgeNo ?? 'MH-POL-407';
    await _safety.updateIncidentStatus(
      incidentId: incidentId,
      newStatus: IncidentStatus.resolved,
      officerBadge: badge,
    );
  }

  Future<void> createZone({
    required String name,
    required String description,
    required GeoZoneType type,
    required int riskLevel,
    required double lat,
    required double lng,
    double radiusMeters = 350,
  }) async {
    await GeoFenceService.to.addZone(
      name: name,
      description: description,
      zoneType: type,
      riskLevel: riskLevel,
      lat: lat,
      lng: lng,
      radiusMeters: radiusMeters,
    );
  }
}
