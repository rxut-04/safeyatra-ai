import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../config/colors.dart';
import '../../config/responsive.dart';
import '../../controllers/auth_controller.dart';
import '../../services/blockchain_service.dart';
import '../../widgets/glass_card.dart';

class DigitalIdScreen extends StatelessWidget {
  const DigitalIdScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthController.to;
    final chain = BlockchainService.to;
    final r = context.r;

    return Obx(() {
      final user = auth.currentUser.value;
      final blocks = chain.blocks.reversed.toList();

      return ListView(
        padding: EdgeInsets.fromLTRB(14, 14, 14, r.hp(R.bottomScrollPadHp)),
        children: [
          // Brutalist Black Passport Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.trueBlack,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.trueBlack, width: 2),
              boxShadow: const [
                BoxShadow(color: AppColors.orange, offset: Offset(4, 4)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.orange,
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Text(
                        'BLOCKCHAIN DIGITAL ID',
                        style: GoogleFonts.jetBrainsMono(
                          color: AppColors.trueWhite,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.verified_rounded,
                      color: AppColors.greenSafe,
                      size: 20,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.trueWhite,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: AppColors.orange, width: 1.5),
                      ),
                      child: QrImageView(
                        data:
                            '${user?.digitalId ?? 'DID-GUEST'}|${user?.blockchainIdHash ?? ''}',
                        version: QrVersions.auto,
                        size: 88,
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
                              color: AppColors.trueWhite,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user?.digitalId ?? 'DID-PENDING',
                            style: GoogleFonts.jetBrainsMono(
                              color: AppColors.orangeLight,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'NAT: ${(user?.nationality ?? 'INDIAN').toUpperCase()}',
                            style: GoogleFonts.jetBrainsMono(
                              color: AppColors.trueWhite.withValues(alpha: 0.72),
                              fontSize: 11,
                            ),
                          ),
                          Text(
                            'ROLE: ${(user?.role.name ?? 'TOURIST').toUpperCase()}',
                            style: GoogleFonts.jetBrainsMono(
                              color: AppColors.trueWhite.withValues(alpha: 0.72),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (user?.blockchainIdHash != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    'HASH // ${user!.blockchainIdHash}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.jetBrainsMono(
                      color: AppColors.trueWhite.withValues(alpha: 0.55),
                      fontSize: 10,
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 16),

          GlassCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const Icon(Icons.link_rounded, color: AppColors.orange),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'TAMPER-PROOF AUDIT LEDGER',
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w900,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        '${blocks.length} SHA-256 BLOCKS RECORDED',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 10.5,
                          color: AppColors.lightGray,
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton(
                  onPressed: () {
                    final valid = chain.verifyChain();
                    Get.snackbar(
                      valid ? 'CHAIN VERIFIED' : 'TAMPER DETECTED',
                      valid
                          ? 'All ${blocks.length} SHA-256 blocks verified.'
                          : 'Hash mismatch found in ledger!',
                      backgroundColor:
                          valid ? AppColors.greenSafe : AppColors.redAlert,
                      colorText: AppColors.trueWhite,
                    );
                  },
                  child: const Text('VERIFY'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),
          Text(
            '01 // LEDGER BLOCKS',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              color: AppColors.trueBlack,
            ),
          ),
          const SizedBox(height: 8),

          ...blocks.map((b) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GlassCard(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'BLK #${b.index.toString().padLeft(3, '0')} · ${b.recordType.name.toUpperCase()}',
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.orangeDark,
                          ),
                        ),
                        const Spacer(),
                        const Icon(
                          Icons.verified_outlined,
                          size: 15,
                          color: AppColors.greenSafe,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      b.summary,
                      style: GoogleFonts.inter(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.trueBlack,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'SHA256: ${b.blockHash.substring(0, 28)}...',
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 10,
                        color: AppColors.lightGray,
                      ),
                    ),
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
