import 'dart:async';

import 'package:flutter/material.dart';

import '../../api_config.dart';
import '../../online/api_client.dart';
import '../../online/models.dart';
import '../../online/online_gate.dart';
import '../../online/session.dart';
import '../../online/survey_back_button.dart';
import '../../theme/app_theme.dart';
import 'baseline_form_screen.dart';
import 'mother_screen.dart';
import 'questionnaire_reader_screen.dart';

/// Guide home: find an enrolled mother, start a baseline for a mother who
/// is not registered yet, or read the baseline questionnaires.
class GuideHomeScreen extends StatefulWidget {
  const GuideHomeScreen({super.key});

  @override
  State<GuideHomeScreen> createState() => _GuideHomeScreenState();
}

class _GuideHomeScreenState extends State<GuideHomeScreen> {
  final _search = TextEditingController();
  Timer? _debounce;
  List<MotherSummary>? _mothers;
  ApiException? _error;
  bool _loading = false;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final request = ++_requestId;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final q = _search.text.trim();
      final data = await OnlineSession.instance.client
          .get(ApiConfig.mothers, query: q.isEmpty ? null : {'q': q}) as List;
      if (!mounted || request != _requestId) return;
      setState(() => _mothers = data
          .map((e) => MotherSummary.fromJson(e as Map<String, dynamic>))
          .toList());
    } on ApiException catch (e) {
      if (!mounted || request != _requestId) return;
      if (handleSignInExpired(context, e)) return;
      setState(() => _error = e);
    } finally {
      if (mounted && request == _requestId) setState(() => _loading = false);
    }
  }

  /// Baseline for a mother who is not in the system: pick the
  /// questionnaire, then fill in her details and answers on one form.
  Future<void> _startNewMother() async {
    final questionnaire = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text('Which baseline questionnaire?',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            ),
            ListTile(
              leading: const Icon(Icons.pregnant_woman_rounded,
                  color: AppColors.primary),
              title: const Text('Module A'),
              subtitle: const Text('She is pregnant'),
              onTap: () => Navigator.pop(context, 'A'),
            ),
            ListTile(
              leading: const Icon(Icons.child_care_rounded,
                  color: AppColors.primary),
              title: const Text('Module B & C'),
              subtitle: const Text('She has a child under 2 years'),
              onTap: () => Navigator.pop(context, 'BC'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (questionnaire == null || !mounted) return;
    final saved = await openWhenOnline<bool>(
        context,
        (_) =>
            BaselineFormScreen(motherId: null, questionnaire: questionnaire));
    if (saved == true && mounted) _load();
  }

  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _load);
  }

  @override
  Widget build(BuildContext context) {
    final session = OnlineSession.instance;
    return Scaffold(
      appBar: AppBar(
        leading: const SurveyBackButton(),
        title: const Text('Guide tools'),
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
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text('Hello, ${session.displayName ?? ''}',
                        style: Theme.of(context).textTheme.titleMedium,
                        overflow: TextOverflow.ellipsis),
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.menu_book_rounded, size: 20),
                    label: const Text('Baseline questions'),
                    onPressed: () => openWhenOnline(
                        context, (_) => const QuestionnaireReaderScreen()),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: TextField(
                controller: _search,
                onChanged: _onSearchChanged,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _load(),
                decoration: InputDecoration(
                  hintText: 'Search name, code, phone or village',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _loading
                      ? const Padding(
                          padding: EdgeInsets.all(14),
                          child: SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2)))
                      : null,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.person_add_alt_1_rounded),
                  label: const Text('New mother — not registered yet'),
                  onPressed: _startNewMother,
                ),
              ),
            ),
            Expanded(child: _body()),
          ],
        ),
      ),
    );
  }

  Widget _body() {
    if (_error != null && _mothers == null) {
      return LoadErrorView(error: _error!, onRetry: _load);
    }
    final mothers = _mothers;
    if (mothers == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (mothers.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('No active mothers match your search.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary)),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemCount: mothers.length + (_error != null ? 1 : 0),
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, i) {
          if (_error != null && i == 0) {
            return Text(_error!.message,
                style: const TextStyle(color: AppColors.severelyStunted));
          }
          final m = mothers[i - (_error != null ? 1 : 0)];
          return _MotherTile(
            mother: m,
            onTap: () async {
              await openWhenOnline(
                  context, (_) => MotherScreen(motherId: m.id));
              if (mounted) _load();
            },
          );
        },
      ),
    );
  }
}

class _MotherTile extends StatelessWidget {
  final MotherSummary mother;
  final VoidCallback onTap;
  const _MotherTile({required this.mother, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final pending = mother.baselineQuestionnaires
        .where((q) => mother.baseline[q] == null)
        .length;
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.primaryLight,
                child: Text(
                    mother.name.isEmpty ? '?' : mother.name[0].toUpperCase(),
                    style: const TextStyle(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w800)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(mother.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 15.5)),
                    Text(
                      [
                        mother.code,
                        if (mother.village?.isNotEmpty ?? false) mother.village!
                      ].join(' · '),
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
              ),
              _StatusChip(
                text: pending == 0 ? 'Baseline done' : 'Baseline due',
                done: pending == 0,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String text;
  final bool done;
  const _StatusChip({required this.text, required this.done});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: done ? AppColors.normalBg : AppColors.stuntedBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text,
          style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: done ? AppColors.normal : AppColors.stunted)),
    );
  }
}
