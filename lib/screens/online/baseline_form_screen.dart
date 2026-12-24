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

/// Baseline enrolment questionnaire (Module A, or Module B & C), filled in
/// by a guide with the mother. Saved to the platform on submit; answers are
/// only kept in memory until then.
///
/// Without a [motherId] the form is for a mother who is not registered yet:
/// the guide types her name and basic information, and saving registers
/// her and records the baseline together.
class BaselineFormScreen extends StatefulWidget {
  final int? motherId;
  final String questionnaire; // A | BC
  const BaselineFormScreen(
      {super.key, required this.motherId, required this.questionnaire});

  bool get isNewMother => motherId == null;

  @override
  State<BaselineFormScreen> createState() => _BaselineFormScreenState();
}

class _BaselineFormScreenState extends State<BaselineFormScreen> {
  final _scroll = ScrollController();
  BaselineQuestionnaire? _q;
  BaselineState? _state;
  String _motherName = '';
  ApiException? _loadError;

  final Map<String, String> _info = {};
  final Map<String, String> _answers = {};
  String _childChoice = '';
  String _surveyDate = isoDate(DateTime.now());

  bool _saving = false;
  bool _showMissing = false;
  List<String> _serverErrors = const [];
  String _submissionId = ApiClient.newSubmissionId();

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
      final data =
          await OnlineSession.instance.client.get(ApiConfig.baseline, query: {
        if (!widget.isNewMother) 'mother_id': '${widget.motherId}',
        'q': widget.questionnaire,
      }) as Map<String, dynamic>;
      final q = BaselineQuestionnaire.fromJson(
          data['questionnaire'] as Map<String, dynamic>);
      final state = widget.isNewMother
          ? BaselineState.blank(q, isoDate(DateTime.now()))
          : BaselineState.fromJson(data['state'] as Map<String, dynamic>);
      if (!mounted) return;
      setState(() {
        _q = q;
        _state = state;
        _motherName = widget.isNewMother
            ? 'New mother'
            : (data['mother'] as Map)['name'].toString();
        _info
          ..clear()
          ..addAll(state.info);
        _answers
          ..clear()
          ..addAll(state.answers);
        _childChoice = state.childChoice;
        _surveyDate = state.surveyDate;
      });
    } on ApiException catch (e) {
      if (!mounted || handleSignInExpired(context, e)) return;
      setState(() => _loadError = e);
    }
  }

  SurveyQuestion? get _consent => _q?.consentQuestion;
  bool get _declined => _answers[_consent?.code] == '2';
  bool get _consented => _answers[_consent?.code] == '1';

  ChildSummary? get _selectedChild {
    final id = int.tryParse(_childChoice);
    if (id == null) return null;
    for (final c in _state?.children ?? const <ChildSummary>[]) {
      if (c.id == id) return c;
    }
    return null;
  }

  List<String> _clientCheck() {
    final errors = <String>[];
    if (_consent != null && !_consented && !_declined) {
      errors.add('Record whether the participant agrees to take part (Q1).');
    }
    if (widget.isNewMother &&
        (_info['participant_name'] ?? '').trim().isEmpty) {
      errors.add('Enter the participant’s name.');
    }
    if ((_info['participant_tel'] ?? '').trim().isEmpty) {
      errors.add('Participant telephone number is required.');
    }
    if (_consented) {
      var missing = 0;
      for (final s in _q!.sections) {
        for (final q in s.questions) {
          if (q.isYesNo && (_answers[q.code] ?? '').isEmpty) missing++;
        }
      }
      if (missing > 0) {
        errors.add(missing == 1
            ? '1 question has no answer yet (marked in red).'
            : '$missing questions have no answer yet (marked in red).');
      }
    }
    return errors;
  }

  Future<void> _submit() async {
    final local = _clientCheck();
    if (local.isNotEmpty) {
      setState(() {
        _showMissing = true;
        _serverErrors = local;
      });
      _scrollToTop();
      return;
    }

    setState(() {
      _saving = true;
      _serverErrors = const [];
    });
    final info = Map<String, String>.from(_info);
    final child = _selectedChild;
    if (child != null) {
      info['child_name'] = child.name;
      info['child_sex'] = child.sex;
      info['child_dob'] = child.dateOfBirth;
    }
    try {
      final data =
          await OnlineSession.instance.client.post(ApiConfig.baseline, {
        if (widget.isNewMother)
          'new_mother': true
        else
          'mother_id': widget.motherId,
        'q': widget.questionnaire,
        'submission_id': _submissionId,
        'survey_date': _surveyDate,
        'child_choice': _childChoice,
        'info': info,
        'answers': _declined ? {_consent!.code: '2'} : _answers,
      }) as Map<String, dynamic>;
      final result = SubmitResult.fromJson(data);
      _submissionId = ApiClient.newSubmissionId();
      if (!mounted) return;
      setState(() => _saving = false);
      await _showSaved(result);
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted || handleSignInExpired(context, e)) return;
      if (e.isOffline) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('No internet connection. Your answers are still here '
              '— press Submit again when you are connected.'),
          duration: Duration(seconds: 6),
        ));
      } else {
        setState(
            () => _serverErrors = e.errors.isEmpty ? [e.message] : e.errors);
        _scrollToTop();
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _showSaved(SubmitResult result) {
    final declined = result.status == 'declined';
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(declined ? Icons.info_rounded : Icons.check_circle_rounded,
            color: declined ? AppColors.stunted : AppColors.normal, size: 44),
        title: Text(declined ? 'Interview ended' : 'Baseline saved'),
        content: Text(declined
            ? 'The participant did not agree to take part. Only her answer to '
                'Q1 was saved.'
            : [
                'The questionnaire was sent to the Food for Thought team.',
                ...result.messages
              ].join('\n\n')),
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
    final q = _q;
    return Scaffold(
      appBar: AppBar(
          leading: const SurveyBackButton(),
          title: Text(
              '${widget.isNewMother ? 'New mother' : 'Baseline'} · ${widget.questionnaire == 'A' ? 'Module A' : 'Module B & C'}')),
      body: SafeArea(
        child: _loadError != null
            ? LoadErrorView(error: _loadError!, onRetry: _load)
            : q == null
                ? const Center(child: CircularProgressIndicator())
                : _form(q),
      ),
    );
  }

  Widget _form(BaselineQuestionnaire q) {
    final consent = q.consentQuestion;
    final saved = _state?.saved;
    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_motherName, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(q.title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDark)),
              const SizedBox(height: 8),
              Text(q.purpose,
                  style: const TextStyle(
                      fontSize: 13.5,
                      height: 1.4,
                      color: AppColors.textSecondary)),
              if (widget.isNewMother) ...[
                const SizedBox(height: 10),
                const InfoBanner(
                  icon: Icons.person_add_alt_1_rounded,
                  text: 'She is not registered yet. Fill in her name and basic '
                      'information; saving registers her, gives her a '
                      'participant ID and records this questionnaire.',
                ),
              ],
              if (saved != null) ...[
                const SizedBox(height: 10),
                InfoBanner(
                  icon: Icons.history_rounded,
                  text: 'Already recorded on ${formatDate(saved.surveyDate)} '
                      '(${saved.status}). Submitting again updates that record.',
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (_serverErrors.isNotEmpty)
          ErrorListCard(
              title: 'Please check the following', errors: _serverErrors),
        const SectionHeading('Basic information'),
        SoftCard(child: Column(children: _infoFields(q))),
        const SizedBox(height: 14),
        InfoBanner(icon: Icons.dialpad_rounded, text: q.instructions),
        for (final section in q.sections) ...[
          if (section.questions.any((x) => x.isConsent) || !_declined) ...[
            SectionHeading(section.title),
            for (final question in section.questions)
              QuestionCard(
                question: question,
                value: _answers[question.code],
                showError: _showMissing && (question.isConsent || _consented),
                onChanged: (v) => setState(() => _answers[question.code] = v),
              ),
          ],
          if (consent != null &&
              _declined &&
              section.questions.any((x) => x.isConsent))
            const InfoBanner(
              icon: Icons.stop_circle_outlined,
              text: 'The participant did not agree. End the interview — the '
                  'remaining questions are skipped and only her answer to Q1 '
                  'will be saved.',
              color: AppColors.severelyStunted,
              background: AppColors.severelyStuntedBg,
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
              : const Icon(Icons.cloud_upload_rounded),
          label: Text(_saving
              ? 'Sending…'
              : (saved == null
                  ? 'Submit questionnaire'
                  : 'Update questionnaire')),
        ),
      ],
    );
  }

  List<Widget> _infoFields(BaselineQuestionnaire q) {
    final widgets = <Widget>[
      _DateInput(
        label: 'Date of baseline survey *',
        value: _surveyDate,
        onChanged: (v) => setState(() => _surveyDate = v),
      ),
    ];

    if (q.key == 'BC' && !widget.isNewMother) {
      final children = _state?.children ?? const <ChildSummary>[];
      widgets.add(_gap(DropdownButtonFormField<String>(
        value: _childChoice.isEmpty ? 'new' : _childChoice,
        isExpanded: true,
        decoration:
            const InputDecoration(labelText: 'Index child (most recent) *'),
        items: [
          for (final c in children)
            DropdownMenuItem(
                value: '${c.id}', child: Text('${c.name} · ${c.code}')),
          const DropdownMenuItem(
              value: 'new', child: Text('New child — add and link to her')),
        ],
        onChanged: (v) => setState(() => _childChoice = v ?? 'new'),
      )));
    }

    final child = _selectedChild;
    for (final f in q.infoFields) {
      if (f.fromChild && child != null) {
        final shown = switch (f.key) {
          'child_name' => child.name,
          'child_sex' => child.sexLabel,
          'child_dob' => formatDate(child.dateOfBirth),
          _ => '',
        };
        widgets.add(_gap(_ReadOnlyField(label: f.label, value: shown)));
        continue;
      }
      widgets.add(_gap(_infoInput(f)));
    }
    return widgets;
  }

  Widget _gap(Widget w) =>
      Padding(padding: const EdgeInsets.only(top: 14), child: w);

  Widget _infoInput(InfoField f) {
    final label = f.required ? '${f.label} *' : f.label;
    final value = _info[f.key] ?? '';
    switch (f.type) {
      case 'readonly':
        // A new mother's name is typed in; her ID is given when saved.
        if (widget.isNewMother && f.key == 'participant_name') {
          return TextFormField(
            initialValue: value,
            textCapitalization: TextCapitalization.words,
            keyboardType: TextInputType.name,
            decoration: InputDecoration(labelText: '${f.label} *'),
            onChanged: (v) => _info[f.key] = v.trim(),
          );
        }
        if (widget.isNewMother && f.key == 'participant_id') {
          return _ReadOnlyField(label: f.label, value: 'Given when saved');
        }
        return _ReadOnlyField(label: f.label, value: value);
      case 'select':
        final values = f.options.map((o) => o.value).toList();
        final hasEmpty = values.contains('');
        return DropdownButtonFormField<String>(
          value: values.contains(value) ? value : (hasEmpty ? '' : null),
          isExpanded: true,
          decoration: InputDecoration(labelText: label),
          hint: const Text('Select…'),
          items: [
            for (final o in f.options)
              DropdownMenuItem(value: o.value, child: Text(o.label)),
          ],
          onChanged: (v) => setState(() => _info[f.key] = v ?? ''),
        );
      case 'date':
        return _DateInput(
          label: label,
          value: value,
          optional: true,
          allowFuture: f.allowFuture,
          onChanged: (v) => setState(() => _info[f.key] = v),
        );
      default:
        return TextFormField(
          key: ValueKey('info-${f.key}-$_childChoice'),
          initialValue: value,
          maxLines: f.type == 'textarea' ? 3 : 1,
          keyboardType: switch (f.type) {
            'number' => const TextInputType.numberWithOptions(decimal: true),
            'tel' => TextInputType.phone,
            'textarea' => TextInputType.multiline,
            _ => TextInputType.text,
          },
          decoration: InputDecoration(labelText: label, helperText: f.hint),
          onChanged: (v) => _info[f.key] = v.trim(),
        );
    }
  }
}

class _ReadOnlyField extends StatelessWidget {
  final String label;
  final String value;
  const _ReadOnlyField({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: AppColors.surfaceMuted,
      ),
      child: Text(value.isEmpty ? '—' : value,
          style: const TextStyle(color: AppColors.textSecondary)),
    );
  }
}

class _DateInput extends StatelessWidget {
  final String label;
  final String value;
  final bool optional;
  final bool allowFuture;
  final ValueChanged<String> onChanged;

  const _DateInput({
    required this.label,
    required this.value,
    required this.onChanged,
    this.optional = false,
    this.allowFuture = false,
  });

  @override
  Widget build(BuildContext context) {
    final parsed = DateTime.tryParse(value);
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () async {
        final now = DateTime.now();
        final picked = await showDatePicker(
          context: context,
          initialDate: parsed ?? now,
          firstDate: DateTime(1950),
          lastDate: allowFuture ? now.add(const Duration(days: 300)) : now,
        );
        if (picked != null) onChanged(isoDate(picked));
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: optional && value.isNotEmpty
              ? IconButton(
                  tooltip: 'Clear',
                  icon: const Icon(Icons.clear_rounded),
                  onPressed: () => onChanged(''),
                )
              : const Icon(Icons.calendar_today_rounded),
        ),
        child: Text(parsed == null ? 'Tap to choose' : formatDate(value),
            style: TextStyle(
                color: parsed == null
                    ? AppColors.textSecondary
                    : AppColors.textPrimary)),
      ),
    );
  }
}
