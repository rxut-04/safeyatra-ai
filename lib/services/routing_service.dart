import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import '../config/api_constants.dart';

class RouteResult {
  final List<LatLng> polyline;
  final double distanceMeters;
  final int durationSeconds;
  final List<String> steps;

  const RouteResult({
    required this.polyline,
    required this.distanceMeters,
    required this.durationSeconds,
    required this.steps,
  });

  String get formattedDistance => distanceMeters >= 1000
      ? '${(distanceMeters / 1000).toStringAsFixed(1)} km'
      : '${distanceMeters.round()} m';

  String get formattedDuration {
    final mins = (durationSeconds / 60).ceil();
    return mins >= 60 ? '${mins ~/ 60}h ${mins % 60}m' : '$mins min';
  }
}

class RoutingService {
  static Future<RouteResult?> getRoute({
    required LatLng origin,
    required LatLng destination,
    String mode = 'walk',
  }) async {
    try {
      final uri = Uri.parse(
        '${ApiConstants.geoapifyRoutingUrl}'
        '?waypoints=${origin.latitude},${origin.longitude}|${destination.latitude},${destination.longitude}'
        '&mode=$mode&apiKey=${ApiConstants.geoapifyApiKey}',
      );
      final res = await http.get(uri).timeout(const Duration(seconds: 12));
      if (res.statusCode != 200) return null;

      final body = jsonDecode(res.body) as Map<String, dynamic>;
      final features = body['features'] as List?;
      if (features == null || features.isEmpty) return null;

      final feat = features.first as Map<String, dynamic>;
      final props = feat['properties'] as Map<String, dynamic>;
      final coords =
          (feat['geometry']['coordinates'] as List).first as List;

      final points = coords
          .map((c) => LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()))
          .toList();

      final steps = <String>[];
      final legs = props['legs'] as List?;
      if (legs != null) {
        for (final leg in legs) {
          for (final step in (leg['steps'] as List? ?? [])) {
            final text = step['instruction']?['text']?.toString();
            if (text != null && text.isNotEmpty) steps.add(text);
          }
        }
      }

      return RouteResult(
        polyline: points,
        distanceMeters: (props['distance'] as num?)?.toDouble() ?? 0,
        durationSeconds: (props['time'] as num?)?.toInt() ?? 0,
        steps: steps,
      );
    } catch (_) {
      return null;
    }
  }
}
