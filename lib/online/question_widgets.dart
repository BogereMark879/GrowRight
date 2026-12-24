import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'models.dart';

/// One question with large keypad-style answers (1 = Yes, 2 = No) or a
/// number box, matching the IVR call so guides and mothers see the same.
class QuestionCard extends StatelessWidget {
  final SurveyQuestion question;
  final String? value;
  final ValueChanged<String> onChanged;
  final bool showError;

  const QuestionCard({
    super.key,
    required this.question,
    required this.value,
    required this.onChanged,
    this.showError = false,
  });

  @override
  Widget build(BuildContext context) {
    final missing = showError && question.isYesNo && (value ?? '').isEmpty;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: missing ? AppColors.severelyStunted : AppColors.border,
            width: missing ? 1.6 : 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (question.label.isNotEmpty) ...[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.accentLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(question.label,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.accentDark,
                          fontSize: 13)),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(question.text,
                    style: const TextStyle(
                        fontSize: 15.5,
                        height: 1.4,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary)),
              ),
            ],
          ),
          if (question.hint != null) ...[
            const SizedBox(height: 6),
            Text(question.hint!,
                style: const TextStyle(
                    fontSize: 13, color: AppColors.textSecondary)),
          ],
          const SizedBox(height: 12),
          if (question.isYesNo)
            YesNoButtons(
                options: question.options, value: value, onChanged: onChanged)
          else
            NumberAnswerField(
                key: ValueKey('num-${question.code}'),
                initial: value ?? '',
                onChanged: onChanged),
          if (missing) ...[
            const SizedBox(height: 8),
            const Text('Please answer this question.',
                style: TextStyle(
                    color: AppColors.severelyStunted,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
          ],
        ],
      ),
    );
  }
}

class YesNoButtons extends StatelessWidget {
  final List<QuestionOption> options;
  final String? value;
  final ValueChanged<String> onChanged;

  const YesNoButtons(
      {super.key,
      required this.options,
      required this.value,
      required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < options.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(child: _answerButton(options[i])),
        ],
      ],
    );
  }

  Widget _answerButton(QuestionOption option) {
    final selected = value == option.value;
    final isNo = option.label.toLowerCase() == 'no';
    final color = isNo ? AppColors.stunted : AppColors.primary;
    return Semantics(
      button: true,
      selected: selected,
      label: option.label,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => onChanged(option.value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          height: 50,
          decoration: BoxDecoration(
            color: selected ? color : AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: selected ? color : AppColors.border, width: 1.4),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (option.key != null)
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: selected
                        ? Colors.white.withValues(alpha: 0.25)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Text(option.key!,
                      style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: selected ? Colors.white : color)),
                ),
              Text(option.label,
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: selected ? Colors.white : AppColors.textPrimary)),
            ],
          ),
        ),
      ),
    );
  }
}

class NumberAnswerField extends StatefulWidget {
  final String initial;
  final ValueChanged<String> onChanged;
  final bool decimal;
  const NumberAnswerField(
      {super.key,
      required this.initial,
      required this.onChanged,
      this.decimal = true});

  @override
  State<NumberAnswerField> createState() => _NumberAnswerFieldState();
}

class _NumberAnswerFieldState extends State<NumberAnswerField> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      keyboardType: TextInputType.numberWithOptions(decimal: widget.decimal),
      decoration: const InputDecoration(hintText: 'Enter a number'),
      onChanged: (v) => widget.onChanged(v.trim()),
    );
  }
}

class SectionHeading extends StatelessWidget {
  final String text;
  const SectionHeading(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 14, 2, 10),
      child: Text(text,
          style: const TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryDark)),
    );
  }
}

/// Server-side validation messages shown at the top of a form.
class ErrorListCard extends StatelessWidget {
  final String title;
  final List<String> errors;
  const ErrorListCard({super.key, required this.title, required this.errors});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.severelyStuntedBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColors.severelyStunted)),
          for (final e in errors.take(8))
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text('• $e',
                  style: const TextStyle(
                      color: AppColors.severelyStunted, height: 1.35)),
            ),
          if (errors.length > 8)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text('…and ${errors.length - 8} more.',
                  style: const TextStyle(color: AppColors.severelyStunted)),
            ),
        ],
      ),
    );
  }
}

/// Banner reminding the person that answers go to the server and are not
/// kept on the phone.
class OnlineOnlyBanner extends StatelessWidget {
  const OnlineOnlyBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.accentLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        children: [
          Icon(Icons.wifi_rounded, color: AppColors.accentDark, size: 20),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Answers are sent to the Food for Thought team when you press '
              'Submit. Stay connected until you see the confirmation.',
              style: TextStyle(
                  color: AppColors.accentDark, fontSize: 13, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}
