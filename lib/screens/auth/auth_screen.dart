import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/colors.dart';
import '../../controllers/auth_controller.dart';
import '../../models/tourist_user.dart';
import '../../routes/app_routes.dart';
import '../../widgets/app_bar.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/grid_background.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isRegister = false;
  UserRole _selectedRole = UserRole.tourist;

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _natCtrl = TextEditingController(text: 'Indian');
  final _badgeCtrl = TextEditingController();
  final _ecNameCtrl = TextEditingController();
  final _ecPhoneCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passCtrl.dispose();
    _natCtrl.dispose();
    _badgeCtrl.dispose();
    _ecNameCtrl.dispose();
    _ecPhoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final phone = _phoneCtrl.text.trim();
    final pass = _passCtrl.text.trim();
    if (phone.isEmpty || pass.isEmpty) {
      Get.snackbar('MISSING FIELDS', 'Phone and password are required');
      return;
    }

    if (_isRegister) {
      if (_nameCtrl.text.trim().isEmpty) {
        Get.snackbar('MISSING NAME', 'Please enter your full name');
        return;
      }
      await AuthController.to.registerUser(
        name: _nameCtrl.text,
        email: _emailCtrl.text,
        phone: phone,
        password: pass,
        nationality: _natCtrl.text,
        role: _selectedRole,
        badgeNo: _selectedRole == UserRole.police ? _badgeCtrl.text : null,
        emergencyContactName: _ecNameCtrl.text,
        emergencyContactPhone: _ecPhoneCtrl.text,
      );
      Get.offAllNamed(AppRoutes.main);
      Get.snackbar(
        'BLOCKCHAIN DIGITAL ID ISSUED',
        'ID: ${AuthController.to.currentUser.value?.digitalId}',
        backgroundColor: AppColors.trueBlack,
        colorText: AppColors.trueWhite,
      );
    } else {
      final ok = await AuthController.to.loginUser(phone: phone, password: pass);
      if (ok) {
        Get.offAllNamed(AppRoutes.main);
      } else {
        Get.snackbar(
          'LOGIN FAILED',
          'Invalid phone or password. Tap Sign Up to create an account.',
          backgroundColor: AppColors.redAlert,
          colorText: AppColors.trueWhite,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: TouristAppBar(
        title: _isRegister ? 'SIGN UP // DIGITAL ID' : 'SECURE LOGIN',
        subtitle: 'NEON DB · BLOCKCHAIN IDENTITY',
      ),
      body: Stack(
        children: [
          const GridBackground(),
          ListView(
            padding: const EdgeInsets.all(14),
            children: [
              GlassCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _ModeTab(
                            label: 'LOGIN',
                            selected: !_isRegister,
                            onTap: () => setState(() => _isRegister = false),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _ModeTab(
                            label: 'SIGN UP',
                            selected: _isRegister,
                            onTap: () => setState(() => _isRegister = true),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (_isRegister) ...[
                      Text(
                        '01 // ACCOUNT ROLE',
                        style: GoogleFonts.jetBrainsMono(
                          fontWeight: FontWeight.w800,
                          fontSize: 11,
                          color: AppColors.orangeDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: UserRole.values.map((r) {
                          return ChoiceChip(
                            label: Text(r.name.toUpperCase()),
                            selected: _selectedRole == r,
                            onSelected: (_) => setState(() => _selectedRole = r),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(labelText: 'Full Name'),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(labelText: 'Email'),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _natCtrl,
                        decoration: const InputDecoration(labelText: 'Nationality'),
                      ),
                      if (_selectedRole == UserRole.police) ...[
                        const SizedBox(height: 10),
                        TextField(
                          controller: _badgeCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Police Badge Number',
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                    ],
                    TextField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Phone Number (e.g. +919876543210)',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _passCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(labelText: 'Password'),
                    ),
                    if (_isRegister && _selectedRole == UserRole.tourist) ...[
                      const SizedBox(height: 14),
                      Text(
                        '02 // PRIMARY EMERGENCY CONTACT',
                        style: GoogleFonts.jetBrainsMono(
                          fontWeight: FontWeight.w800,
                          fontSize: 11,
                          color: AppColors.orangeDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _ecNameCtrl,
                        decoration: const InputDecoration(labelText: 'Contact Name'),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _ecPhoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(labelText: 'Contact Phone'),
                      ),
                    ],
                    const SizedBox(height: 18),
                    Obx(
                      () => SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: AuthController.to.isLoading.value
                              ? null
                              : _submit,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.orange,
                          ),
                          child: Text(
                            _isRegister
                                ? 'CREATE ACCOUNT & ISSUE DIGITAL ID'
                                : 'LOGIN TO SAFEYATRA',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: selected ? AppColors.trueBlack : AppColors.trueWhite,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: AppColors.trueBlack, width: 1.5),
          boxShadow: selected
              ? const [BoxShadow(color: AppColors.orange, offset: Offset(2, 2))]
              : null,
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.jetBrainsMono(
              fontWeight: FontWeight.w800,
              fontSize: 12,
              color: selected ? AppColors.trueWhite : AppColors.trueBlack,
            ),
          ),
        ),
      ),
    );
  }
}
