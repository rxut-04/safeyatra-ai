import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/colors.dart';
import '../controllers/navigation_controller.dart';
import '../controllers/safety_monitoring_controller.dart';
import '../models/incident_model.dart';
import '../routes/app_routes.dart';
import '../widgets/app_bar.dart';
import '../widgets/grid_background.dart';
import '../widgets/navigation_drawer.dart';
import '../widgets/notched_bottom_nav.dart';
import 'digital_id/digital_id_screen.dart';
import 'home/safety_home_screen.dart';
import 'map/safety_map_screen.dart';
import 'profile/profile_screen.dart';
import 'sos/emergency_report_sheet.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  late final List<Widget> _tabs = const [
    RepaintBoundary(child: SafetyHomeScreen(key: ValueKey('tab_home'))),
    RepaintBoundary(child: SafetyMapScreen(key: ValueKey('tab_map'))),
    RepaintBoundary(child: DigitalIdScreen(key: ValueKey('tab_id'))),
    RepaintBoundary(child: ProfileScreen(key: ValueKey('tab_profile'))),
  ];

  static const _titles = [
    ('SAFEYATRA // AI', 'AI/ML · BLOCKCHAIN · GEOFENCE'),
    ('GEOFENCE MAP', 'SAFE & RESTRICTED CORRIDORS'),
    ('DIGITAL TOURIST ID', 'SHA-256 TAMPER-PROOF LEDGER'),
    ('PORTAL & CONTACTS', 'TOURIST · POLICE · ADMIN'),
  ];

  static const _tabLabels = ['01 HUB', '02 MAP', '03 ID', '04 PORTAL'];

  @override
  Widget build(BuildContext context) {
    final nav = NavigationController.to;
    final safety = SafetyMonitoringController.to;

    return Obx(() {
      final idx = nav.currentIndex.value.clamp(0, _tabs.length - 1);
      final (title, subtitle) = _titles[idx];
      final isLive = safety.activeTrip.value?.isActive == true;

      return Scaffold(
        key: _scaffoldKey,
        extendBody: true,
        appBar: TouristAppBar(
          title: title,
          subtitle: subtitle,
          isLive: isLive,
          tabs: _tabLabels,
          selectedTabIndex: idx,
          onTabSelected: nav.changePage,
          actions: [
            BrutalistHeaderAction(
              icon: Icons.auto_awesome_rounded,
              accent: true,
              onTap: () => Get.toNamed(AppRoutes.assistant),
            ),
            BrutalistHeaderAction(
              icon: Icons.local_police_outlined,
              onTap: () => Get.toNamed(AppRoutes.controlRoom),
            ),
            BrutalistHeaderAction(
              icon: Icons.menu_rounded,
              onTap: () => _scaffoldKey.currentState?.openEndDrawer(),
            ),
          ],
        ),
        endDrawer: TouristNavigationDrawer(
          selectedTabIndex: idx,
          onClose: () => _scaffoldKey.currentState?.closeEndDrawer(),
        ),
        body: Stack(
          children: [
            const GridBackground(),
            Column(
              children: [
                if (safety.activeGeoFenceWarning.value.isNotEmpty)
                  Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: AppColors.redAlert,
                      border: Border(
                        bottom: BorderSide(color: AppColors.trueBlack, width: 1.5),
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.gpp_maybe_rounded,
                          color: AppColors.trueWhite,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            safety.activeGeoFenceWarning.value,
                            style: GoogleFonts.jetBrainsMono(
                              color: AppColors.trueWhite,
                              fontWeight: FontWeight.w800,
                              fontSize: 11.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: IndexedStack(
                    index: idx,
                    sizing: StackFit.expand,
                    children: _tabs,
                  ),
                ),
              ],
            ),
          ],
        ),
        bottomNavigationBar: NotchedBottomNav(
          currentIndex: idx,
          onTap: nav.changePage,
          onSosTap: () => EmergencyReportSheet.show(
            context,
            severity: EmergencySeverity.red,
          ),
        ),
      );
    });
  }
}
