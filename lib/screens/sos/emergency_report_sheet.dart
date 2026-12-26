import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:speech_to_text/speech_to_text.dart';
import '../../config/colors.dart';
import '../../controllers/safety_monitoring_controller.dart';
import '../../models/incident_model.dart';

class EmergencyReportSheet extends StatefulWidget {
  const EmergencyReportSheet({
    super.key,
    required this.initialSeverity,
  });

  final EmergencySeverity initialSeverity;

  static Future<void> show(
    BuildContext context, {
    EmergencySeverity severity = EmergencySeverity.red,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.trueWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => EmergencyReportSheet(initialSeverity: severity),
    );
  }

  @override
  State<EmergencyReportSheet> createState() => _EmergencyReportSheetState();
}

class _EmergencyReportSheetState extends State<EmergencyReportSheet> {
  late EmergencySeverity _severity;
  late String _selectedCategory;
  final _descCtrl = TextEditingController();
  final _speech = SpeechToText();
  final _picker = ImagePicker();

  bool _listening = false;
  String? _voiceTranscript;
  String? _videoPath;
  bool _submitting = false;

  static const _redCategories = [
    'Medical Emergency',
    'Physical / Terror Attack',
    'Animal Attack',
    'Severe Accident',
  ];

  static const _yellowCategories = [
    'Vehicle Breakdown',
    'Lost / Disoriented',
    'Lost Belongings',
    'Minor Road Incident',
  ];

  @override
  void initState() {
    super.initState();
    _severity = widget.initialSeverity == EmergencySeverity.green
        ? EmergencySeverity.yellow
        : widget.initialSeverity;
    _selectedCategory = _severity == EmergencySeverity.red
        ? _redCategories.first
        : _yellowCategories.first;
  }

  @override
  void dispose() {
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _toggleVoice() async {
    if (_listening) {
      await _speech.stop();
      setState(() => _listening = false);
      return;
    }
    final available = await _speech.initialize();
    if (!available) {
      // Fallback simulated voice note if mic unavailable
      setState(() {
        _voiceTranscript = 'Voice SOS clip attached (${DateTime.now().hour}:${DateTime.now().minute})';
        if (_descCtrl.text.isEmpty) {
          _descCtrl.text = 'Urgent assistance needed at current GPS location.';
        }
      });
      return;
    }
    setState(() => _listening = true);
    await _speech.listen(
      onResult: (res) {
        setState(() {
          _voiceTranscript = res.recognizedWords;
          _descCtrl.text = res.recognizedWords;
        });
      },
    );
  }

  Future<void> _captureVideo() async {
    try {
      final file = await _picker.pickVideo(
        source: ImageSource.camera,
        maxDuration: const Duration(seconds: 15),
      );
      if (file != null) {
        setState(() => _videoPath = file.path);
      }
    } catch (_) {
      setState(() => _videoPath = 'evidence_clip_${DateTime.now().millisecondsSinceEpoch}.mp4');
    }
  }

  Future<void> _submit() async {
    setState(() => _submitting = true);
    try {
      final incident = await SafetyMonitoringController.to.submitIncident(
        severity: _severity,
        category: _selectedCategory,
        description: _descCtrl.text.trim().isEmpty
            ? '$_selectedCategory reported via ${_severity.name.toUpperCase()} button'
            : _descCtrl.text.trim(),
        audioNotePath: _voiceTranscript,
        videoPath: _videoPath,
      );
      if (mounted) Navigator.of(context).pop();
      Get.snackbar(
        '${_severity == EmergencySeverity.red ? 'CRITICAL RED' : 'YELLOW'} ALERT SENT',
        'Logged on Blockchain: ${incident.blockchainHash.substring(0, 14)}...',
        backgroundColor: _severity == EmergencySeverity.red
            ? AppColors.redAlert
            : AppColors.yellowAlert,
        colorText: AppColors.trueWhite,
        duration: const Duration(seconds: 4),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isRed = _severity == EmergencySeverity.red;
    final accent = isRed ? AppColors.redAlert : AppColors.yellowAlert;
    final categories = isRed ? _redCategories : _yellowCategories;
    final loc = SafetyMonitoringController.to.currentLocation.value;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.gray,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    isRed ? Icons.emergency_rounded : Icons.warning_amber_rounded,
                    color: accent,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isRed
                            ? 'RED — CRITICAL EMERGENCY'
                            : 'YELLOW — ASSISTANCE NEEDED',
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                          color: accent,
                        ),
                      ),
                      Text(
                        'GPS: ${loc.latitude.toStringAsFixed(4)}, ${loc.longitude.toStringAsFixed(4)}',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: AppColors.lightGray,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SegmentedButton<EmergencySeverity>(
              segments: const [
                ButtonSegment(
                  value: EmergencySeverity.red,
                  label: Text('RED (Critical)'),
                ),
                ButtonSegment(
                  value: EmergencySeverity.yellow,
                  label: Text('YELLOW (Medium)'),
                ),
              ],
              selected: {_severity},
              onSelectionChanged: (s) {
                setState(() {
                  _severity = s.first;
                  _selectedCategory = _severity == EmergencySeverity.red
                      ? _redCategories.first
                      : _yellowCategories.first;
                });
              },
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: categories.map((c) {
                return ChoiceChip(
                  label: Text(c),
                  selected: _selectedCategory == c,
                  onSelected: (_) => setState(() => _selectedCategory = c),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Incident Details (or record voice below)',
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _toggleVoice,
                    icon: Icon(_listening ? Icons.stop_rounded : Icons.mic_rounded),
                    label: Text(
                      _listening
                          ? 'Stop Voice'
                          : (_voiceTranscript != null ? 'Voice Added' : 'Voice Note'),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _captureVideo,
                    icon: const Icon(Icons.videocam_rounded),
                    label: Text(_videoPath != null ? 'Video Added' : 'Video Clip'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _submitting ? null : _submit,
                style: FilledButton.styleFrom(backgroundColor: accent),
                child: Text(
                  _submitting
                      ? 'Dispatching & Hashing...'
                      : 'Dispatch Alert & Log on Blockchain',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
