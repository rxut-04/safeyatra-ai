import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/colors.dart';
import '../controllers/navigation_controller.dart';
import '../routes/app_routes.dart';

class TouristNavigationDrawer extends StatelessWidget {
  const TouristNavigationDrawer({
    super.key,
    required this.selectedTabIndex,
    required this.onClose,
  });

  final int selectedTabIndex;
  final VoidCallback onClose;

  void _goTab(int index) {
    onClose();
    NavigationController.to.changePage(index);
  }

  void _goNamed(String route) {
    onClose();
    Get.toNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final drawerWidth = (width * 0.82).clamp(280.0, 320.0);
    final viewPadding = MediaQuery.viewPaddingOf(context);

    return Align(
      alignment: Alignment.centerRight,
      child: Padding(
        padding: EdgeInsets.only(
          top: viewPadding.top,
          bottom: viewPadding.bottom,
        ),
        child: Material(
          color: AppColors.trueWhite,
          clipBehavior: Clip.antiAlias,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(22),
              bottomLeft: Radius.circular(22),
            ),
          ),
          child: SizedBox(
            width: drawerWidth,
            child: NavigationDrawer(
              backgroundColor: AppColors.trueWhite,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              indicatorColor: const Color(0xFFFFE8D6),
              selectedIndex: selectedTabIndex.clamp(0, 3),
              onDestinationSelected: (idx) {
                if (idx <= 3) _goTab(idx);
              },
              header: Container(
                margin: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.trueBlack,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.orange,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.shield_rounded,
                            color: AppColors.trueWhite,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'SafeYatra AI',
                                style: GoogleFonts.inter(
                                  color: AppColors.trueWhite,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                              Text(
                                'AI/ML · Blockchain · Geofence',
                                style: GoogleFonts.inter(
                                  color: AppColors.trueWhite
                                      .withValues(alpha: 0.65),
                                  fontSize: 10.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => _goNamed(AppRoutes.assistant),
                        icon: const Icon(Icons.auto_awesome_rounded, size: 16),
                        label: const Text('Ask AI Safety Guide'),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              children: [
                const NavigationDrawerDestination(
                  icon: Icon(Icons.shield_outlined),
                  selectedIcon: Icon(Icons.shield_rounded),
                  label: Text('Safety Hub'),
                ),
                const NavigationDrawerDestination(
                  icon: Icon(Icons.map_outlined),
                  selectedIcon: Icon(Icons.map_rounded),
                  label: Text('Geofence Map'),
                ),
                const NavigationDrawerDestination(
                  icon: Icon(Icons.qr_code_2_outlined),
                  selectedIcon: Icon(Icons.qr_code_2_rounded),
                  label: Text('Digital Tourist ID'),
                ),
                const NavigationDrawerDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded),
                  label: Text('Profile & Contacts'),
                ),
                const Divider(indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.local_police_outlined,
                      color: AppColors.orange),
                  title: Text(
                    'Police / Admin Control Room',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                  onTap: () => _goNamed(AppRoutes.controlRoom),
                ),
                ListTile(
                  leading: const Icon(Icons.login_rounded),
                  title: Text(
                    'Register / Switch Account',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w600,
                      fontSize: 13.5,
                    ),
                  ),
                  onTap: () => _goNamed(AppRoutes.auth),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
