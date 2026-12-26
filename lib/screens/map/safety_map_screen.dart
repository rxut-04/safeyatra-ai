import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_cancellable_tile_provider/flutter_map_cancellable_tile_provider.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/api_constants.dart';
import '../../config/colors.dart';
import '../../config/responsive.dart';
import '../../controllers/safety_monitoring_controller.dart';
import '../../models/geofence_zone.dart';
import '../../services/geocoding_service.dart';
import '../../services/geofence_service.dart';
import '../../services/routing_service.dart';
import '../../widgets/glass_card.dart';

class SafetyMapScreen extends StatefulWidget {
  const SafetyMapScreen({super.key});

  @override
  State<SafetyMapScreen> createState() => _SafetyMapScreenState();
}

class _SafetyMapScreenState extends State<SafetyMapScreen> {
  final _mapCtrl = MapController();
  final _searchCtrl = TextEditingController();

  List<GeoPlace> _searchResults = [];
  RouteResult? _safeRoute;
  bool _routing = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _search(String q) async {
    if (q.trim().length < 3) {
      setState(() => _searchResults = []);
      return;
    }
    final res = await GeocodingService.searchAddress(q);
    if (mounted) setState(() => _searchResults = res);
  }

  Future<void> _routeToNearestSafeZone() async {
    final safety = SafetyMonitoringController.to;
    final current = safety.currentLocation.value;
    final safeZones = GeoFenceService.to.zones
        .where((z) => z.zoneType == GeoZoneType.safe && z.isActive)
        .toList();
    if (safeZones.isEmpty) return;

    safeZones.sort(
      (a, b) => a
          .distanceMetersFrom(current)
          .compareTo(b.distanceMetersFrom(current)),
    );
    final nearest = safeZones.first;

    setState(() => _routing = true);
    final result = await RoutingService.getRoute(
      origin: current,
      destination: nearest.center,
      mode: 'walk',
    );
    if (mounted) {
      setState(() {
        _routing = false;
        _safeRoute = result ??
            RouteResult(
              polyline: [current, nearest.center],
              distanceMeters: nearest.distanceMetersFrom(current),
              durationSeconds:
                  (nearest.distanceMetersFrom(current) / 1.2).round(),
              steps: ['Head toward ${nearest.name}'],
            );
      });
      _mapCtrl.move(nearest.center, 14.5);
    }
  }

  @override
  Widget build(BuildContext context) {
    final safety = SafetyMonitoringController.to;
    final geo = GeoFenceService.to;
    final r = context.r;

    return Obx(() {
      final pos = safety.currentLocation.value;
      final zones = geo.zones;

      return Stack(
        children: [
          FlutterMap(
            mapController: _mapCtrl,
            options: MapOptions(
              initialCenter: pos,
              initialZoom: 13.8,
              minZoom: 5,
              maxZoom: 19,
            ),
            children: [
              TileLayer(
                urlTemplate: ApiConstants.geoapifyTileUrl
                    .replaceAll('{apiKey}', ApiConstants.geoapifyApiKey),
                tileProvider: CancellableNetworkTileProvider(),
                userAgentPackageName: 'com.safeyatra.app',
              ),
              CircleLayer(
                circles: zones.where((z) => z.isActive).map((z) {
                  final color = z.zoneType == GeoZoneType.danger
                      ? AppColors.redAlert
                      : z.zoneType == GeoZoneType.restricted
                          ? AppColors.yellowAlert
                          : AppColors.greenSafe;
                  return CircleMarker(
                    point: z.center,
                    radius: z.radiusMeters,
                    useRadiusInMeter: true,
                    color: color.withValues(alpha: 0.22),
                    borderColor: color,
                    borderStrokeWidth: 2,
                  );
                }).toList(),
              ),
              if (_safeRoute != null)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: _safeRoute!.polyline,
                      color: AppColors.orange,
                      strokeWidth: 5,
                    ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: pos,
                    width: 44,
                    height: 44,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.trueBlack,
                        shape: BoxShape.circle,
                        border:
                            Border.all(color: AppColors.trueWhite, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.3),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.person_pin_circle_rounded,
                        color: AppColors.orange,
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Search Bar + Results
          Positioned(
            top: 12,
            left: 14,
            right: 14,
            child: Column(
              children: [
                GlassCard(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: _search,
                    decoration: InputDecoration(
                      hintText: 'Search tourist spots or safe zones...',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() => _searchResults = []);
                              },
                            )
                          : null,
                    ),
                  ),
                ),
                if (_searchResults.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 6),
                    decoration: BoxDecoration(
                      color: AppColors.trueWhite,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: _searchResults.take(4).map((p) {
                        return ListTile(
                          dense: true,
                          leading: const Icon(Icons.place_outlined,
                              color: AppColors.orange),
                          title: Text(p.name, maxLines: 1),
                          subtitle: Text(p.address, maxLines: 1),
                          onTap: () {
                            _mapCtrl.move(p.location, 15);
                            setState(() => _searchResults = []);
                          },
                        );
                      }).toList(),
                    ),
                  ),
              ],
            ),
          ),

          // Bottom Legend + Route to Safe Zone Card
          Positioned(
            left: 14,
            right: 14,
            bottom: r.hp(R.bottomScrollPadHp) - 10,
            child: GlassCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const _LegendDot(
                          color: AppColors.greenSafe, label: 'Safe'),
                      const _LegendDot(
                          color: AppColors.yellowAlert, label: 'Restricted'),
                      const _LegendDot(
                          color: AppColors.redAlert, label: 'Danger'),
                      if (_safeRoute != null)
                        Text(
                          '${_safeRoute!.formattedDistance} · ${_safeRoute!.formattedDuration}',
                          style: GoogleFonts.inter(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.orange,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _routing ? null : _routeToNearestSafeZone,
                          icon: const Icon(Icons.directions_walk_rounded,
                              size: 18),
                          label: Text(
                            _routing
                                ? 'Routing...'
                                : 'Route to Nearest Safe Zone',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        onPressed: () => _mapCtrl.move(pos, 14.5),
                        icon: const Icon(Icons.my_location_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    });
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: AppColors.trueBlack,
          ),
        ),
      ],
    );
  }
}
