import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:nottia/features/drawing/domain/models/drawing_stroke.dart';

void main() {
  group('DrawingStroke serialization', () {
    test('preserves vector points, color and width', () {
      const strokes = [
        DrawingStroke(
          points: [Offset(0.1, 0.2), Offset(0.4, 0.8)],
          color: 0xFF3478D4,
          width: 5.5,
        ),
      ];

      final restored = DrawingStroke.decode(DrawingStroke.encode(strokes));

      expect(restored, hasLength(1));
      expect(restored.single.points, strokes.single.points);
      expect(restored.single.color, strokes.single.color);
      expect(restored.single.width, strokes.single.width);
    });

    test('preserves the selected tool', () {
      const strokes = [
        DrawingStroke(
          points: [Offset(0.2, 0.3)],
          color: 0x553478D4,
          width: 12,
          tool: DrawingTool.highlighter,
        ),
        DrawingStroke(
          points: [Offset(0.6, 0.7)],
          color: 0xFF29252F,
          width: 20,
          tool: DrawingTool.eraser,
        ),
      ];

      final restored = DrawingStroke.decode(DrawingStroke.encode(strokes));

      expect(restored.map((stroke) => stroke.tool),
          [DrawingTool.highlighter, DrawingTool.eraser]);
    });

    test('loads old strokes without a tool as pen', () {
      const legacyJson =
          '[{"points":[[0.1,0.2]],"color":-13421773,"width":4}]';
      final restored = DrawingStroke.decode(legacyJson);
      expect(restored.single.tool, DrawingTool.pen);
    });
    test('returns an empty list for missing drawing data', () {
      expect(DrawingStroke.decode(null), isEmpty);
      expect(DrawingStroke.decode(''), isEmpty);
    });
  });
}
