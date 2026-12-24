import 'package:flutter/material.dart';

import '../../api_config.dart';
import '../../online/api_client.dart';
import '../../online/models.dart';
import '../../online/online_gate.dart';
import '../../online/session.dart';
import '../../online/survey_back_button.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

/// Read-only view of the baseline questionnaires, so a guide can prepare
/// or follow along. Loaded from the platform each time it is opened.
class QuestionnaireReaderScreen extends StatelessWidget {
  const QuestionnaireReaderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          leading: const SurveyBackButton(),
          title: const Text('Baseline questionnaires'),
          bottom: const TabBar(tabs: [
            Tab(text: 'Module A'),
            Tab(text: 'Module B & C'),
          ]),
        ),
        body: const TabBarView(children: [
          _QuestionnaireView(questionnaire: 'A'),
          _QuestionnaireView(questionnaire: 'BC'),
        ]),
      ),
    );
  }
}

class _QuestionnaireView extends StatefulWidget {
  final String questionnaire;
  const _QuestionnaireView({required this.questionnaire});

  @override
  State<_QuestionnaireView> createState() => _QuestionnaireViewState();
}

class _QuestionnaireViewState extends State<_QuestionnaireView>
    with AutomaticKeepAliveClientMixin {
  BaselineQuestionnaire? _q;
  ApiException? _error;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final raw = await OnlineSession.instance.client
          .get(ApiConfig.baseline, query: {'q': widget.questionnaire});
      if (mounted) {
        setState(() => _q = BaselineQuestionnaire.fromJson((raw
            as Map<String, dynamic>)['questionnaire'] as Map<String, dynamic>));
      }
    } on ApiException catch (e) {
      if (!mounted || handleSignInExpired(context, e)) return;
      setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (_error != null) return LoadErrorView(error: _error!, onRetry: _load);
    final q = _q;
    if (q == null) return const Center(child: CircularProgressIndicator());

    const small =
        TextStyle(fontSize: 14, height: 1.4, color: AppColors.textSecondary);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        Text(q.title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 6),
        Text('Purpose: ${q.purpose}', style: small),
        const SizedBox(height: 16),
        const AccentHeading('Basic information'),
        SoftCard(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final f in q.infoFields)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text('• ${f.label}',
                      style: const TextStyle(fontSize: 14.5)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        InfoBanner(icon: Icons.dialpad_rounded, text: q.instructions),
        for (final s in q.sections) ...[
          const SizedBox(height: 16),
          AccentHeading(s.title),
          SoftCard(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: Column(
              children: [
                for (final question in s.questions)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 40,
                          child: Text(question.label,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.accentDark)),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(question.text,
                                  style: const TextStyle(
                                      fontSize: 14.5, height: 1.35)),
                              Text(
                                  question.isYesNo
                                      ? '1 = Yes · 2 = No'
                                      : (question.hint ?? 'Enter a number'),
                                  style: small.copyWith(fontSize: 12.5)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
