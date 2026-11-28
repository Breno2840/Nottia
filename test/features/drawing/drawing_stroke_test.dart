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

    test('returns an empty list for missing drawing data', () {
      expect(DrawingStroke.decode(null), isEmpty);
      expect(DrawingStroke.decode(''), isEmpty);
    });
  });
}
