import 'package:flutter/material.dart';

import '../../online/online_gate.dart';
import '../../online/session.dart';
import '../../theme/app_theme.dart';
import '../../widgets/brand.dart';
import '../../widgets/common.dart';
import 'guide_home_screen.dart';
import 'participant_home_screen.dart';
import 'sign_in_screen.dart';

/// Entry point for the programme's online features: mothers answering
/// their check-in questions, and guides running the baseline survey.
/// Nothing here opens without an internet connection.
class SurveysScreen extends StatelessWidget {
  const SurveysScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = OnlineSession.instance;
    return Scaffold(
      appBar: AppBar(toolbarHeight: 64, title: const BrandTitle('Surveys')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: session,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              const PageHero(
                title: 'Programme surveys',
                text: 'For mothers enrolled in the Zero Stunting programme '
                    'and the guides who support them.',
              ),
              const SizedBox(height: 14),
              const InfoBanner(
                icon: Icons.wifi_rounded,
                text: 'You need internet to open surveys. Answers go straight '
                    'to the Food for Thought team and are not stored on this '
                    'phone.',
                color: AppColors.accentDark,
                background: AppColors.accentLight,
              ),
              const SizedBox(height: 22),
              if (session.isSignedIn) ...[
                _ContinueCard(session: session),
              ] else ...[
                const AccentHeading('Who is using the app?'),
                _EntryCard(
                  icon: Icons.pregnant_woman_rounded,
                  title: 'I am a mother in the programme',
                  text: 'Answer your check-in questions about your health, '
                      'your baby and your home.',
                  onTap: () => openWhenOnline(context,
                      (_) => const SignInScreen(kind: SignInKind.participant)),
                ),
                const SizedBox(height: 12),
                _EntryCard(
                  icon: Icons.assignment_ind_rounded,
                  title: 'I am a guide',
                  text: 'Record baseline enrolment surveys and help mothers '
                      'with their check-in questions.',
                  color: AppColors.accentDark,
                  onTap: () => openWhenOnline(context,
                      (_) => const SignInScreen(kind: SignInKind.guide)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ContinueCard extends StatelessWidget {
  final OnlineSession session;
  const _ContinueCard({required this.session});

  @override
  Widget build(BuildContext context) {
    final guide = session.isGuide;
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(guide ? 'Signed in as a guide' : 'Signed in',
              style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 4),
          Text(session.displayName ?? '',
              style: Theme.of(context).textTheme.titleLarge),
          if (session.detail != null)
            Text(session.detail!,
                style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              icon: const Icon(Icons.arrow_forward_rounded),
              label: Text(guide ? 'Open guide tools' : 'Open my check-in'),
              onPressed: () => openWhenOnline(
                  context,
                  (_) => guide
                      ? const GuideHomeScreen()
                      : const ParticipantHomeScreen()),
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Sign out'),
              onPressed: session.signOut,
            ),
          ),
        ],
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;
  final Color color;
  final VoidCallback onTap;

  const _EntryCard({
    required this.icon,
    required this.title,
    required this.text,
    required this.onTap,
    this.color = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: color, size: 30),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary)),
                    const SizedBox(height: 3),
                    Text(text,
                        style: const TextStyle(
                            fontSize: 13.5,
                            height: 1.35,
                            color: AppColors.textSecondary)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
