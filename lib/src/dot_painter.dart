import 'package:flutter/widgets.dart';

import 'dot_canvas.dart';
import 'dot_style.dart';

abstract class DotPainter {
  const DotPainter({required this.dotStyle});

  final DotStyle dotStyle;

  /// Called whenever the widget needs to repaint.
  ///
  /// [size] is in grid units: `Size(columns, rows)`.
  void paint(DotCanvas canvas, Size size);

  bool shouldRepaint(covariant DotPainter oldPainter);
}

/// A widget that delegates its painting to a [DotPainter].
///
/// Analogous to [CustomPaint] in the Flutter framework.
class DotPaint extends StatelessWidget {
  const DotPaint({
    super.key,
    required this.painter,
    this.foregroundPainter,
    this.size = Size.zero,
    this.isComplex = false,
    this.willChange = false,
    this.child,
  });

  final DotPainter painter;
  final DotPainter? foregroundPainter;
  final Size size;
  final bool isComplex;
  final bool willChange;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DotPainterAdapter(painter),
      foregroundPainter: foregroundPainter != null
          ? _DotPainterAdapter(foregroundPainter!)
          : null,
      size: size,
      isComplex: isComplex,
      willChange: willChange,
      child: child,
    );
  }
}

class _DotPainterAdapter extends CustomPainter {
  _DotPainterAdapter(this._painter);

  final DotPainter _painter;

  @override
  void paint(Canvas canvas, Size pixelSize) {
    final style = _painter.dotStyle;
    final gridSize = Size(style.columns.toDouble(), style.rows.toDouble());
    _painter.paint(DotCanvas(canvas, style, pixelSize), gridSize);
  }

  @override
  bool shouldRepaint(_DotPainterAdapter old) =>
      _painter.shouldRepaint(old._painter);
}
