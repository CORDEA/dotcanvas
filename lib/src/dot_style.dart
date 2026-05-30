import 'dart:ui';

import 'package:flutter/foundation.dart';

enum DotShape { circle, square }

@immutable
class DotStyle {
  const DotStyle({
    required this.columns,
    required this.rows,
    required this.color,
    this.shape = DotShape.circle,
    this.scale = 0.8,
  }) : assert(columns > 0, 'columns must be > 0'),
       assert(rows > 0, 'rows must be > 0'),
       assert(scale > 0 && scale <= 1.0, 'scale must be in (0, 1]');

  final int columns;
  final int rows;
  final Color color;
  final DotShape shape;
  final double scale;

  @override
  bool operator ==(Object other) =>
      other is DotStyle &&
      other.columns == columns &&
      other.rows == rows &&
      other.color == color &&
      other.shape == shape &&
      other.scale == scale;

  @override
  int get hashCode => Object.hash(columns, rows, color, shape, scale);
}
