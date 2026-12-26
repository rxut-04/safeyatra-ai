import 'package:latlong2/latlong.dart';

class Trip {
  final String tripId;
  final String userId;
  final String title;
  final DateTime startDate;
  final DateTime? endDate;
  final bool isActive;

  const Trip({
    required this.tripId,
    required this.userId,
    required this.title,
    required this.startDate,
    this.endDate,
    this.isActive = true,
  });

  Trip copyWith({DateTime? endDate, bool? isActive}) => Trip(
        tripId: tripId,
        userId: userId,
        title: title,
        startDate: startDate,
        endDate: endDate ?? this.endDate,
        isActive: isActive ?? this.isActive,
      );

  Map<String, dynamic> toJson() => {
        'tripId': tripId,
        'userId': userId,
        'title': title,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate?.toIso8601String(),
        'isActive': isActive,
      };
}

class LocationUpdate {
  final double latitude;
  final double longitude;
  final double speedMps;
  final DateTime timestamp;

  const LocationUpdate({
    required this.latitude,
    required this.longitude,
    this.speedMps = 0,
    required this.timestamp,
  });

  LatLng get latLng => LatLng(latitude, longitude);

  Map<String, dynamic> toJson() => {
        'latitude': latitude,
        'longitude': longitude,
        'speedMps': speedMps,
        'timestamp': timestamp.toIso8601String(),
      };
}
