import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/screening_result.dart';
import '../theme/app_theme.dart';

/// One child drawn in a [HeightCompareScene].
class SceneChild {
  final double heightCm;
  final String label;

  /// Colour of the height tag above the child's head.
  final Color tagColor;

  /// Body width: 1.0 for a well-nourished child, smaller for a thin one.
  final double bodyWidth;
  final bool smiling;

  const SceneChild({
    required this.heightCm,
    required this.label,
    required this.tagColor,
    this.bodyWidth = 1.0,
    this.smiling = true,
  });
}

/// A dashed horizontal line across the scene at a given height.
class SceneLine {
  final double cm;
  final Color color;
  const SceneLine(this.cm, this.color);
}

/// Children drawn side by side, to the same scale, against a centimetre
/// ruler — so anyone can *see* the height difference without reading a
/// chart. Optional dashed lines mark the stunting cut-offs.
class HeightCompareScene extends StatelessWidget {
  final Sex sex;
  final double ageMonths;
  final List<SceneChild> children;
  final List<SceneLine> lines;
  final double height;

  const HeightCompareScene({
    super.key,
    required this.sex,
    required this.ageMonths,
    required this.children,
    this.lines = const [],
    this.height = 280,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: children
          .map((c) => '${c.label}: ${c.heightCm.toStringAsFixed(0)} cm')
          .join(', '),
      child: Column(
        children: [
          SizedBox(
            height: height,
            width: double.infinity,
            child: TweenAnimationBuilder<double>(
              // Re-run the "grow" animation whenever the picture changes.
              key: ValueKey(Object.hash(sex, ageMonths,
                  Object.hashAll(children.map((c) => c.heightCm)))),
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutBack,
              builder: (context, t, _) => CustomPaint(
                painter: _ScenePainter(
                  sex: sex,
                  ageMonths: ageMonths,
                  kids: children,
                  lines: lines,
                  grow: t,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: _ScenePainter._rulerW),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final c in children)
                  Expanded(
                    child: Text(
                      c.label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: c.tagColor),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScenePainter extends CustomPainter {
  final Sex sex;
  final double ageMonths;
  final List<SceneChild> kids;
  final List<SceneLine> lines;
  final double grow;

  _ScenePainter({
    required this.sex,
    required this.ageMonths,
    required this.kids,
    required this.lines,
    required this.grow,
  });

  static const _rulerW = 34.0;
  static const _ground = 14.0;
  static const _tagSpace = 34.0;

  @override
  void paint(Canvas canvas, Size size) {
    final tallest = [
      ...kids.map((k) => k.heightCm),
      ...lines.map((l) => l.cm),
    ].reduce(math.max);
    final topCm = (tallest / 10).ceil() * 10.0;
    final groundY = size.height - _ground;
    final pxPerCm = (groundY - _tagSpace) / topCm;
    double y(double cm) => groundY - cm * pxPerCm;

    // Ruler.
    final ruler = RRect.fromLTRBR(
        0, y(topCm) - 6, _rulerW - 8, groundY, const Radius.circular(6));
    canvas.drawRRect(ruler, Paint()..color = AppColors.accentLight);
    canvas.drawRRect(
        ruler,
        Paint()
          ..color = AppColors.accent.withValues(alpha: 0.5)
          ..style = PaintingStyle.stroke);
    final tick = Paint()
      ..color = AppColors.accentDark
      ..strokeWidth = 1;
    for (var cm = 0; cm <= topCm; cm += 5) {
      final major = cm % 10 == 0;
      canvas.drawLine(Offset(_rulerW - 8 - (major ? 10 : 5), y(cm.toDouble())),
          Offset(_rulerW - 8, y(cm.toDouble())), tick);
      if (major && cm > 0) {
        _text(canvas, '$cm', Offset(3, y(cm.toDouble())),
            size: 9.5, color: AppColors.accentDark, bold: true);
      }
    }

    // Ground.
    canvas.drawRRect(
      RRect.fromLTRBR(_rulerW - 4, groundY, size.width, groundY + 6,
          const Radius.circular(3)),
      Paint()..color = const Color(0xFFA5D394),
    );

    // Cut-off lines.
    for (final l in lines) {
      _dashed(canvas, Offset(_rulerW - 8, y(l.cm)), Offset(size.width, y(l.cm)),
          l.color);
      canvas.drawCircle(
          Offset(_rulerW - 8, y(l.cm)), 3.5, Paint()..color = l.color);
    }

    // Children, each centred in its own column.
    final colW = (size.width - _rulerW) / kids.length;
    final headRatio = _headRatioFor(ageMonths);
    for (var i = 0; i < kids.length; i++) {
      final k = kids[i];
      final h = k.heightCm * pxPerCm * grow;
      final cx = _rulerW + colW * (i + 0.5);
      paintChild(
        canvas,
        Offset(cx, groundY),
        h,
        sex: sex,
        bodyWidth: k.bodyWidth,
        smiling: k.smiling,
        headRatio: headRatio,
      );
      if (grow > 0.9) {
        _tag(canvas, '${k.heightCm.toStringAsFixed(0)} cm',
            Offset(cx, groundY - h - 16), k.tagColor);
      }
    }
  }

  /// Young children have proportionally bigger heads.
  static double _headRatioFor(double months) {
    final t = ((months - 12) / 48).clamp(0.0, 1.0);
    return 0.25 - 0.06 * t;
  }

  void _dashed(Canvas canvas, Offset a, Offset b, Color color) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    const dash = 7.0, gap = 5.0;
    var x = a.dx;
    while (x < b.dx) {
      canvas.drawLine(
          Offset(x, a.dy), Offset(math.min(x + dash, b.dx), a.dy), paint);
      x += dash + gap;
    }
  }

  void _tag(Canvas canvas, String text, Offset center, Color color) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
            fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final r = RRect.fromRectAndRadius(
      Rect.fromCenter(
          center: center, width: tp.width + 18, height: tp.height + 8),
      const Radius.circular(20),
    );
    canvas.drawRRect(r.shift(const Offset(0, 2)),
        Paint()..color = Colors.black.withValues(alpha: 0.12));
    canvas.drawRRect(r, Paint()..color = color);
    tp.paint(
        canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
  }

  void _text(Canvas canvas, String text, Offset leftMid,
      {double size = 10,
      Color color = AppColors.textSecondary,
      bool bold = false}) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
            fontSize: size,
            color: color,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w400),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(leftMid.dx, leftMid.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _ScenePainter old) =>
      old.grow != grow ||
      old.sex != sex ||
      old.ageMonths != ageMonths ||
      old.kids != kids ||
      old.lines != lines;
}

/// A small standalone child illustration (used in headers and cards).
class ChildFigure extends StatelessWidget {
  final Sex sex;
  final double size;
  final double bodyWidth;
  final bool smiling;
  final double headRatio;

  const ChildFigure({
    super.key,
    required this.sex,
    this.size = 90,
    this.bodyWidth = 1,
    this.smiling = true,
    this.headRatio = 0.22,
  });

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: size * 0.62,
        height: size,
        child: CustomPaint(
          painter: _FigurePainter(sex, bodyWidth, smiling, headRatio),
        ),
      ),
    );
  }
}

class _FigurePainter extends CustomPainter {
  final Sex sex;
  final double bodyWidth;
  final bool smiling;
  final double headRatio;
  _FigurePainter(this.sex, this.bodyWidth, this.smiling, this.headRatio);

  @override
  void paint(Canvas canvas, Size size) {
    paintChild(canvas, Offset(size.width / 2, size.height), size.height * 0.97,
        sex: sex, bodyWidth: bodyWidth, smiling: smiling, headRatio: headRatio);
  }

  @override
  bool shouldRepaint(covariant _FigurePainter old) =>
      old.sex != sex ||
      old.bodyWidth != bodyWidth ||
      old.smiling != smiling ||
      old.headRatio != headRatio;
}

/// Draws a friendly cartoon child standing with feet at [feet] and total
/// height [h] pixels.
void paintChild(
  Canvas canvas,
  Offset feet,
  double h, {
  required Sex sex,
  double bodyWidth = 1,
  bool smiling = true,
  double headRatio = 0.22,
}) {
  if (h <= 4) return;
  final cx = feet.dx;
  final top = feet.dy - h;

  final skin = Paint()..color = AppColors.skin;
  final r = headRatio * h / 2;
  final headC = Offset(cx, top + r);
  final shoulderY = top + 2 * r + 0.02 * h;
  final legLen = h * (0.36 + (0.25 - headRatio) * 1.4);
  final hipY = feet.dy - legLen;
  final footH = 0.035 * h;
  final shoulderW = 0.30 * h * bodyWidth;
  final limb = 0.075 * h * bodyWidth;
  final isGirl = sex == Sex.female;
  final clothes = Paint()
    ..color = isGirl ? AppColors.girlDress : AppColors.boyShirt;

  // Ground shadow.
  canvas.drawOval(
    Rect.fromCenter(
        center: Offset(cx, feet.dy), width: shoulderW * 1.5, height: 0.05 * h),
    Paint()..color = Colors.black.withValues(alpha: 0.12),
  );

  // Legs and feet.
  final legPaint = Paint()
    ..color = AppColors.skin
    ..strokeWidth = limb * 1.15
    ..strokeCap = StrokeCap.round;
  final legDx = 0.07 * h * bodyWidth;
  for (final s in [-1.0, 1.0]) {
    canvas.drawLine(Offset(cx + s * legDx, hipY - 0.02 * h),
        Offset(cx + s * legDx, feet.dy - footH - limb * 0.3), legPaint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx + s * legDx - 0.05 * h + s * 0.015 * h,
            feet.dy - footH * 1.4, 0.10 * h, footH * 1.4),
        Radius.circular(footH),
      ),
      Paint()..color = const Color(0xFF3B2A20),
    );
  }

  // Arms (skin), slightly away from the body.
  final armPaint = Paint()
    ..color = AppColors.skin
    ..strokeWidth = limb
    ..strokeCap = StrokeCap.round;
  final handY = hipY + 0.01 * h;
  for (final s in [-1.0, 1.0]) {
    final from =
        Offset(cx + s * (shoulderW / 2 - limb * 0.2), shoulderY + limb * 0.5);
    final to = Offset(cx + s * (shoulderW / 2 + 0.05 * h), handY);
    canvas.drawLine(from, to, armPaint);
    canvas.drawCircle(to, limb * 0.62, skin);
    // Sleeve.
    final sleeveEnd = Offset.lerp(from, to, 0.35)!;
    canvas.drawLine(
        from,
        sleeveEnd,
        Paint()
          ..color = clothes.color
          ..strokeWidth = limb * 1.25
          ..strokeCap = StrokeCap.round);
  }

  // Body.
  if (isGirl) {
    final hem = hipY + 0.10 * h;
    final flare = shoulderW / 2 + 0.06 * h * bodyWidth;
    final dress = Path()
      ..moveTo(cx - shoulderW / 2, shoulderY + 0.02 * h)
      ..quadraticBezierTo(
          cx - shoulderW / 2, shoulderY - 0.01 * h, cx, shoulderY - 0.005 * h)
      ..quadraticBezierTo(cx + shoulderW / 2, shoulderY - 0.01 * h,
          cx + shoulderW / 2, shoulderY + 0.02 * h)
      ..lineTo(cx + flare, hem - 0.015 * h)
      ..quadraticBezierTo(cx + flare, hem, cx + flare - 0.02 * h, hem)
      ..lineTo(cx - flare + 0.02 * h, hem)
      ..quadraticBezierTo(cx - flare, hem, cx - flare, hem - 0.015 * h)
      ..close();
    canvas.drawPath(dress, clothes);
    // Waist ribbon.
    final ribbonY = top + (hipY - top) * 0.62;
    canvas.drawRect(
      Rect.fromLTRB(cx - shoulderW / 2 - 0.01 * h, ribbonY,
          cx + shoulderW / 2 + 0.01 * h, ribbonY + 0.025 * h),
      Paint()..color = Colors.white.withValues(alpha: 0.75),
    );
  } else {
    // Shorts.
    canvas.drawRRect(
      RRect.fromLTRBR(cx - shoulderW / 2, hipY - 0.06 * h, cx + shoulderW / 2,
          hipY + 0.09 * h, Radius.circular(0.03 * h)),
      Paint()..color = AppColors.boyShorts,
    );
    // Shirt.
    canvas.drawRRect(
      RRect.fromLTRBR(cx - shoulderW / 2, shoulderY - 0.005 * h,
          cx + shoulderW / 2, hipY - 0.02 * h, Radius.circular(0.06 * h)),
      clothes,
    );
    // Stripe.
    canvas.drawRect(
      Rect.fromLTRB(cx - shoulderW / 2, shoulderY + (hipY - shoulderY) * 0.45,
          cx + shoulderW / 2, shoulderY + (hipY - shoulderY) * 0.45 + 0.03 * h),
      Paint()..color = Colors.white.withValues(alpha: 0.6),
    );
  }

  // Neck.
  canvas.drawRect(
      Rect.fromCenter(
          center: Offset(cx, top + 2 * r + 0.005 * h),
          width: r * 0.55,
          height: 0.04 * h),
      Paint()..color = AppColors.skinShade);

  // Hair puffs (girl) sit behind the head.
  final hairPaint = Paint()..color = AppColors.hair;
  if (isGirl) {
    for (final s in [-1.0, 1.0]) {
      canvas.drawCircle(
          Offset(cx + s * r * 0.92, headC.dy - r * 0.62), r * 0.42, hairPaint);
    }
  }

  // Ears + head.
  for (final s in [-1.0, 1.0]) {
    canvas.drawCircle(Offset(cx + s * r * 0.98, headC.dy + r * 0.08), r * 0.2,
        Paint()..color = AppColors.skinShade);
  }
  canvas.drawCircle(headC, r, skin);

  // Hair cap.
  canvas.save();
  canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: headC, radius: r * 1.04)));
  canvas.drawRect(
      Rect.fromLTRB(cx - r * 1.1, headC.dy - r * 1.1, cx + r * 1.1,
          headC.dy - r * (isGirl ? 0.3 : 0.42)),
      hairPaint);
  canvas.restore();

  // Face.
  final eye = Paint()..color = const Color(0xFF1B100B);
  for (final s in [-1.0, 1.0]) {
    canvas.drawCircle(
        Offset(cx + s * r * 0.36, headC.dy + r * 0.08), r * 0.11, eye);
    canvas.drawCircle(Offset(cx + s * r * 0.36 + r * 0.04, headC.dy + r * 0.04),
        r * 0.035, Paint()..color = Colors.white);
  }
  final mouth = Paint()
    ..color = const Color(0xFF4A1E14)
    ..style = PaintingStyle.stroke
    ..strokeWidth = math.max(1.2, r * 0.09)
    ..strokeCap = StrokeCap.round;
  if (smiling) {
    canvas.drawArc(
        Rect.fromCenter(
            center: Offset(cx, headC.dy + r * 0.32),
            width: r * 0.75,
            height: r * 0.5),
        0.15 * math.pi,
        0.7 * math.pi,
        false,
        mouth);
    for (final s in [-1.0, 1.0]) {
      canvas.drawCircle(Offset(cx + s * r * 0.6, headC.dy + r * 0.4), r * 0.16,
          Paint()..color = const Color(0xFFE77C7C).withValues(alpha: 0.45));
    }
  } else {
    canvas.drawLine(Offset(cx - r * 0.2, headC.dy + r * 0.52),
        Offset(cx + r * 0.2, headC.dy + r * 0.52), mouth);
  }
}
