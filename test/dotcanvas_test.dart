import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dotcanvas/dotcanvas.dart';

void main() {
  group('DotStyle', () {
    test('default shape and scale', () {
      const style = DotStyle(columns: 32, rows: 32, color: Colors.black);
      expect(style.columns, 32);
      expect(style.rows, 32);
      expect(style.shape, DotShape.circle);
      expect(style.scale, 0.8);
      expect(style.color, Colors.black);
    });

    test('custom values', () {
      const style = DotStyle(
        columns: 16,
        rows: 16,
        shape: DotShape.square,
        scale: 0.6,
        color: Color(0xFFFF0000),
      );
      expect(style.columns, 16);
      expect(style.rows, 16);
      expect(style.shape, DotShape.square);
      expect(style.scale, 0.6);
      expect(style.color, const Color(0xFFFF0000));
    });

    test('equality and hashCode', () {
      const a = DotStyle(columns: 16, rows: 16, color: Colors.black);
      const b = DotStyle(columns: 16, rows: 16, color: Colors.black);
      const c = DotStyle(columns: 8, rows: 16, color: Colors.black);
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
    });

    test('asserts on columns == 0', () {
      expect(
        () => DotStyle(columns: 0, rows: 16, color: Colors.black),
        throwsA(isA<AssertionError>()),
      );
    });

    test('asserts on rows == 0', () {
      expect(
        () => DotStyle(columns: 16, rows: 0, color: Colors.black),
        throwsA(isA<AssertionError>()),
      );
    });

    test('asserts on scale == 0', () {
      expect(
        () => DotStyle(columns: 16, rows: 16, color: Colors.black, scale: 0),
        throwsA(isA<AssertionError>()),
      );
    });
  });

  group('DotShape', () {
    test('has circle and square', () {
      expect(DotShape.values, containsAll([DotShape.circle, DotShape.square]));
    });
  });

  testWidgets('DotPaint smoke test — all draw methods', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(
          width: 160,
          height: 160,
          child: DotPaint(painter: _AllMethodsPainter()),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('DotPaint with square dots', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(
          width: 160,
          height: 160,
          child: DotPaint(
            painter: _AllMethodsPainter(
              dotStyle: const DotStyle(
                columns: 8,
                rows: 8,
                color: Colors.black,
                shape: DotShape.square,
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('DotPaint foregroundPainter', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(
          width: 160,
          height: 160,
          child: DotPaint(
            painter: _AllMethodsPainter(),
            foregroundPainter: _AllMethodsPainter(),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}

class _AllMethodsPainter extends DotPainter {
  _AllMethodsPainter({
    super.dotStyle = const DotStyle(columns: 16, rows: 16, color: Colors.black),
  });

  @override
  void paint(DotCanvas canvas, Size size) {
    final stroke = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke;
    final fill = Paint()
      ..color = Colors.blue
      ..style = PaintingStyle.fill;

    // With explicit Paint
    canvas.drawLine(Offset.zero, Offset(size.width, size.height), stroke);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), stroke);
    canvas.drawRect(Rect.fromLTWH(2, 2, size.width - 4, size.height - 4), fill);
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      size.width / 4,
      stroke,
    );
    canvas.drawOval(
      Rect.fromLTWH(2, size.height / 4, size.width - 4, size.height / 2),
      fill,
    );
    canvas.drawPoints(PointMode.points, [
      Offset(size.width / 2, size.height / 2),
    ], stroke);
    canvas.drawPoints(PointMode.lines, [
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
    ], stroke);
    canvas.drawPoints(PointMode.polygon, [
      Offset(2, 2),
      Offset(size.width - 2, 2),
      Offset(size.width - 2, size.height - 2),
    ], stroke);

    final path = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(size.width / 2, size.height / 2),
          radius: size.width / 5,
        ),
      );
    canvas.drawPath(path, stroke);
    canvas.drawPath(path, fill);

    // Without Paint — uses DotStyle.color
    canvas.drawLine(Offset(1, 1), Offset(size.width - 1, 1));
    canvas.drawRect(Rect.fromLTWH(1, 1, size.width - 2, size.height - 2));
    canvas.drawCircle(Offset(size.width / 2, size.height / 2), size.width / 6);
    canvas.drawOval(Rect.fromLTWH(4, 4, size.width - 8, size.height - 8));
    canvas.drawPoints(PointMode.points, [Offset(1, 1)]);
    canvas.drawPath(path);
  }

  @override
  bool shouldRepaint(_AllMethodsPainter old) => false;
}
