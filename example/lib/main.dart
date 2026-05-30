import 'dart:math' as math;
import 'dart:ui';

import 'package:dotcanvas/dotcanvas.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'dotcanvas',
      home: const GalleryPage(),
    );
  }
}

class GalleryPage extends StatelessWidget {
  const GalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('dotcanvas'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _Card(title: 'Fill shapes', painter: _FillPainter()),
          _Card(title: 'Lines & points', painter: _LinesPainter()),
          _Card(title: 'Multiple colors', painter: _MultiColorPainter()),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.painter});

  final String title;
  final DotPainter painter;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            AspectRatio(aspectRatio: 1, child: DotPaint(painter: painter)),
          ],
        ),
      ),
    );
  }
}

class _FillPainter extends DotPainter {
  const _FillPainter()
      : super(
          dotStyle: const DotStyle(
            columns: 32,
            rows: 32,
            color: Colors.black,
          ),
        );

  @override
  void paint(DotCanvas canvas, Size size) {
    final fill = Paint()..style = PaintingStyle.fill;
    final third = size.width / 3;
    canvas.drawRect(Rect.fromLTWH(0, 0, third, size.height),
        fill..color = Colors.red);
    canvas.drawRect(Rect.fromLTWH(third, 0, third, size.height),
        fill..color = Colors.green);
    canvas.drawRect(Rect.fromLTWH(third * 2, 0, third, size.height),
        fill..color = Colors.blue);
  }

  @override
  bool shouldRepaint(_FillPainter old) => false;
}

class _LinesPainter extends DotPainter {
  const _LinesPainter()
      : super(
          dotStyle: const DotStyle(
            columns: 32,
            rows: 32,
            color: Colors.purple,
          ),
        );

  @override
  void paint(DotCanvas canvas, Size size) {
    canvas.drawLine(Offset.zero, Offset(size.width, size.height));
    canvas.drawLine(Offset(size.width, 0), Offset(0, size.height));
    canvas.drawLine(
        Offset(0, size.height / 2), Offset(size.width, size.height / 2));
    canvas.drawLine(
        Offset(size.width / 2, 0), Offset(size.width / 2, size.height));

    final points = List.generate(8, (i) {
      final angle = 2 * math.pi * i / 8 - math.pi / 2;
      return Offset(
        size.width / 2 + math.cos(angle) * size.width / 4,
        size.height / 2 + math.sin(angle) * size.height / 4,
      );
    });
    canvas.drawPoints(PointMode.polygon, [...points, points.first]);
  }

  @override
  bool shouldRepaint(_LinesPainter old) => false;
}

class _MultiColorPainter extends DotPainter {
  const _MultiColorPainter()
      : super(
          dotStyle: const DotStyle(
            columns: 32,
            rows: 32,
            color: Colors.black,
          ),
        );

  static const _colors = [
    Colors.red,
    Colors.purple,
    Colors.blue,
    Colors.lightBlue,
    Colors.green,
    Colors.yellow,
    Colors.orange,
  ];

  @override
  void paint(DotCanvas canvas, Size size) {
    final fill = Paint()..style = PaintingStyle.fill;
    final n = _colors.length;
    for (var i = 0; i < n; i++) {
      final angle = 2 * math.pi * i / n - math.pi / 2;
      canvas.drawCircle(
        Offset(
          size.width / 2 + math.cos(angle) * size.width / 4,
          size.height / 2 + math.sin(angle) * size.height / 4,
        ),
        size.width / 8,
        fill..color = _colors[i],
      );
    }
  }

  @override
  bool shouldRepaint(_MultiColorPainter old) => false;
}
