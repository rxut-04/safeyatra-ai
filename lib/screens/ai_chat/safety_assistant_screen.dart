import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/colors.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/safety_monitoring_controller.dart';
import '../../services/ai_assistant_service.dart';
import '../../widgets/app_bar.dart';
import '../../widgets/grid_background.dart';

class SafetyAssistantScreen extends StatefulWidget {
  const SafetyAssistantScreen({super.key});

  @override
  State<SafetyAssistantScreen> createState() => _SafetyAssistantScreenState();
}

class _SafetyAssistantScreenState extends State<SafetyAssistantScreen> {
  final _ctrl = TextEditingController();
  final _ai = AIAssistantService();
  final List<({bool isUser, String text})> _messages = [
    (
      isUser: false,
      text:
          'SAFEYATRA AI ONLINE. Ask about Red/Yellow/Green SOS tiers, nearby Safe Zones, or your Blockchain Digital ID.',
    ),
  ];
  bool _loading = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty || _loading) return;
    _ctrl.clear();
    setState(() {
      _messages.add((isUser: true, text: text));
      _loading = true;
    });

    final safety = SafetyMonitoringController.to;
    final user = AuthController.to.currentUser.value;
    final zoneSummary = safety.currentZones.isEmpty
        ? 'Outside marked zones'
        : safety.currentZones.map((z) => '${z.name} (${z.zoneType.name})').join(', ');

    final reply = await _ai.ask(
      prompt: text,
      riskScore: safety.riskAssessment.value.score,
      currentZoneSummary: zoneSummary,
      digitalId: user?.digitalId ?? 'DID-GUEST',
    );

    if (mounted) {
      setState(() {
        _messages.add((isUser: false, text: reply));
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const TouristAppBar(
        title: 'AI SAFETY GUIDE',
        subtitle: 'REAL-TIME ASSISTANCE',
        isLive: true,
      ),
      body: Stack(
        children: [
          const GridBackground(),
          Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(14),
                  itemCount: _messages.length,
                  itemBuilder: (_, i) {
                    final m = _messages[i];
                    return Align(
                      alignment:
                          m.isUser ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        constraints: const BoxConstraints(maxWidth: 300),
                        decoration: BoxDecoration(
                          color: m.isUser
                              ? AppColors.trueBlack
                              : AppColors.trueWhite.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: AppColors.trueBlack,
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: m.isUser
                                  ? AppColors.orange
                                  : AppColors.trueBlack,
                              offset: const Offset(3, 3),
                            ),
                          ],
                        ),
                        child: Text(
                          m.text,
                          style: GoogleFonts.inter(
                            color: m.isUser
                                ? AppColors.trueWhite
                                : AppColors.trueBlack,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _ctrl,
                          onSubmitted: (_) => _send(),
                          decoration: const InputDecoration(
                            hintText: 'Ask about SOS, safe zones, or Digital ID...',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: _loading ? null : _send,
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.orange,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                            side: const BorderSide(
                              color: AppColors.trueBlack,
                              width: 1.5,
                            ),
                          ),
                        ),
                        icon: const Icon(Icons.send_rounded),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
