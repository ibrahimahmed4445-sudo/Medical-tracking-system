import 'dart:math' as math;
import 'package:flutter/material.dart';

/// A small line chart drawn with CustomPaint (no extra packages needed).
/// Supports one or two series (two for blood pressure).
class LineChart extends StatelessWidget {
  final List<double> values;
  final List<double>? values2;
  final Color color;
  final Color? color2;
  final double height;
  final int decimals;

  const LineChart({
    super.key,
    required this.values,
    this.values2,
    required this.color,
    this.color2,
    this.height = 160,
    this.decimals = 0,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _LinePainter(
          values: values,
          values2: values2,
          color: color,
          color2: color2 ?? scheme.tertiary,
          gridColor: scheme.outlineVariant,
          textColor: scheme.onSurfaceVariant,
          decimals: decimals,
        ),
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  final List<double> values;
  final List<double>? values2;
  final Color color;
  final Color color2;
  final Color gridColor;
  final Color textColor;
  final int decimals;

  _LinePainter({
    required this.values,
    required this.values2,
    required this.color,
    required this.color2,
    required this.gridColor,
    required this.textColor,
    required this.decimals,
  });

  void _label(Canvas canvas, String text, Offset offset) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: TextStyle(fontSize: 10, color: textColor)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, offset);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final all = <double>[...values, ...?values2];
    var minV = all.reduce(math.min);
    var maxV = all.reduce(math.max);
    if (minV == maxV) {
      minV -= 1;
      maxV += 1;
    }
    final pad = (maxV - minV) * 0.1;
    minV -= pad;
    maxV += pad;

    const left = 36.0;
    const right = 8.0;
    const top = 8.0;
    const bottom = 8.0;
    final w = size.width - left - right;
    final h = size.height - top - bottom;

    double x(int i) =>
        values.length == 1 ? left + w / 2 : left + w * i / (values.length - 1);
    double y(double v) => top + h * (1 - (v - minV) / (maxV - minV));

    // Grid lines with value labels
    final grid = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var k = 0; k <= 2; k++) {
      final yy = top + h * k / 2;
      canvas.drawLine(Offset(left, yy), Offset(size.width - right, yy), grid);
      final val = maxV - (maxV - minV) * k / 2;
      _label(canvas, val.toStringAsFixed(decimals), Offset(0, yy - 6));
    }

    void drawSeries(List<double> v, Color c) {
      final line = Paint()
        ..color = c
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round;
      final dot = Paint()..color = c;
      final path = Path();
      for (var i = 0; i < v.length; i++) {
        final p = Offset(x(i), y(v[i]));
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      canvas.drawPath(path, line);
      for (var i = 0; i < v.length; i++) {
        canvas.drawCircle(Offset(x(i), y(v[i])), 3.5, dot);
      }
    }

    drawSeries(values, color);
    final second = values2;
    if (second != null && second.length == values.length) {
      drawSeries(second, color2);
    }
  }

  @override
  bool shouldRepaint(covariant _LinePainter old) => true;
}
