import 'dart:convert';
import 'dart:ui';

class DrawingStroke {
  const DrawingStroke({
    required this.points,
    required this.color,
    required this.width,
  });

  final List<Offset> points;
  final int color;
  final double width;

  Map<String, Object> toMap() => {
        'points': points.map((point) => [point.dx, point.dy]).toList(),
        'color': color,
        'width': width,
      };

  factory DrawingStroke.fromMap(Map<String, dynamic> map) {
    final rawPoints = map['points'] as List<dynamic>;
    return DrawingStroke(
      points: rawPoints
          .map((point) => Offset(
                (point[0] as num).toDouble(),
                (point[1] as num).toDouble(),
              ))
          .toList(growable: false),
      color: map['color'] as int,
      width: (map['width'] as num).toDouble(),
    );
  }

  static String encode(List<DrawingStroke> strokes) =>
      jsonEncode(strokes.map((stroke) => stroke.toMap()).toList());

  static List<DrawingStroke> decode(String? value) {
    if (value == null || value.isEmpty) return const [];
    final decoded = jsonDecode(value) as List<dynamic>;
    return decoded
        .map((item) => DrawingStroke.fromMap(item as Map<String, dynamic>))
        .toList(growable: false);
  }
}
