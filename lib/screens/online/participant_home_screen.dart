import 'package:flutter/material.dart';

import '../../api_config.dart';
import '../../online/api_client.dart';
import '../../online/format.dart';
import '../../online/models.dart';
import '../../online/online_gate.dart';
import '../../online/session.dart';
import '../../online/survey_back_button.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'checkin_screen.dart';

/// Home for a signed-in mother: when her next check-in is due, and the
/// button to answer the questions.
class ParticipantHomeScreen extends StatefulWidget {
  const ParticipantHomeScreen({super.key});

  @override
  State<ParticipantHomeScreen> createState() => _ParticipantHomeScreenState();
}

class _ParticipantHomeScreenState extends State<ParticipantHomeScreen> {
  MonitoringData? _data;
  ApiException? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final raw = await OnlineSession.instance.client.get(ApiConfig.monitoring);
      if (mounted) {
        setState(
            () => _data = MonitoringData.fromJson(raw as Map<String, dynamic>));
      }
    } on ApiException catch (e) {
      if (!mounted || handleSignInExpired(context, e)) return;
      setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = OnlineSession.instance;
    final data = _data;
    return Scaffold(
      appBar: AppBar(
        leading: const SurveyBackButton(),
        title: const Text('My check-in'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () async {
              await session.signOut();
              if (context.mounted) Navigator.of(context).pop();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: _error != null
            ? LoadErrorView(error: _error!, onRetry: _load)
            : data == null
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                    children: [
                      PageHero(
                        title: 'Hello, ${data.motherName.split(' ').first}',
                        text: 'Thank you for being part of the programme. '
                            'Your answers help the team support you and your child.',
                      ),
                      const SizedBox(height: 18),
                      SoftCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _row(
                                Icons.event_rounded,
                                'Next check-in',
                                data.nextCallDate == null
                                    ? 'Not scheduled'
                                    : formatDate(data.nextCallDate!)),
                            const Divider(height: 22),
                            _row(
                                Icons.history_rounded,
                                'Last check-in',
                                data.lastSessionDate == null
                                    ? 'None yet'
                                    : formatDate(data.lastSessionDate!)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      FilledButton.icon(
                        icon: const Icon(Icons.question_answer_rounded),
                        label: const Text('Answer my check-in questions'),
                        onPressed: () async {
                          final sent = await openWhenOnline<bool>(
                              context, (_) => const CheckInScreen());
                          if (sent == true && mounted) _load();
                        },
                      ),
                      const SizedBox(height: 14),
                      const InfoBanner(
                        icon: Icons.phone_in_talk_rounded,
                        text: 'You can also answer when the programme calls '
                            'you. If you answer here, the next call will come '
                            'about two weeks later.',
                      ),
                    ],
                  ),
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary),
        const SizedBox(width: 12),
        Expanded(
            child: Text(label,
                style: const TextStyle(color: AppColors.textSecondary))),
        Text(value,
            style: const TextStyle(
                fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
      ],
    );
  }
}
