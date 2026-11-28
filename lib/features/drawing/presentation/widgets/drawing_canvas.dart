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
    return LayoutBuilder(
      builder: (context, constraints) {
        final canvasSize = Size(
          constraints.maxWidth,
          constraints.maxHeight,
        );

        Offset normalize(Offset point) => Offset(
              canvasSize.width == 0 ? 0 : point.dx / canvasSize.width,
              canvasSize.height == 0 ? 0 : point.dy / canvasSize.height,
            );

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanStart: (details) =>
              onStrokeStart(normalize(details.localPosition)),
          onPanUpdate: (details) =>
              onStrokeUpdate(normalize(details.localPosition)),
          onPanEnd: (_) => onStrokeEnd(),
          child: RepaintBoundary(
            child: CustomPaint(
              size: canvasSize,
              painter: _DrawingPainter(
                strokes: strokes,
                currentStroke: currentStroke,
                backgroundColor: Theme.of(context).colorScheme.surface,
              ),
              child: const SizedBox.expand(),
            ),
          ),
        );
      },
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
    for (final stroke in [
      ...strokes,
      if (currentStroke != null) currentStroke!,
    ]) {
      if (stroke.points.isEmpty) continue;
      final paint = Paint()
        ..color = Color(stroke.color)
        ..strokeWidth = stroke.width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      Offset scale(Offset point) => Offset(
            point.dx * size.width,
            point.dy * size.height,
          );
      if (stroke.points.length == 1) {
        canvas.drawCircle(
          scale(stroke.points.first),
          stroke.width / 2,
          paint..style = PaintingStyle.fill,
        );
        continue;
      }
      final path = Path()..moveTo(
          scale(stroke.points.first).dx,
          scale(stroke.points.first).dy,
        );
      for (final point in stroke.points.skip(1)) {
        final scaled = scale(point);
        path.lineTo(scaled.dx, scaled.dy);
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
