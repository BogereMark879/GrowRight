import 'package:flutter/material.dart';

import '../models/screening_result.dart';
import '../theme/app_theme.dart';

/// Colors and icon that represent a WHO classification everywhere in the
/// app, so a parent can learn the color language once. Color is always
/// paired with an icon and a text label, never used alone.
class ClassificationStyle {
  final Color color;
  final Color background;
  final IconData icon;
  const ClassificationStyle(this.color, this.background, this.icon);

  factory ClassificationStyle.of(GrowthClassification c) {
    switch (c) {
      case GrowthClassification.severelyStunted:
        return const ClassificationStyle(AppColors.severelyStunted,
            AppColors.severelyStuntedBg, Icons.priority_high_rounded);
      case GrowthClassification.stunted:
        return const ClassificationStyle(AppColors.stunted, AppColors.stuntedBg,
            Icons.trending_down_rounded);
      case GrowthClassification.normal:
        return const ClassificationStyle(
            AppColors.normal, AppColors.normalBg, Icons.check_rounded);
    }
  }
}

class SectionLabel extends StatelessWidget {
  final String text;
  final String? helper;
  const SectionLabel(this.text, {super.key, this.helper});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: const TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary),
          ),
          if (helper != null) ...[
            const SizedBox(height: 3),
            Text(helper!,
                style: const TextStyle(
                    fontSize: 13.5, color: AppColors.textSecondary)),
          ],
        ],
      ),
    );
  }
}

/// Section heading with an accent bar, used on content-heavy screens.
class AccentHeading extends StatelessWidget {
  final String text;
  const AccentHeading(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 20,
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.titleLarge),
          ),
        ],
      ),
    );
  }
}

/// Large, tappable choice tile (sex, measuring position…).
class ChoiceTile extends StatelessWidget {
  final String label;
  final String? caption;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const ChoiceTile({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.caption,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.primaryLight : AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: selected ? AppColors.primary : AppColors.border,
                width: selected ? 2.2 : 1),
            boxShadow: selected ? null : AppColors.softShadow,
          ),
          child: Column(
            children: [
              Icon(icon,
                  color: selected
                      ? AppColors.primaryDark
                      : AppColors.textSecondary,
                  size: 32),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: selected
                      ? AppColors.primaryDark
                      : AppColors.textSecondary,
                ),
              ),
              if (caption != null) ...[
                const SizedBox(height: 2),
                Text(
                  caption!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 11.5, color: AppColors.textSecondary),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class InfoBanner extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  final Color background;

  const InfoBanner({
    super.key,
    required this.icon,
    required this.text,
    this.color = AppColors.primaryDark,
    this.background = AppColors.primaryLight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
                style: TextStyle(color: color, height: 1.4, fontSize: 13.5)),
          ),
        ],
      ),
    );
  }
}

class BulletRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color iconColor;
  const BulletRow(this.icon, this.text,
      {super.key, this.iconColor = AppColors.primary});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: iconColor),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text,
                style: const TextStyle(
                    fontSize: 14.5, color: AppColors.textPrimary, height: 1.4)),
          ),
        ],
      ),
    );
  }
}

/// White rounded panel with a soft shadow — the main building block of
/// every page, so content floats above the light-green background.
class SoftCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  const SoftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color = AppColors.surface,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.softShadow,
      ),
      child: child,
    );
  }
}

/// A simple action with a large coloured picture-icon, for readers who
/// rely on pictures more than words.
class ActionStep extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? text;
  final Color color;
  const ActionStep({
    super.key,
    required this.icon,
    required this.title,
    this.text,
    this.color = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          height: 1.3)),
                  if (text != null) ...[
                    const SizedBox(height: 3),
                    Text(text!,
                        style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                            height: 1.4)),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Colourful gradient banner at the top of a page with a short, friendly
/// headline and an optional picture on the right.
class PageHero extends StatelessWidget {
  final String title;
  final String text;
  final Widget? picture;
  final List<Color> colors;

  const PageHero({
    super.key,
    required this.title,
    required this.text,
    this.picture,
    this.colors = const [AppColors.primary, Color(0xFF2F9A5A)],
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 14, 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: colors.first.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.2)),
                const SizedBox(height: 6),
                Text(text,
                    style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.92),
                        height: 1.4)),
              ],
            ),
          ),
          if (picture != null) ...[const SizedBox(width: 8), picture!],
        ],
      ),
    );
  }
}
