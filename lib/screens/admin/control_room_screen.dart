import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/colors.dart';
import '../../config/constants.dart';
import '../../controllers/control_room_controller.dart';
import '../../controllers/safety_monitoring_controller.dart';
import '../../models/geofence_zone.dart';
import '../../models/incident_model.dart';
import '../../services/blockchain_service.dart';
import '../../services/geofence_service.dart';
import '../../widgets/app_bar.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/grid_background.dart';

class ControlRoomScreen extends StatelessWidget {
  const ControlRoomScreen({super.key});

  void _showAddZoneDialog(BuildContext context, ControlRoomController ctrl) {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    GeoZoneType type = GeoZoneType.danger;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('ADD GEO-FENCE ZONE'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Zone Name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: descCtrl,
                decoration:
                    const InputDecoration(labelText: 'Advisory / Reason'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<GeoZoneType>(
                initialValue: type,
                items: GeoZoneType.values
                    .map((z) => DropdownMenuItem(
                          value: z,
                          child: Text(z.name.toUpperCase()),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setDialogState(() => type = v);
                },
                decoration: const InputDecoration(labelText: 'Classification'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('CANCEL'),
            ),
            FilledButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty) return;
                await ctrl.createZone(
                  name: nameCtrl.text.trim(),
                  description: descCtrl.text.trim().isEmpty
                      ? 'Authority-marked zone'
                      : descCtrl.text.trim(),
                  type: type,
                  riskLevel: type == GeoZoneType.danger
                      ? 5
                      : type == GeoZoneType.restricted
                          ? 3
                          : 1,
                  lat: AppConstants.defaultMapLat + 0.004,
                  lng: AppConstants.defaultMapLng - 0.004,
                );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('CREATE'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<ControlRoomController>();
    final safety = SafetyMonitoringController.to;
    final geo = GeoFenceService.to;
    final chain = BlockchainService.to;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: const TouristAppBar(
          title: 'CONTROL ROOM',
          subtitle: 'POLICE DISPATCH · ADMIN ZONES',
          isLive: true,
        ),
        body: Stack(
          children: [
            const GridBackground(),
            Obx(() {
              final incidents = safety.incidents;
              final zones = geo.zones;

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
                    child: Row(
                      children: [
                        _KpiBox(
                          label: 'RED CRIT',
                          value: '${ctrl.redIncidents.length}',
                          color: AppColors.redAlert,
                        ),
                        const SizedBox(width: 8),
                        _KpiBox(
                          label: 'YELLOW',
                          value: '${ctrl.yellowIncidents.length}',
                          color: AppColors.yellowAlertDark,
                        ),
                        const SizedBox(width: 8),
                        _KpiBox(
                          label: 'BLOCKS',
                          value: '${chain.blocks.length}',
                          color: AppColors.orange,
                        ),
                      ],
                    ),
                  ),
                  const TabBar(
                    tabs: [
                      Tab(text: 'INCIDENT DISPATCH'),
                      Tab(text: 'GEO-FENCE ZONES'),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        ListView.builder(
                          padding: const EdgeInsets.all(14),
                          itemCount: incidents.length,
                          itemBuilder: (_, i) {
                            final inc = incidents[i];
                            final color = inc.severity == EmergencySeverity.red
                                ? AppColors.redAlert
                                : inc.severity == EmergencySeverity.yellow
                                    ? AppColors.yellowAlertDark
                                    : AppColors.greenSafe;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: GlassCard(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: color,
                                            borderRadius:
                                                BorderRadius.circular(3),
                                            border: Border.all(
                                              color: AppColors.trueBlack,
                                              width: 1,
                                            ),
                                          ),
                                          child: Text(
                                            inc.severity.name.toUpperCase(),
                                            style: GoogleFonts.jetBrainsMono(
                                              color: AppColors.trueWhite,
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            '${inc.touristName} (${inc.digitalId})',
                                            style: GoogleFonts.inter(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 13.5,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          inc.status.name.toUpperCase(),
                                          style: GoogleFonts.jetBrainsMono(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.lightGray,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${inc.category}: ${inc.description}',
                                      style: GoogleFonts.inter(fontSize: 13),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'GPS: ${inc.latitude.toStringAsFixed(4)}, ${inc.longitude.toStringAsFixed(4)} · RISK ${inc.riskScore}/100',
                                      style: GoogleFonts.jetBrainsMono(
                                        fontSize: 10.5,
                                        color: AppColors.lightGray,
                                      ),
                                    ),
                                    if (inc.status !=
                                        IncidentStatus.resolved) ...[
                                      const SizedBox(height: 10),
                                      Row(
                                        children: [
                                          if (inc.status == IncidentStatus.open)
                                            Expanded(
                                              child: OutlinedButton(
                                                onPressed: () =>
                                                    ctrl.acceptAndDispatch(
                                                  inc.incidentId,
                                                ),
                                                child: const Text('DISPATCH'),
                                              ),
                                            ),
                                          if (inc.status == IncidentStatus.open)
                                            const SizedBox(width: 8),
                                          Expanded(
                                            child: FilledButton(
                                              onPressed: () =>
                                                  ctrl.resolveIncident(
                                                inc.incidentId,
                                              ),
                                              child: const Text('RESOLVE'),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                        ListView(
                          padding: const EdgeInsets.all(14),
                          children: [
                            FilledButton.icon(
                              onPressed: () =>
                                  _showAddZoneDialog(context, ctrl),
                              icon: const Icon(Icons.add_location_alt_rounded),
                              label: const Text('ADD GEO-FENCE ZONE'),
                            ),
                            const SizedBox(height: 12),
                            ...zones.map((z) {
                              final color = z.zoneType == GeoZoneType.danger
                                  ? AppColors.redAlert
                                  : z.zoneType == GeoZoneType.restricted
                                      ? AppColors.yellowAlertDark
                                      : AppColors.greenSafe;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: GlassCard(
                                  padding: const EdgeInsets.all(12),
                                  child: Row(
                                    children: [
                                      Icon(Icons.radar_rounded, color: color),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              z.name,
                                              style: GoogleFonts.inter(
                                                fontWeight: FontWeight.w800,
                                                fontSize: 13.5,
                                              ),
                                            ),
                                            Text(
                                              '${z.zoneType.name.toUpperCase()} · RISK ${z.riskLevel}/5 · ${z.radiusMeters.round()}M',
                                              style: GoogleFonts.jetBrainsMono(
                                                fontSize: 10.5,
                                                color: AppColors.lightGray,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Switch(
                                        value: z.isActive,
                                        onChanged: (_) =>
                                            geo.toggleZone(z.zoneId),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _KpiBox extends StatelessWidget {
  const _KpiBox({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GlassCard(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        child: Column(
          children: [
            Text(
              value,
              style: GoogleFonts.jetBrainsMono(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.jetBrainsMono(
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
                color: AppColors.trueBlack,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
