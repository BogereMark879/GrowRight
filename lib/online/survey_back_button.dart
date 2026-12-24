import 'package:flutter/material.dart';

/// The back arrow used on every screen opened from the Surveys tab, so they
/// all look the same. Shows nothing on a screen with nowhere to go back to.
class SurveyBackButton extends StatelessWidget {
  const SurveyBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    if (!(ModalRoute.of(context)?.canPop ?? false)) {
      return const SizedBox.shrink();
    }
    return IconButton(
      icon: const Icon(Icons.arrow_back_ios_new_rounded),
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      onPressed: () => Navigator.maybePop(context),
    );
  }
}
