import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../logic/growth_calculator.dart';
import '../models/screening_result.dart';
import '../theme/app_theme.dart';

/// A child's plotted measurement on the chart.
class ChartPoint {
  final double ageMonths;
  final double cm;
  final Color color;
  const ChartPoint(this.ageMonths, this.cm, this.color);
}

/// WHO length/height-for-age chart for one sex, drawn from the same
/// reference data used for the Z-score calculation.
///
/// Curves are drawn at −3, −2, 0 (median), +2 and +3 SD. Below 24 months the
/// recumbent length standard is used, from 24 months the standing height
/// standard — which is why the curves step down by about 0.7 cm at 2 years,
/// exactly as on the printed WHO charts.
///
/// Tap or drag across the chart to read the reference values at any age.
class GrowthChart extends StatefulWidget {
  final Sex sex;
  final int minMonths;
  final int maxMonths;
  final ChartPoint? point;
  final double height;

  const GrowthChart({
    super.key,
    required this.sex,
    this.minMonths = 0,
    this.maxMonths = 60,
    this.point,
    this.height = 320,
  });

  @override
  State<GrowthChart> createState() => _GrowthChartState();
}

class _GrowthChartState extends State<GrowthChart> {
  double? _probeMonth;

  @override
  void didUpdateWidget(covariant GrowthChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sex != widget.sex ||
        oldWidget.minMonths != widget.minMonths ||
        oldWidget.maxMonths != widget.maxMonths) {
      _probeMonth = null;
    }
  }

  void _probe(Offset local, Size size) {
    final plot = _GrowthChartPainter.plotRect(size);
    final t = ((local.dx - plot.left) / plot.width).clamp(0.0, 1.0);
    setState(() {
      _probeMonth =
          widget.minMonths + t * (widget.maxMonths - widget.minMonths);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label:
          'WHO length/height-for-age chart for ${widget.sex.pluralLabel.toLowerCase()}, '
          '${widget.minMonths} to ${widget.maxMonths} months'
          '${widget.point == null ? '' : ', with your child\'s measurement plotted'}',
      child: LayoutBuilder(builder: (context, constraints) {
        final size = Size(constraints.maxWidth, widget.height);
        return GestureDetector(
          onTapDown: (d) => _probe(d.localPosition, size),
          onHorizontalDragStart: (d) => _probe(d.localPosition, size),
          onHorizontalDragUpdate: (d) => _probe(d.localPosition, size),
          child: CustomPaint(
            size: size,
            painter: _GrowthChartPainter(
              sex: widget.sex,
              minMonths: widget.minMonths,
              maxMonths: widget.maxMonths,
              point: widget.point,
              probeMonth: _probeMonth,
            ),
          ),
        );
      }),
    );
  }
}

class _GrowthChartPainter extends CustomPainter {
  final Sex sex;
  final int minMonths;
  final int maxMonths;
  final ChartPoint? point;
  final double? probeMonth;

  _GrowthChartPainter({
    required this.sex,
    required this.minMonths,
    required this.maxMonths,
    required this.point,
    required this.probeMonth,
  });

  static const _zLines = [-3.0, -2.0, 0.0, 2.0, 3.0];
  static const _leftPad = 34.0;
  static const _rightPad = 30.0;
  static const _topPad = 10.0;
  static const _bottomPad = 26.0;

  static Rect plotRect(Size size) => Rect.fromLTRB(
      _leftPad, _topPad, size.width - _rightPad, size.height - _bottomPad);

  static double cmAt(Sex sex, double month, double z, {bool? lengthStd}) {
    final useLength = lengthStd ?? month < 24;
    final ref = GrowthCalculator.referenceAt(
        sex: sex, ageInMonths: month, lengthStandard: useLength);
    return ref.m * (1 + z * ref.s);
  }

  /// Sampled curve segments; split at 24 months where the standard changes.
  List<List<Offset>> _segments(double z) {
    final segs = <List<Offset>>[];
    void addSegment(double from, double to, bool lengthStd) {
      if (to <= from) return;
      final pts = <Offset>[];
      const step = 0.5;
      for (var m = from; m < to; m += step) {
        pts.add(Offset(m, cmAt(sex, m, z, lengthStd: lengthStd)));
      }
      pts.add(Offset(to, cmAt(sex, to, z, lengthStd: lengthStd)));
      segs.add(pts);
    }

    final lo = minMonths.toDouble();
    final hi = maxMonths.toDouble();
    addSegment(lo, math.min(hi, 24), true);
    addSegment(math.max(lo, 24), hi, false);
    return segs;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final plot = plotRect(size);
    final curves = {for (final z in _zLines) z: _segments(z)};

    // Y range from the −3 and +3 curves (plus the child's point).
    var yMin = double.infinity;
    var yMax = -double.infinity;
    for (final seg in [...curves[-3.0]!, ...curves[3.0]!]) {
      for (final p in seg) {
        yMin = math.min(yMin, p.dy);
        yMax = math.max(yMax, p.dy);
      }
    }
    if (point != null) {
      yMin = math.min(yMin, point!.cm);
      yMax = math.max(yMax, point!.cm);
    }
    yMin = ((yMin - 3) / 5).floor() * 5.0;
    yMax = ((yMax + 3) / 5).ceil() * 5.0;

    double x(double month) =>
        plot.left + (month - minMonths) / (maxMonths - minMonths) * plot.width;
    double y(double cm) =>
        plot.bottom - (cm - yMin) / (yMax - yMin) * plot.height;
    Offset toPx(Offset p) => Offset(x(p.dx), y(p.dy));

    // Background bands.
    canvas.save();
    canvas.clipRect(plot);
    void band(double? zLow, double zHigh, Color color) {
      final paint = Paint()..color = color;
      final lows = zLow == null ? null : curves[zLow]!;
      final highs = curves[zHigh]!;
      for (var i = 0; i < highs.length; i++) {
        final path = Path();
        final top = highs[i].map(toPx).toList();
        path.moveTo(top.first.dx, top.first.dy);
        for (final p in top.skip(1)) {
          path.lineTo(p.dx, p.dy);
        }
        if (lows == null) {
          path.lineTo(top.last.dx, plot.bottom);
          path.lineTo(top.first.dx, plot.bottom);
        } else {
          for (final p in lows[i].reversed.map(toPx)) {
            path.lineTo(p.dx, p.dy);
          }
        }
        path.close();
        canvas.drawPath(path, paint);
      }
    }

    band(null, -3, AppColors.severelyStuntedBg);
    band(-3, -2, AppColors.stuntedBg);
    band(-2, 3, AppColors.normalBg);
    canvas.restore();

    // Grid + axes (recessive).
    final gridPaint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;
    final yStep = (yMax - yMin) > 50 ? 10.0 : 5.0;
    for (var v = yMin; v <= yMax + 0.01; v += yStep) {
      canvas.drawLine(Offset(plot.left, y(v)), Offset(plot.right, y(v)),
          gridPaint..color = AppColors.border.withValues(alpha: 0.7));
      _text(canvas, v.toStringAsFixed(0), Offset(plot.left - 6, y(v)),
          align: _Align.right);
    }
    final span = maxMonths - minMonths;
    final xStep = span > 36 ? 6 : 3;
    for (var m = minMonths; m <= maxMonths; m += xStep) {
      final major = span > 36 ? m % 12 == 0 : m % 6 == 0;
      canvas.drawLine(
        Offset(x(m.toDouble()), plot.top),
        Offset(x(m.toDouble()), plot.bottom),
        gridPaint
          ..color = AppColors.border.withValues(alpha: major ? 0.9 : 0.45),
      );
      if (major) {
        _text(canvas, _monthLabel(m, span),
            Offset(x(m.toDouble()), plot.bottom + 6),
            align: _Align.center, baseline: false);
      }
    }
    _text(canvas, 'cm', Offset(plot.left - 6, plot.top - 2),
        align: _Align.right, size: 10);

    // Z-score curves.
    for (final z in _zLines) {
      final color = z == -3
          ? AppColors.severelyStunted
          : z == -2
              ? AppColors.stunted
              : z == 0
                  ? AppColors.normal
                  : AppColors.textSecondary.withValues(alpha: 0.7);
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = z == 0 || z == -2 || z == -3 ? 2 : 1.5
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round;
      for (final seg in curves[z]!) {
        final path = Path();
        final pts = seg.map(toPx).toList();
        path.moveTo(pts.first.dx, pts.first.dy);
        for (final p in pts.skip(1)) {
          path.lineTo(p.dx, p.dy);
        }
        canvas.drawPath(path, paint);
      }
      final end = curves[z]!.last.last;
      _text(
        canvas,
        z == 0 ? '0' : (z > 0 ? '+${z.toInt()}' : '−${z.abs().toInt()}'),
        Offset(plot.right + 5, y(end.dy)),
        align: _Align.left,
        color: AppColors.textSecondary,
        bold: true,
      );
    }

    // Probe crosshair + tooltip.
    if (probeMonth != null) {
      final px = x(probeMonth!);
      canvas.drawLine(
        Offset(px, plot.top),
        Offset(px, plot.bottom),
        Paint()
          ..color = AppColors.textPrimary.withValues(alpha: 0.5)
          ..strokeWidth = 1,
      );
      final lines = [
        'Age: ${_ageText(probeMonth!)}',
        'Average: ${cmAt(sex, probeMonth!, 0).toStringAsFixed(1)} cm',
        'Too short below: ${cmAt(sex, probeMonth!, -2).toStringAsFixed(1)} cm',
        'Much too short below: ${cmAt(sex, probeMonth!, -3).toStringAsFixed(1)} cm',
      ];
      _tooltip(canvas, plot, px, lines);
    }

    // The child's point, ringed with the surface color so it separates
    // from the curves underneath.
    if (point != null &&
        point!.ageMonths >= minMonths &&
        point!.ageMonths <= maxMonths) {
      final c = Offset(x(point!.ageMonths), y(point!.cm));
      canvas.drawCircle(c, 9, Paint()..color = Colors.white);
      canvas.drawCircle(c, 7, Paint()..color = point!.color);
    }
  }

  String _monthLabel(int m, int span) {
    if (m == 0) return 'Birth';
    if (span > 36) return m % 12 == 0 ? '${m ~/ 12} yr' : '${m}m';
    return '${m}m';
  }

  String _ageText(double months) {
    final whole = months.floor();
    if (whole < 12) return '$whole month${whole == 1 ? '' : 's'}';
    final y = whole ~/ 12;
    final m = whole % 12;
    return '$y yr${y == 1 ? '' : 's'}${m == 0 ? '' : ' $m mo'}';
  }

  void _tooltip(Canvas canvas, Rect plot, double px, List<String> lines) {
    final painters = [
      for (var i = 0; i < lines.length; i++)
        TextPainter(
          text: TextSpan(
            text: lines[i],
            style: TextStyle(
              fontSize: 11.5,
              color: Colors.white,
              fontWeight: i == 0 ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout(),
    ];
    final w = painters.map((p) => p.width).reduce(math.max) + 16;
    final h = painters.fold<double>(0, (a, p) => a + p.height + 2) + 12;
    var left = px + 10;
    if (left + w > plot.right) left = px - 10 - w;
    left = left.clamp(plot.left, plot.right - w);
    final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, plot.top + 4, w, h), const Radius.circular(8));
    canvas.drawRRect(
        rect, Paint()..color = AppColors.textPrimary.withValues(alpha: 0.92));
    var dy = plot.top + 10;
    for (final p in painters) {
      p.paint(canvas, Offset(left + 8, dy));
      dy += p.height + 2;
    }
  }

  void _text(
    Canvas canvas,
    String text,
    Offset anchor, {
    _Align align = _Align.left,
    bool baseline = true,
    double size = 10.5,
    Color color = AppColors.textSecondary,
    bool bold = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: size,
          color: color,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    var dx = anchor.dx;
    if (align == _Align.right) dx -= tp.width;
    if (align == _Align.center) dx -= tp.width / 2;
    final dy = baseline ? anchor.dy - tp.height / 2 : anchor.dy;
    tp.paint(canvas, Offset(dx, dy));
  }

  @override
  bool shouldRepaint(covariant _GrowthChartPainter old) =>
      old.sex != sex ||
      old.minMonths != minMonths ||
      old.maxMonths != maxMonths ||
      old.point != point ||
      old.probeMonth != probeMonth;
}

enum _Align { left, right, center }

/// Legend shown under every growth chart, so identity never relies on
/// color alone.
class GrowthChartLegend extends StatelessWidget {
  final bool showChild;
  final String stuntingLineLabel;
  const GrowthChartLegend({
    super.key,
    this.showChild = false,
    this.stuntingLineLabel = 'Stunting line (−2)',
  });

  @override
  Widget build(BuildContext context) {
    Widget item(Widget swatch, String label) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            swatch,
            const SizedBox(width: 6),
            Flexible(
              child: Text(label,
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textSecondary)),
            ),
          ],
        );
    Widget line(Color c) => Container(
        width: 16,
        height: 3,
        decoration:
            BoxDecoration(color: c, borderRadius: BorderRadius.circular(2)));
    Widget box(Color c, Color border) => Container(
        width: 14,
        height: 14,
        decoration: BoxDecoration(
            color: c,
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: border.withValues(alpha: 0.4))));

    return Wrap(
      spacing: 14,
      runSpacing: 6,
      children: [
        item(line(AppColors.normal), 'Normal'),
        item(line(AppColors.stunted), stuntingLineLabel),
        item(line(AppColors.severelyStunted), 'Severe stunting line'),
        item(box(AppColors.normalBg, AppColors.normal), 'Growing well'),
        item(box(AppColors.stuntedBg, AppColors.stunted), 'Too short'),
        item(box(AppColors.severelyStuntedBg, AppColors.severelyStunted),
            'Much too short'),
        if (showChild)
          item(
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.textPrimary,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
            'The dot is your child. Tap the chart to read it.',
          ),
      ],
    );
  }
}
