import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'api_client.dart';
import 'session.dart';

/// Opens an online-only screen, but only after confirming the platform can
/// be reached. Without internet the screen does not open; the person sees
/// why and can try again.
Future<T?> openWhenOnline<T>(BuildContext context, WidgetBuilder builder,
    {OnlineSession? session}) async {
  final client = (session ?? OnlineSession.instance).client;
  final navigator = Navigator.of(context);

  while (true) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _CheckingDialog(),
    );
    final online = await client.ping();
    navigator.pop(); // close "checking" dialog
    if (!context.mounted) return null;

    if (online) {
      return navigator.push<T>(MaterialPageRoute(builder: builder));
    }
    final retry = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => const _OfflineSheet(),
    );
    if (retry != true || !context.mounted) return null;
  }
}

class _CheckingDialog extends StatelessWidget {
  const _CheckingDialog();

  @override
  Widget build(BuildContext context) {
    return const PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(
          children: [
            SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(strokeWidth: 3)),
            SizedBox(width: 18),
            Expanded(child: Text('Checking your internet connection…')),
          ],
        ),
      ),
    );
  }
}

class _OfflineSheet extends StatelessWidget {
  const _OfflineSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded,
                size: 52, color: AppColors.stunted),
            const SizedBox(height: 12),
            Text('You need internet for this',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center),
            const SizedBox(height: 8),
            const Text(
              'Surveys and questionnaires are sent straight to the Food for '
              'Thought team, so they only open when the phone is connected. '
              'Turn on mobile data or Wi-Fi, then try again.\n\n'
              'The growth check, charts and tips still work without internet.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 14.5, height: 1.45, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => Navigator.pop(context, true),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try again'),
              ),
            ),
            TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Not now')),
          ],
        ),
      ),
    );
  }
}

/// Full-page message when loading fails, with a retry button.
class LoadErrorView extends StatelessWidget {
  final ApiException error;
  final VoidCallback onRetry;
  const LoadErrorView({super.key, required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
                error.isOffline
                    ? Icons.wifi_off_rounded
                    : Icons.error_outline_rounded,
                size: 52,
                color: AppColors.stunted),
            const SizedBox(height: 12),
            Text(error.isOffline ? 'No internet connection' : 'Could not load',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(error.message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 14.5, color: AppColors.textSecondary)),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Handles an expired sign-in anywhere in the online screens: forget the
/// session and return to the Surveys tab.
bool handleSignInExpired(BuildContext context, ApiException e) {
  if (e.failure != ApiFailure.unauthorised) return false;
  OnlineSession.instance.clear();
  final messenger = ScaffoldMessenger.of(context);
  Navigator.of(context).popUntil((route) => route.isFirst);
  messenger.showSnackBar(SnackBar(content: Text(e.message)));
  return true;
}
