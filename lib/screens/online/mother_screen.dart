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
import 'baseline_form_screen.dart';
import 'checkin_screen.dart';

/// One mother, for a guide: her baseline questionnaire(s) and a check-in.
class MotherScreen extends StatefulWidget {
  final int motherId;
  const MotherScreen({super.key, required this.motherId});

  @override
  State<MotherScreen> createState() => _MotherScreenState();
}

class _MotherScreenState extends State<MotherScreen> {
  MotherSummary? _mother;
  ApiException? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final data = await OnlineSession.instance.client
          .get(ApiConfig.mothers, query: {'id': '${widget.motherId}'});
      if (mounted) {
        setState(() =>
            _mother = MotherSummary.fromJson(data as Map<String, dynamic>));
      }
    } on ApiException catch (e) {
      if (!mounted || handleSignInExpired(context, e)) return;
      setState(() => _error = e);
    }
  }

  Future<void> _open(WidgetBuilder builder) async {
    final saved = await openWhenOnline<bool>(context, builder);
    if (saved == true && mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final m = _mother;
    return Scaffold(
      appBar: AppBar(
          leading: const SurveyBackButton(), title: Text(m?.name ?? 'Mother')),
      body: SafeArea(
        child: _error != null
            ? LoadErrorView(error: _error!, onRetry: _load)
            : m == null
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _load,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                      children: [
                        SoftCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(m.name,
                                  style:
                                      Theme.of(context).textTheme.titleLarge),
                              const SizedBox(height: 4),
                              Text('${m.code} · ${m.phone}',
                                  style: const TextStyle(
                                      color: AppColors.textSecondary)),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  for (final mod in m.modules)
                                    Chip(
                                      label: Text('Module $mod'),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                ],
                              ),
                              if (m.children.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                for (final c in m.children)
                                  Text(
                                      '${c.name} · ${c.sexLabel} · ${formatAgeMonths(c.ageMonths)}',
                                      style: const TextStyle(
                                          color: AppColors.textSecondary)),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),
                        const AccentHeading('Baseline enrolment'),
                        for (final q in m.baselineQuestionnaires) ...[
                          _ActionCard(
                            icon: Icons.assignment_rounded,
                            title: q == 'A'
                                ? 'Module A questionnaire'
                                : 'Module B & C questionnaire',
                            subtitle: _baselineSubtitle(m.baseline[q]),
                            done: m.baseline[q] != null,
                            actionLabel:
                                m.baseline[q] == null ? 'Start' : 'Review',
                            onTap: () => _open((_) => BaselineFormScreen(
                                motherId: m.id, questionnaire: q)),
                          ),
                          const SizedBox(height: 10),
                        ],
                        const SizedBox(height: 12),
                        const AccentHeading('Check-in questions'),
                        _ActionCard(
                          icon: Icons.record_voice_over_rounded,
                          title: 'Ask the check-in questions',
                          subtitle: m.nextCallDate == null
                              ? 'Twice-monthly monitoring questions'
                              : 'Next check-in due ${formatDate(m.nextCallDate!)}',
                          actionLabel: 'Start',
                          onTap: () =>
                              _open((_) => CheckInScreen(motherId: m.id)),
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }

  String _baselineSubtitle(BaselineStatus? s) {
    if (s == null) return 'Not recorded yet';
    final what = s.status == 'declined' ? 'Declined' : 'Completed';
    return '$what on ${formatDate(s.surveyDate)}';
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String actionLabel;
  final bool done;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onTap,
    this.done = false,
  });

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Icon(done ? Icons.check_circle_rounded : icon,
              color: done ? AppColors.normal : AppColors.primary, size: 30),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 15)),
                Text(subtitle,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 13)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          done
              ? OutlinedButton(onPressed: onTap, child: Text(actionLabel))
              : FilledButton(onPressed: onTap, child: Text(actionLabel)),
        ],
      ),
    );
  }
}
