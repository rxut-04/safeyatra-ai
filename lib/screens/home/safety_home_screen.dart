import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_new_shapes/material_new_shapes.dart';
import '../../config/colors.dart';
import '../../config/responsive.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/navigation_controller.dart';
import '../../controllers/safety_monitoring_controller.dart';
import '../../models/incident_model.dart';
import '../../routes/app_routes.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/material_shape_surface.dart';
import '../../widgets/soft_glass_tile.dart';
import '../sos/emergency_report_sheet.dart';

class SafetyHomeScreen extends StatelessWidget {
  const SafetyHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final safety = SafetyMonitoringController.to;
    final auth = AuthController.to;
    final r = context.r;

    return Obx(() {
      final user = auth.currentUser.value;
      final trip = safety.activeTrip.value;
      final risk = safety.riskAssessment.value;
      final status = safety.touristStatus.value;
      final loc = safety.currentLocation.value;

      final riskColor = risk.score >= 70
          ? AppColors.redAlert
          : risk.score >= 45
              ? AppColors.yellowAlert
              : AppColors.greenSafe;

      return ListView(
        padding: EdgeInsets.fromLTRB(14, 14, 14, r.hp(R.bottomScrollPadHp)),
        children: [
          // 1. Brutalist Telemetry & Trip Hero Slab
          GlassCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'TOURIST // ${user?.role.name.toUpperCase() ?? 'ACTIVE'}',
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: AppColors.orangeDark,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            user?.name ?? 'Aarav Sharma',
                            style: GoogleFonts.inter(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.6,
                              color: AppColors.trueBlack,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'ID: ${user?.digitalId ?? 'ISSUING...'}  ·  ${loc.latitude.toStringAsFixed(4)}, ${loc.longitude.toStringAsFixed(4)}',
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.lightGray,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: riskColor,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: AppColors.trueBlack, width: 1.5),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.trueBlack,
                            offset: Offset(2, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(
                            '${risk.score}',
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: AppColors.trueWhite,
                              height: 1.0,
                            ),
                          ),
                          Text(
                            risk.level.toUpperCase(),
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 8.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.trueWhite,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Live AI Risk Bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: (risk.score / 100).clamp(0.04, 1.0),
                    minHeight: 7,
                    backgroundColor: AppColors.surfaceMuted,
                    valueColor: AlwaysStoppedAnimation<Color>(riskColor),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '> ${risk.reasons.first}',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.trueBlack,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          if (trip?.isActive == true) {
                            safety.endTrip();
                          } else {
                            safety.startTrip();
                          }
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: trip?.isActive == true
                              ? AppColors.orange
                              : AppColors.trueBlack,
                        ),
                        icon: Icon(
                          trip?.isActive == true
                              ? Icons.stop_rounded
                              : Icons.play_arrow_rounded,
                          size: 18,
                        ),
                        label: Text(
                          trip?.isActive == true
                              ? 'END GPS TRACKING'
                              : 'START GPS MONITOR',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: () => NavigationController.to.changePage(1),
                      icon: const Icon(Icons.radar_rounded, size: 17),
                      label: const Text('ZONES'),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // 2. Brutalist 3-Tier Emergency Command Grid
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '01 // EMERGENCY COMMAND',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  color: AppColors.trueBlack,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.trueBlack,
                  borderRadius: BorderRadius.circular(3),
                ),
                child: Text(
                  'STATUS: ${status.name.toUpperCase()}',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.orangeLight,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // RED Full-Width Critical Slab
          GlassCard(
            onTap: () => EmergencyReportSheet.show(
              context,
              severity: EmergencySeverity.red,
            ),
            tint: AppColors.redAlertBg.withValues(alpha: 0.86),
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                MaterialShapeSurface(
                  shape: MaterialShapes.burst,
                  size: 52,
                  gradient: AppColors.redGradient,
                  child: const Icon(
                    Icons.emergency_rounded,
                    color: AppColors.trueWhite,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '01 // CRITICAL SOS (RED)',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: AppColors.redAlertDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'LIFE-THREATENING EMERGENCY',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: AppColors.trueBlack,
                        ),
                      ),
                      Text(
                        'Alerts Police + Contacts + Voice/Video + Blockchain Log',
                        style: GoogleFonts.inter(
                          fontSize: 11.5,
                          color: AppColors.lightGray,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.north_east_rounded, color: AppColors.redAlertDark),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // YELLOW + GREEN 2-Column Split
          Row(
            children: [
              Expanded(
                child: GlassCard(
                  onTap: () => EmergencyReportSheet.show(
                    context,
                    severity: EmergencySeverity.yellow,
                  ),
                  tint: AppColors.yellowAlertBg.withValues(alpha: 0.88),
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          MaterialShapeSurface(
                            shape: MaterialShapes.diamond,
                            size: 38,
                            gradient: AppColors.yellowGradient,
                            child: const Icon(
                              Icons.warning_amber_rounded,
                              color: AppColors.trueWhite,
                              size: 19,
                            ),
                          ),
                          Text(
                            '02 // ASSIST',
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.yellowAlertDark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'YELLOW ALERT',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: AppColors.trueBlack,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Lost, vehicle issue, road help',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: AppColors.lightGray,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GlassCard(
                  onTap: () async {
                    final inc = await safety.markSafeResting();
                    Get.snackbar(
                      'GREEN STATUS // SAFE',
                      'AI idle alerts suppressed · ${inc.blockchainHash.substring(0, 12)}...',
                      backgroundColor: AppColors.greenSafe,
                      colorText: AppColors.trueWhite,
                    );
                  },
                  tint: AppColors.greenSafeBg.withValues(alpha: 0.88),
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          MaterialShapeSurface(
                            shape: MaterialShapes.clover8Leaf,
                            size: 38,
                            gradient: AppColors.greenGradient,
                            child: const Icon(
                              Icons.verified_user_rounded,
                              color: AppColors.trueWhite,
                              size: 19,
                            ),
                          ),
                          Text(
                            '03 // SAFE',
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.greenSafeDark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'SAFE / RESTING',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: AppColors.trueBlack,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Suppress idle false alarms',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: AppColors.lightGray,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // 3. Brutalist Quick Actions
          Text(
            '02 // TOOLS & SIMULATOR',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              color: AppColors.trueBlack,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _QuickActionTile(
                label: 'BREACH',
                tint: SoftGlassTint.red,
                icon: Icons.gpp_bad_rounded,
                onTap: () {
                  safety.simulateDangerZoneBreach();
                  Get.snackbar(
                    'GEOFENCE BREACH SIMULATED',
                    'Entered Danger Zone — AI Risk Score elevated!',
                    backgroundColor: AppColors.redAlert,
                    colorText: AppColors.trueWhite,
                  );
                },
              ),
              _QuickActionTile(
                label: 'CTRL ROOM',
                tint: SoftGlassTint.obsidian,
                icon: Icons.local_police_rounded,
                onTap: () => Get.toNamed(AppRoutes.controlRoom),
              ),
              _QuickActionTile(
                label: 'CHAIN ID',
                tint: SoftGlassTint.orange,
                icon: Icons.qr_code_2_rounded,
                onTap: () => NavigationController.to.changePage(2),
              ),
              _QuickActionTile(
                label: 'AI GUIDE',
                tint: SoftGlassTint.platinum,
                icon: Icons.auto_awesome_rounded,
                onTap: () => Get.toNamed(AppRoutes.assistant),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // 4. Incident Ledger Feed
          Text(
            '03 // INCIDENT LOG (${safety.incidents.length})',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              color: AppColors.trueBlack,
            ),
          ),
          const SizedBox(height: 8),
          if (safety.incidents.isEmpty)
            GlassCard(
              child: Text(
                'NO INCIDENTS LOGGED. Trigger RED, YELLOW, or GREEN above to write a SHA-256 verified record.',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 11.5,
                  color: AppColors.lightGray,
                ),
              ),
            )
          else
            ...safety.incidents.take(4).map((inc) {
              final c = inc.severity == EmergencySeverity.red
                  ? AppColors.redAlert
                  : inc.severity == EmergencySeverity.yellow
                      ? AppColors.yellowAlertDark
                      : AppColors.greenSafe;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: GlassCard(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Container(
                        width: 6,
                        height: 40,
                        decoration: BoxDecoration(
                          color: c,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${inc.severity.name.toUpperCase()} // ${inc.category}',
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                                color: AppColors.trueBlack,
                              ),
                            ),
                            Text(
                              '${inc.status.name.toUpperCase()} · ${inc.blockchainHash.substring(0, 12)}...',
                              style: GoogleFonts.jetBrainsMono(
                                fontSize: 10.5,
                                color: AppColors.lightGray,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.verified_rounded, color: c, size: 18),
                    ],
                  ),
                ),
              );
            }),
        ],
      );
    });
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.label,
    required this.tint,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final SoftGlassTint tint;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SoftGlassTile(
          size: 58,
          icon: icon,
          tint: tint,
          onTap: onTap,
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: GoogleFonts.jetBrainsMono(
            fontSize: 9.5,
            fontWeight: FontWeight.w800,
            color: AppColors.trueBlack,
          ),
        ),
      ],
    );
  }
}
