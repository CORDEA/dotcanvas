import 'dart:math' as math;
import 'dart:ui';

import 'dot_style.dart';

class DotCanvas {
  DotCanvas(this._canvas, this._style, this._pixelSize);

  final Canvas _canvas;
  final DotStyle _style;
  final Size _pixelSize;

  double get _cellW => _pixelSize.width / _style.columns;
  double get _cellH => _pixelSize.height / _style.rows;
  double get _dotR => math.min(_cellW, _cellH) * _style.scale / 2;

  Paint _defaultPaint() => Paint()..color = _style.color;

  Paint _asDotPaint(Paint p) => Paint()
    ..color = p.color
    ..shader = p.shader
    ..colorFilter = p.colorFilter
    ..blendMode = p.blendMode
    ..isAntiAlias = p.isAntiAlias
    ..style = PaintingStyle.fill;

  double _strokeW(Paint p) => math.max(1.0, p.strokeWidth);

  void _drawDot(int col, int row, Paint paint) {
    final cx = (col + 0.5) * _cellW;
    final cy = (row + 0.5) * _cellH;
    final r = _dotR;
    switch (_style.shape) {
      case DotShape.circle:
        _canvas.drawCircle(Offset(cx, cy), r, paint);
      case DotShape.square:
        _canvas.drawRect(
          Rect.fromCenter(center: Offset(cx, cy), width: r * 2, height: r * 2),
          paint,
        );
    }
  }

  void _rasterize(bool Function(double gx, double gy) test, Paint paint) {
    for (var j = 0; j < _style.rows; j++) {
      for (var i = 0; i < _style.columns; i++) {
        if (test(i + 0.5, j + 0.5)) _drawDot(i, j, paint);
      }
    }
  }

  static double _distToSegment(double px, double py, Offset a, Offset b) {
    final dx = b.dx - a.dx;
    final dy = b.dy - a.dy;
    final lenSq = dx * dx + dy * dy;
    if (lenSq == 0.0) {
      final ex = px - a.dx;
      final ey = py - a.dy;
      return math.sqrt(ex * ex + ey * ey);
    }
    final t = ((px - a.dx) * dx + (py - a.dy) * dy) / lenSq;
    final tc = t.clamp(0.0, 1.0);
    final projX = a.dx + tc * dx;
    final projY = a.dy + tc * dy;
    final ex = px - projX;
    final ey = py - projY;
    return math.sqrt(ex * ex + ey * ey);
  }

  void drawLine(Offset p1, Offset p2, [Paint? paint]) {
    final resolved = paint ?? _defaultPaint();
    final half = _strokeW(resolved) / 2;
    _rasterize(
      (gx, gy) => _distToSegment(gx, gy, p1, p2) <= half,
      _asDotPaint(resolved),
    );
  }

  void drawRect(Rect rect, [Paint? paint]) {
    final resolved = paint ?? _defaultPaint();
    final p = _asDotPaint(resolved);
    if (resolved.style == PaintingStyle.fill) {
      // Use explicit comparisons — Rect.contains is exclusive of right/bottom.
      _rasterize(
        (gx, gy) =>
            gx >= rect.left &&
            gx <= rect.right &&
            gy >= rect.top &&
            gy <= rect.bottom,
        p,
      );
    } else {
      final sw = _strokeW(resolved);
      final half = sw / 2;
      final outer = rect.inflate(half);
      final hasInner = rect.width > sw && rect.height > sw;
      final inner = hasInner ? rect.deflate(half) : null;
      _rasterize((gx, gy) {
        final o = Offset(gx, gy);
        return outer.contains(o) && (inner == null || !inner.contains(o));
      }, p);
    }
  }

  void drawOval(Rect rect, [Paint? paint]) {
    final rx = rect.width / 2;
    final ry = rect.height / 2;
    if (rx <= 0 || ry <= 0) return;
    final cx = rect.center.dx;
    final cy = rect.center.dy;
    final resolved = paint ?? _defaultPaint();
    final p = _asDotPaint(resolved);

    if (resolved.style == PaintingStyle.fill) {
      _rasterize((gx, gy) {
        final nx = (gx - cx) / rx;
        final ny = (gy - cy) / ry;
        return nx * nx + ny * ny <= 1.0;
      }, p);
    } else {
      final half = _strokeW(resolved) / 2;
      final outerRx = rx + half;
      final outerRy = ry + half;
      final innerRx = rx - half;
      final innerRy = ry - half;
      final hasInner = innerRx > 0 && innerRy > 0;
      _rasterize((gx, gy) {
        final nox = (gx - cx) / outerRx;
        final noy = (gy - cy) / outerRy;
        if (nox * nox + noy * noy > 1.0) return false;
        if (!hasInner) return true;
        final nix = (gx - cx) / innerRx;
        final niy = (gy - cy) / innerRy;
        return nix * nix + niy * niy >= 1.0;
      }, p);
    }
  }

  void drawCircle(Offset center, double radius, [Paint? paint]) {
    drawOval(Rect.fromCircle(center: center, radius: radius), paint);
  }

  void drawPoints(PointMode pointMode, List<Offset> points, [Paint? paint]) {
    final resolved = paint ?? _defaultPaint();
    final p = _asDotPaint(resolved);
    switch (pointMode) {
      case PointMode.points:
        final half = _strokeW(resolved) / 2;
        final halfSq = half * half;
        for (final pt in points) {
          _rasterize((gx, gy) {
            final dx = gx - pt.dx;
            final dy = gy - pt.dy;
            return dx * dx + dy * dy <= halfSq;
          }, p);
        }
      case PointMode.lines:
        for (var i = 0; i + 1 < points.length; i += 2) {
          drawLine(points[i], points[i + 1], resolved);
        }
      case PointMode.polygon:
        for (var i = 0; i + 1 < points.length; i++) {
          drawLine(points[i], points[i + 1], resolved);
        }
    }
  }

  void drawPath(Path path, [Paint? paint]) {
    final resolved = paint ?? _defaultPaint();
    final p = _asDotPaint(resolved);
    if (resolved.style == PaintingStyle.fill) {
      _rasterize((gx, gy) => path.contains(Offset(gx, gy)), p);
    } else {
      final sw = _strokeW(resolved);
      final half = sw / 2;
      final halfSq = half * half;
      // Sample at half the stroke radius so no cell center can be skipped.
      final step = math.min(0.5, half);
      final samples = <Offset>[];
      for (final metric in path.computeMetrics()) {
        final steps = math.max(1, (metric.length / step).ceil());
        for (var i = 0; i <= steps; i++) {
          final tangent = metric.getTangentForOffset(metric.length * i / steps);
          if (tangent != null) samples.add(tangent.position);
        }
      }
      if (samples.isEmpty) return;
      _rasterize((gx, gy) {
        for (final s in samples) {
          final dx = gx - s.dx;
          final dy = gy - s.dy;
          if (dx * dx + dy * dy <= halfSq) return true;
        }
        return false;
      }, p);
    }
  }
}
