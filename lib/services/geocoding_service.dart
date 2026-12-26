import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import '../config/api_constants.dart';

class GeoPlace {
  final String name;
  final String address;
  final LatLng location;

  const GeoPlace({
    required this.name,
    required this.address,
    required this.location,
  });
}

class GeocodingService {
  static Future<List<GeoPlace>> searchAddress(String query) async {
    if (query.trim().isEmpty) return [];
    try {
      final uri = Uri.parse(
        '${ApiConstants.geoapifyGeocodingUrl}'
        '?text=${Uri.encodeQueryComponent(query)}'
        '&limit=6&apiKey=${ApiConstants.geoapifyApiKey}',
      );
      final res = await http.get(uri).timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return [];
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final features = data['features'] as List? ?? [];
      return features.map((f) {
        final p = f['properties'] as Map<String, dynamic>;
        final c = f['geometry']['coordinates'] as List;
        return GeoPlace(
          name: p['name']?.toString() ?? p['city']?.toString() ?? 'Location',
          address: p['formatted']?.toString() ?? '',
          location: LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()),
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }
}
