import 'package:flutter/material.dart';

import '../../online/api_client.dart';
import '../../online/session.dart';
import '../../online/survey_back_button.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'guide_home_screen.dart';
import 'participant_home_screen.dart';

/// Sign-in for mothers (their name only) and guides (platform username +
/// password).
class SignInScreen extends StatefulWidget {
  final SignInKind kind;
  const SignInScreen({super.key, required this.kind});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _first = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _hidePassword = true;
  String? _error;

  /// Mothers sharing the typed name; she picks hers before signing in.
  List<ParticipantChoice>? _choices;
  int? _chosenId;

  bool get _isGuide => widget.kind == SignInKind.guide;

  @override
  void dispose() {
    _first.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_choices != null && _chosenId == null) {
      setState(() => _error = 'Choose which one is you.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final session = OnlineSession.instance;
    try {
      if (_isGuide) {
        await session.signInGuide(_first.text, _password.text);
      } else {
        final choices =
            await session.signInParticipant(_first.text, motherId: _chosenId);
        if (choices != null) {
          setState(() {
            _choices = choices;
            _chosenId = null;
          });
          return;
        }
      }
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(
          builder: (_) => _isGuide
              ? const GuideHomeScreen()
              : const ParticipantHomeScreen()));
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          leading: const SurveyBackButton(),
          title: Text(_isGuide ? 'Guide sign-in' : 'Mother sign-in')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              Text(
                _isGuide
                    ? 'Use the username and password of your Food for '
                        'Thought platform account.'
                    : 'Enter your name as it was written when you joined '
                        'the programme.',
                style: const TextStyle(
                    fontSize: 15, height: 1.45, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _first,
                textInputAction:
                    _isGuide ? TextInputAction.next : TextInputAction.done,
                onFieldSubmitted: _isGuide ? null : (_) => _submit(),
                // A different name means a different person: start over.
                onChanged: _isGuide
                    ? null
                    : (_) {
                        if (_choices != null) {
                          setState(() {
                            _choices = null;
                            _chosenId = null;
                          });
                        }
                      },
                textCapitalization: _isGuide
                    ? TextCapitalization.none
                    : TextCapitalization.words,
                autocorrect: false,
                keyboardType:
                    _isGuide ? TextInputType.text : TextInputType.name,
                decoration: InputDecoration(
                  labelText: _isGuide ? 'Username' : 'Your full name',
                  hintText: _isGuide ? null : 'e.g. Nakato Sarah',
                  prefixIcon: const Icon(Icons.person_outline_rounded),
                ),
                validator: (v) {
                  final value = v?.trim() ?? '';
                  if (value.isEmpty) {
                    return _isGuide
                        ? 'Enter your username.'
                        : 'Enter your name.';
                  }
                  if (!_isGuide && value.length < 2) {
                    return 'Enter your full name.';
                  }
                  return null;
                },
              ),
              if (_isGuide) ...[
                const SizedBox(height: 14),
                TextFormField(
                  controller: _password,
                  obscureText: _hidePassword,
                  keyboardType: TextInputType.visiblePassword,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  autocorrect: false,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      tooltip:
                          _hidePassword ? 'Show password' : 'Hide password',
                      icon: Icon(_hidePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined),
                      onPressed: () =>
                          setState(() => _hidePassword = !_hidePassword),
                    ),
                  ),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Enter your password.' : null,
                ),
              ],
              if (_choices != null) ...[
                const SizedBox(height: 18),
                const Text(
                    'More than one mother has this name. Which one is you?',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary)),
                const SizedBox(height: 6),
                for (final c in _choices!)
                  RadioListTile<int>(
                    value: c.id,
                    groupValue: _chosenId,
                    onChanged: (v) => setState(() => _chosenId = v),
                    title: Text(c.label),
                    contentPadding: EdgeInsets.zero,
                  ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 16),
                InfoBanner(
                  icon: Icons.error_outline_rounded,
                  text: _error!,
                  color: AppColors.severelyStunted,
                  background: AppColors.severelyStuntedBg,
                ),
              ],
              const SizedBox(height: 22),
              FilledButton(
                onPressed: _busy ? null : _submit,
                child: _busy
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.5, color: Colors.white))
                    : Text(_choices != null ? 'Continue' : 'Sign in'),
              ),
              const SizedBox(height: 16),
              const Text(
                'You stay signed in only while the app is open.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
