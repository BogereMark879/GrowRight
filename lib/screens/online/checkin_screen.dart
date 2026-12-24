import 'package:flutter/material.dart';

import '../../api_config.dart';
import '../../online/api_client.dart';
import '../../online/format.dart';
import '../../online/models.dart';
import '../../online/online_gate.dart';
import '../../online/question_widgets.dart';
import '../../online/session.dart';
import '../../online/survey_back_button.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

/// The twice-monthly monitoring questions (the same questions as the IVR
/// call). A mother answers them herself, or a guide asks them with her
/// ([motherId] set). Saved to the platform on submit.
class CheckInScreen extends StatefulWidget {
  /// Set when a guide runs the check-in; null when the mother is signed in.
  final int? motherId;
  const CheckInScreen({super.key, this.motherId});

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> {
  final _scroll = ScrollController();
  MonitoringData? _data;
  ApiException? _loadError;

  MonitoringModule? _module;
  int? _childId;
  String? _consent; // Yes | No
  final Map<String, String> _answers = {};

  bool _saving = false;
  bool _showMissing = false;
  List<String> _errors = const [];
  String _submissionId = ApiClient.newSubmissionId();

  bool get _isGuide => widget.motherId != null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loadError = null);
    try {
      final raw = await OnlineSession.instance.client.get(ApiConfig.monitoring,
          query: _isGuide ? {'mother_id': '${widget.motherId}'} : null);
      final data = MonitoringData.fromJson(raw as Map<String, dynamic>);
      if (!mounted) return;
      setState(() {
        _data = data;
        if (data.modules.length == 1) _selectModule(data.modules.first);
      });
    } on ApiException catch (e) {
      if (!mounted || handleSignInExpired(context, e)) return;
      setState(() => _loadError = e);
    }
  }

  void _selectModule(MonitoringModule m) {
    _module = m;
    _answers.clear();
    _showMissing = false;
    _errors = const [];
    final children = _data?.children ?? const <ChildSummary>[];
    _childId = m.usesChild && children.isNotEmpty ? children.first.id : null;
  }

  List<String> _check() {
    final m = _module;
    if (m == null) return ['Choose which questions to answer.'];
    final errors = <String>[];
    if (m.usesChild &&
        (_data?.children.isNotEmpty ?? false) &&
        _childId == null) {
      errors.add('Choose which child the answers are about.');
    }
    if (_consent == null) {
      errors.add('Please say whether you agree to answer today’s questions.');
    }
    if (_consent == 'Yes') {
      final missing = m.sections
          .expand((s) => s.questions)
          .where((q) => q.isYesNo && (_answers[q.code] ?? '').isEmpty)
          .length;
      if (missing > 0) {
        errors.add(missing == 1
            ? '1 question has no answer yet (marked in red).'
            : '$missing questions have no answer yet (marked in red).');
      }
    }
    return errors;
  }

  Future<void> _submit() async {
    final local = _check();
    if (local.isNotEmpty) {
      setState(() {
        _showMissing = true;
        _errors = local;
      });
      _scrollToTop();
      return;
    }
    setState(() {
      _saving = true;
      _errors = const [];
    });
    try {
      final raw =
          await OnlineSession.instance.client.post(ApiConfig.monitoring, {
        if (_isGuide) 'mother_id': widget.motherId,
        'module': _module!.key,
        if (_childId != null) 'child_id': _childId,
        'consent': _consent,
        'answers': _consent == 'Yes' ? _answers : const <String, String>{},
        'submission_id': _submissionId,
      }) as Map<String, dynamic>;
      _submissionId = ApiClient.newSubmissionId();
      if (!mounted) return;
      setState(() => _saving = false);
      await _showSaved(SubmitResult.fromJson(raw));
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted || handleSignInExpired(context, e)) return;
      if (e.isOffline) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('No internet connection. Your answers are still here '
              '— press Send again when you are connected.'),
          duration: Duration(seconds: 6),
        ));
      } else {
        setState(() => _errors = e.errors.isEmpty ? [e.message] : e.errors);
        _scrollToTop();
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _showSaved(SubmitResult result) {
    final declined = _consent == 'No';
    final lines = <String>[
      declined
          ? 'Thank you. No questions were asked today.'
          : 'Thank you! The answers were sent to the Food for Thought team.',
      if (_isGuide) ...result.messages,
      if (!_isGuide && !declined)
        'If anything needs attention, a member of the team will contact you.',
      if (result.nextCallDate != null)
        'Next check-in: ${formatDate(result.nextCallDate!)}.',
    ];
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.check_circle_rounded,
            color: AppColors.normal, size: 44),
        title: const Text('Sent'),
        content: Text(lines.join('\n\n')),
        actions: [
          FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Done')),
        ],
      ),
    );
  }

  void _scrollToTop() {
    if (_scroll.hasClients) {
      _scroll.animateTo(0,
          duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          leading: const SurveyBackButton(),
          title: const Text('Check-in questions')),
      body: SafeArea(
        child: _loadError != null
            ? LoadErrorView(error: _loadError!, onRetry: _load)
            : _data == null
                ? const Center(child: CircularProgressIndicator())
                : _body(_data!),
      ),
    );
  }

  Widget _body(MonitoringData data) {
    if (data.modules.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
              'No monitoring module is set up for this participant yet. '
              'Please contact the programme team.',
              textAlign: TextAlign.center),
        ),
      );
    }
    final m = _module;
    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(data.motherName,
                  style: Theme.of(context).textTheme.titleLarge),
              if (data.motherCode != null)
                Text(data.motherCode!,
                    style: const TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              Text(
                _isGuide
                    ? 'Read each question to her and tap her answer.'
                    : 'These questions are about the past two weeks. Tap Yes or No for each one.',
                style: const TextStyle(fontSize: 14, height: 1.4),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (_errors.isNotEmpty)
          ErrorListCard(title: 'Please check the following', errors: _errors),
        if (data.modules.length > 1) ...[
          const SectionHeading('Which questions?'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final mod in data.modules)
                ChoiceChip(
                  label: Text(mod.label),
                  selected: m?.key == mod.key,
                  onSelected: (_) => setState(() => _selectModule(mod)),
                ),
            ],
          ),
        ],
        if (m != null) ...[
          if (m.usesChild && data.children.isNotEmpty) ...[
            const SectionHeading('Which child?'),
            for (final c in data.children)
              RadioListTile<int>(
                value: c.id,
                groupValue: _childId,
                onChanged: (v) => setState(() => _childId = v),
                title: Text(c.name),
                subtitle:
                    Text('${c.sexLabel} · ${formatAgeMonths(c.ageMonths)}'),
                contentPadding: EdgeInsets.zero,
              ),
          ],
          const SectionHeading('Before we start'),
          QuestionCard(
            question: SurveyQuestion(
              code: '_consent',
              text: data.consentQuestion,
              type: 'yes_no',
              options: const [
                QuestionOption('Yes', 'Yes', '1'),
                QuestionOption('No', 'No', '2'),
              ],
            ),
            value: _consent,
            showError: _showMissing,
            onChanged: (v) => setState(() => _consent = v),
          ),
          if (_consent == 'No')
            const InfoBanner(
              icon: Icons.info_outline_rounded,
              text: 'That is fine. Press Send to let the team know — no other '
                  'questions will be asked today.',
            ),
          if (_consent == 'Yes')
            for (final section in m.sections) ...[
              SectionHeading(section.title),
              for (final q in section.questions)
                QuestionCard(
                  question: q,
                  value: _answers[q.code],
                  showError: _showMissing,
                  onChanged: (v) => setState(() => _answers[q.code] = v),
                ),
            ],
          const SizedBox(height: 14),
          const OnlineOnlyBanner(),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: _saving ? null : _submit,
            icon: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.5, color: Colors.white))
                : const Icon(Icons.send_rounded),
            label: Text(_saving ? 'Sending…' : 'Send answers'),
          ),
        ],
      ],
    );
  }
}
