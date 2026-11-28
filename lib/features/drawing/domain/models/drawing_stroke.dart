import 'dart:convert';
import 'dart:ui';

enum DrawingTool { pen, highlighter, eraser }

class DrawingStroke {
  const DrawingStroke({
    required this.points,
    required this.color,
    required this.width,
    this.tool = DrawingTool.pen,
  });

  final List<Offset> points;
  final int color;
  final double width;
  final DrawingTool tool;

  Map<String, Object> toMap() => {
        'points': points.map((point) => [point.dx, point.dy]).toList(),
        'color': color,
        'width': width,
        'tool': tool.name,
      };

  factory DrawingStroke.fromMap(Map<String, dynamic> map) {
    final rawPoints = map['points'] as List<dynamic>;
    final toolName = map['tool'] as String?;
    return DrawingStroke(
      points: rawPoints
          .map((point) => Offset(
                (point[0] as num).toDouble(),
                (point[1] as num).toDouble(),
              ))
          .toList(growable: false),
      color: map['color'] as int,
      width: (map['width'] as num).toDouble(),
      tool: DrawingTool.values.firstWhere(
        (tool) => tool.name == toolName,
        orElse: () => DrawingTool.pen,
      ),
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
