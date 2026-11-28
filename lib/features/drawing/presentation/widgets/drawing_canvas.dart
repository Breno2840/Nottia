import 'package:flutter/material.dart';

import '../../domain/models/drawing_stroke.dart';

class DrawingCanvas extends StatelessWidget {
  const DrawingCanvas({
    required this.strokes,
    required this.currentStroke,
    required this.onStrokeStart,
    required this.onStrokeUpdate,
    required this.onStrokeEnd,
    super.key,
  });

  final List<DrawingStroke> strokes;
  final DrawingStroke? currentStroke;
  final ValueChanged<Offset> onStrokeStart;
  final ValueChanged<Offset> onStrokeUpdate;
  final VoidCallback onStrokeEnd;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanStart: (details) => onStrokeStart(details.localPosition),
      onPanUpdate: (details) => onStrokeUpdate(details.localPosition),
      onPanEnd: (_) => onStrokeEnd(),
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _DrawingPainter(
            strokes: strokes,
            currentStroke: currentStroke,
            backgroundColor: Theme.of(context).colorScheme.surface,
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _DrawingPainter extends CustomPainter {
  const _DrawingPainter({
    required this.strokes,
    required this.currentStroke,
    required this.backgroundColor,
  });

  final List<DrawingStroke> strokes;
  final DrawingStroke? currentStroke;
  final Color backgroundColor;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(backgroundColor, BlendMode.src);
    for (final stroke in [...strokes, if (currentStroke != null) currentStroke!]) {
      if (stroke.points.isEmpty) continue;
      final paint = Paint()
        ..color = Color(stroke.color)
        ..strokeWidth = stroke.width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      if (stroke.points.length == 1) {
        canvas.drawCircle(stroke.points.first, stroke.width / 2, paint..style = PaintingStyle.fill);
        continue;
      }
      final path = Path()..moveTo(stroke.points.first.dx, stroke.points.first.dy);
      for (final point in stroke.points.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DrawingPainter oldDelegate) =>
      oldDelegate.strokes != strokes ||
      oldDelegate.currentStroke != currentStroke ||
      oldDelegate.backgroundColor != backgroundColor;
}
