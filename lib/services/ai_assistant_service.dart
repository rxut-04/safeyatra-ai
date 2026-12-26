import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/constants.dart';

class AIAssistantService {
  static const _endpoint = 'https://openrouter.ai/api/v1/chat/completions';

  Future<String> ask({
    required String prompt,
    required int riskScore,
    required String currentZoneSummary,
    required String digitalId,
  }) async {
    if (AppConstants.openRouterApiKey.isNotEmpty) {
      try {
        final res = await http
            .post(
              Uri.parse(_endpoint),
              headers: {
                'Authorization': 'Bearer ${AppConstants.openRouterApiKey}',
                'Content-Type': 'application/json',
              },
              body: jsonEncode({
                'model': AppConstants.openRouterModel,
                'messages': [
                  {
                    'role': 'system',
                    'content':
                        'You are SafeYatra AI, a concise tourist safety assistant. '
                            'User Digital ID: $digitalId. Current AI Risk Score: $riskScore/100. '
                            'Zone status: $currentZoneSummary. Give clear, calm, actionable safety guidance.'
                  },
                  {'role': 'user', 'content': prompt},
                ],
              }),
            )
            .timeout(const Duration(seconds: 20));
        if (res.statusCode == 200) {
          final data = jsonDecode(res.body) as Map<String, dynamic>;
          final content =
              data['choices']?[0]?['message']?['content']?.toString();
          if (content != null && content.trim().isNotEmpty) {
            return content.trim();
          }
        }
      } catch (_) {}
    }

    return _offlineReply(
      prompt: prompt,
      riskScore: riskScore,
      currentZoneSummary: currentZoneSummary,
      digitalId: digitalId,
    );
  }

  String _offlineReply({
    required String prompt,
    required int riskScore,
    required String currentZoneSummary,
    required String digitalId,
  }) {
    final q = prompt.toLowerCase();
    if (q.contains('sos') ||
        q.contains('danger') ||
        q.contains('attack') ||
        q.contains('help') ||
        q.contains('emergency')) {
      return 'If you are in immediate danger, tap the RED Critical Emergency button on Home or the center SOS button. '
          'Your live GPS, voice/video note, and Blockchain Digital ID ($digitalId) will be dispatched to the Police Control Room and your emergency contacts.';
    }
    if (q.contains('lost') || q.contains('vehicle') || q.contains('breakdown')) {
      return 'For non-life-threatening issues like a vehicle breakdown or getting lost, use the YELLOW Emergency button. '
          'It shares your GPS and creates a medium-priority ticket without triggering a critical alarm.';
    }
    if (q.contains('rest') || q.contains('hotel') || q.contains('safe')) {
      return 'Tap the GREEN Safe / Resting button whenever you are taking a break at a hotel or restaurant. '
          'This tells the AI Risk Engine not to flag your stationary time as an anomaly.';
    }
    if (q.contains('zone') || q.contains('geo') || q.contains('risk')) {
      return 'Current status: $currentZoneSummary. Your live AI Risk Score is $riskScore/100. '
          'Green polygons on the Map indicate patrolled Safe Zones; Amber/Red indicate Restricted and Danger Zones.';
    }
    return 'SafeYatra AI is actively monitoring your trip (Risk Score: $riskScore/100, $currentZoneSummary). '
        'You can ask me about nearby safe zones, Red/Yellow/Green SOS levels, or your Blockchain Digital ID ($digitalId).';
  }
}
