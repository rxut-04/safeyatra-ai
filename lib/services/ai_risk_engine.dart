import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import '../config/constants.dart';
import '../models/geofence_zone.dart';
import '../models/incident_model.dart';
import '../models/trip_model.dart';

class RiskAssessment {
  final int score; // 0..100
  final String level; // Low, Moderate, High, Critical
  final bool anomalyDetected;
  final List<String> reasons;
  final String modelSource;

  const RiskAssessment({
    required this.score,
    required this.level,
    required this.anomalyDetected,
    required this.reasons,
    this.modelSource = 'on_device_engine',
  });
}

/// AIRiskEngine — Maps to UML AIRiskEngine (Fig 8.4):
/// Calls the Python FastAPI ML service (IsolationForest + RandomForest)
/// when ML_API_URL is reachable, with seamless on-device fallback.
class AIRiskEngine {
  static const Distance _distance = Distance();

  Future<RiskAssessment> evaluateAsync({
    required List<LocationUpdate> recentUpdates,
    required List<GeoFenceZone> breachedZones,
    required EmergencySeverity currentStatus,
    DateTime? now,
  }) async {
    final local = evaluate(
      recentUpdates: recentUpdates,
      breachedZones: breachedZones,
      currentStatus: currentStatus,
      now: now,
    );

    if (AppConstants.mlApiUrl.isEmpty) return local;

    try {
      final latest = recentUpdates.isNotEmpty ? recentUpdates.last : null;
      final first = recentUpdates.isNotEmpty ? recentUpdates.first : null;
      final spanMeters = (first != null && latest != null)
          ? _distance.as(LengthUnit.Meter, first.latLng, latest.latLng)
          : 20.0;
      final idleSeconds = (first != null && latest != null && spanMeters < 6.0)
          ? latest.timestamp.difference(first.timestamp).inSeconds.abs().toDouble()
          : 0.0;
      final maxZoneRisk = breachedZones.isEmpty
          ? 1
          : breachedZones.map((z) => z.riskLevel).reduce((a, b) => a > b ? a : b);
      final hour = (now ?? DateTime.now()).hour;

      final res = await http
          .post(
            Uri.parse('${AppConstants.mlApiUrl}/predict-risk'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'speed_mps': latest?.speedMps ?? 1.0,
              'idle_seconds': idleSeconds,
              'distance_span_m': spanMeters,
              'zone_risk_level': maxZoneRisk,
              'is_night': (hour >= 22 || hour < 5) ? 1 : 0,
              'is_resting_green': currentStatus == EmergencySeverity.green ? 1 : 0,
            }),
          )
          .timeout(const Duration(seconds: 4));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        return RiskAssessment(
          score: (data['score'] as num).toInt(),
          level: data['level']?.toString() ?? local.level,
          anomalyDetected: data['anomaly_detected'] == true,
          reasons: (data['reasons'] as List?)
                  ?.map((e) => e.toString())
                  .toList() ??
              local.reasons,
          modelSource:
              data['model_source']?.toString() ?? 'sklearn_isolation_forest',
        );
      }
    } catch (_) {}

    return local;
  }

  /// On-device deterministic/statistical risk scoring fallback.
  RiskAssessment evaluate({
    required List<LocationUpdate> recentUpdates,
    required List<GeoFenceZone> breachedZones,
    required EmergencySeverity currentStatus,
    DateTime? now,
  }) {
    int score = 8;
    final reasons = <String>[];

    for (final z in breachedZones) {
      if (z.zoneType == GeoZoneType.danger) {
        score += 48;
        reasons.add('Entered Danger Zone: ${z.name}');
      } else if (z.zoneType == GeoZoneType.restricted) {
        score += 32;
        reasons.add('Entered Restricted Zone: ${z.name}');
      }
    }

    if (recentUpdates.length >= 3) {
      final latest = recentUpdates.last;
      final first = recentUpdates.first;
      final spanMeters =
          _distance.as(LengthUnit.Meter, first.latLng, latest.latLng);
      final elapsedSec =
          latest.timestamp.difference(first.timestamp).inSeconds.abs();

      if (elapsedSec >= 90 && spanMeters < 6.0) {
        if (currentStatus == EmergencySeverity.green) {
          reasons.add('Stationary — suppressed (Safe/Resting status active)');
        } else {
          score += 26;
          reasons.add('Abnormal stationary / idle duration detected');
        }
      }

      if (latest.speedMps > 28) {
        score += 22;
        reasons.add(
          'Sudden high-speed anomaly (${(latest.speedMps * 3.6).round()} km/h)',
        );
      }
    }

    final hour = (now ?? DateTime.now()).hour;
    final inSafeZone =
        breachedZones.any((z) => z.zoneType == GeoZoneType.safe);
    if ((hour >= 22 || hour < 5) && !inSafeZone) {
      score += 12;
      reasons.add('Late-hour travel outside marked safe zones');
    }

    final clamped = score.clamp(0, 100);
    final level = clamped >= 75
        ? 'Critical'
        : clamped >= 50
            ? 'High'
            : clamped >= 25
                ? 'Moderate'
                : 'Low';

    if (reasons.isEmpty) {
      reasons.add('Normal movement pattern inside safe corridor');
    }

    return RiskAssessment(
      score: clamped,
      level: level,
      anomalyDetected: clamped >= 65,
      reasons: reasons,
    );
  }
}
