import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/colors.dart';
import '../../config/responsive.dart';
import '../../controllers/auth_controller.dart';
import '../../models/tourist_user.dart';
import '../../routes/app_routes.dart';
import '../../widgets/glass_card.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _showAddContactDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final relCtrl = TextEditingController(text: 'Family');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('ADD EMERGENCY CONTACT'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone Number'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: relCtrl,
              decoration: const InputDecoration(labelText: 'Relation'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          FilledButton(
            onPressed: () async {
              if (nameCtrl.text.trim().isEmpty || phoneCtrl.text.trim().isEmpty) {
                return;
              }
              await AuthController.to.addEmergencyContact(
                name: nameCtrl.text,
                phone: phoneCtrl.text,
                relation: relCtrl.text,
              );
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('SAVE'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthController.to;
    final r = context.r;

    return Obx(() {
      final user = auth.currentUser.value;

      return ListView(
        padding: EdgeInsets.fromLTRB(14, 14, 14, r.hp(R.bottomScrollPadHp)),
        children: [
          // Identity Slab
          GlassCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppColors.orange,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.trueBlack, width: 1.5),
                    boxShadow: const [
                      BoxShadow(color: AppColors.trueBlack, offset: Offset(2, 2)),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      (user?.name ?? 'T').substring(0, 1).toUpperCase(),
                      style: GoogleFonts.jetBrainsMono(
                        color: AppColors.trueWhite,
                        fontWeight: FontWeight.w900,
                        fontSize: 22,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (user?.name ?? 'Tourist').toUpperCase(),
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                          color: AppColors.trueBlack,
                        ),
                      ),
                      Text(
                        '${user?.phoneNumber ?? ''} · ${(user?.role.name ?? 'tourist').toUpperCase()}',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 11,
                          color: AppColors.lightGray,
                        ),
                      ),
                    ],
                  ),
                ),
                OutlinedButton(
                  onPressed: () => Get.toNamed(AppRoutes.auth),
                  child: const Text('SWITCH'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Role Switcher & Control Room
          GlassCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '01 // PORTAL ACCESS (TOURIST · POLICE · ADMIN)',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.orangeDark,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: UserRole.values.map((role) {
                    final selected = user?.role == role;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: role == UserRole.admin ? 0 : 8,
                        ),
                        child: GestureDetector(
                          onTap: () => auth.switchRole(role),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 120),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.trueBlack
                                  : AppColors.trueWhite,
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(
                                color: AppColors.trueBlack,
                                width: 1.5,
                              ),
                              boxShadow: selected
                                  ? const [
                                      BoxShadow(
                                        color: AppColors.orange,
                                        offset: Offset(2, 2),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Center(
                              child: Text(
                                role.name.toUpperCase(),
                                style: GoogleFonts.jetBrainsMono(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: selected
                                      ? AppColors.trueWhite
                                      : AppColors.trueBlack,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => Get.toNamed(AppRoutes.controlRoom),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.orange,
                    ),
                    icon: const Icon(Icons.local_police_rounded, size: 18),
                    label: const Text('OPEN POLICE & ADMIN CONTROL ROOM'),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '02 // EMERGENCY CONTACTS',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  color: AppColors.trueBlack,
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => _showAddContactDialog(context),
                icon: const Icon(Icons.add_rounded, size: 16),
                label: const Text('ADD'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 34),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...?user?.emergencyContacts.map((c) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GlassCard(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: AppColors.orange,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: AppColors.trueBlack, width: 1.2),
                      ),
                      child: const Icon(
                        Icons.contact_phone_rounded,
                        color: AppColors.trueWhite,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${c.name} (${c.relation})',
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                              color: AppColors.trueBlack,
                            ),
                          ),
                          Text(
                            c.phone,
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 11.5,
                              color: AppColors.lightGray,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, size: 20),
                      onPressed: () => auth.removeEmergencyContact(c.id),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                await auth.logout();
                Get.offAllNamed(AppRoutes.auth);
              },
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text('SIGN OUT'),
            ),
          ),
        ],
      );
    });
  }
}
