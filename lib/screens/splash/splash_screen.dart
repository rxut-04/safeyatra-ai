import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/colors.dart';
import '../../config/constants.dart';
import '../../controllers/auth_controller.dart';
import '../../routes/app_routes.dart';
import '../../widgets/grid_background.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    final loggedIn = await AuthController.to.restoreSession();
    await Future.delayed(AppConstants.splashDelay);
    if (!mounted) return;
    Get.offAllNamed(loggedIn ? AppRoutes.main : AppRoutes.auth);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.concrete,
      body: Stack(
        children: [
          const GridBackground(),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: AppColors.trueBlack,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.trueBlack, width: 2),
                    boxShadow: const [
                      BoxShadow(color: AppColors.orange, offset: Offset(5, 5)),
                    ],
                  ),
                  child: const Icon(
                    Icons.shield_rounded,
                    color: AppColors.orange,
                    size: 42,
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  'SAFEYATRA // AI',
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.8,
                    color: AppColors.trueBlack,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'AI/ML · BLOCKCHAIN ID · GEOFENCE',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppColors.orangeDark,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
