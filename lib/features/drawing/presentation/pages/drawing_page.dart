import 'package:flutter/material.dart';

import '../../domain/models/drawing_stroke.dart';
import '../widgets/drawing_canvas.dart';

class DrawingPage extends StatefulWidget {
  const DrawingPage({this.initialStrokes = const [], super.key});

  final List<DrawingStroke> initialStrokes;

  @override
  State<DrawingPage> createState() => _DrawingPageState();
}

class _DrawingPageState extends State<DrawingPage> {
  late List<DrawingStroke> _strokes;
  final List<DrawingStroke> _redo = [];
  DrawingStroke? _current;
  Color _color = const Color(0xFF29252F);
  double _width = 4;
  DrawingTool _tool = DrawingTool.pen;

  @override
  void initState() {
    super.initState();
    _strokes = List.of(widget.initialStrokes);
  }

  void _start(Offset point) {
    setState(() {
      _redo.clear();
      _current = DrawingStroke(
        points: [point],
        color: _color.toARGB32(),
        width: _width,
        tool: _tool,
      );
    });
  }

  void _update(Offset point) {
    final stroke = _current;
    if (stroke == null) return;
    setState(() {
      _current = DrawingStroke(
        points: [...stroke.points, point],
        color: stroke.color,
        width: stroke.width,
        tool: stroke.tool,
      );
    });
  }

  void _end() {
    final stroke = _current;
    if (stroke == null) return;
    setState(() {
      _strokes = [..._strokes, stroke];
      _current = null;
    });
  }

  void _undo() {
    if (_strokes.isEmpty) return;
    setState(() {
      _redo.add(_strokes.last);
      _strokes = _strokes.sublist(0, _strokes.length - 1);
    });
  }

  void _redoStroke() {
    if (_redo.isEmpty) return;
    setState(() {
      _strokes = [..._strokes, _redo.removeLast()];
    });
  }

  void _clear() {
    if (_strokes.isEmpty) return;
    setState(() {
      _redo.addAll(_strokes);
      _strokes = [];
      _current = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final palette = [
      const Color(0xFF29252F),
      const Color(0xFFE34B4B),
      const Color(0xFF3478D4),
      const Color(0xFF27865A),
      const Color(0xFFE0A52B),
      const Color(0xFF9B59B6),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Desenho'),
        actions: [
          IconButton(
            tooltip: 'Desfazer',
            onPressed: _strokes.isEmpty ? null : _undo,
            icon: const Icon(Icons.undo_rounded),
          ),
          IconButton(
            tooltip: 'Refazer',
            onPressed: _redo.isEmpty ? null : _redoStroke,
            icon: const Icon(Icons.redo_rounded),
          ),
          IconButton(
            tooltip: 'Limpar desenho',
            onPressed: _strokes.isEmpty ? null : _clear,
            icon: const Icon(Icons.delete_sweep_outlined),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(_strokes),
            child: const Text('Concluir'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                _toolButton(DrawingTool.pen, 'Caneta', Icons.edit_rounded),
                _toolButton(
                  DrawingTool.highlighter,
                  'Marca-texto',
                  Icons.border_color_rounded,
                ),
                _toolButton(
                  DrawingTool.eraser,
                  'Borracha',
                  Icons.auto_fix_normal_rounded,
                ),
              ],
            ),
          ),
          if (_tool != DrawingTool.eraser)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  for (final color in palette)
                    Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => setState(() => _color = color),
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _color == color
                                  ? colors.primary
                                  : colors.outlineVariant,
                              width: _color == color ? 3 : 1,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
            child: Row(
              children: [
                const Text('Espessura'),
                const Spacer(),
                Text('${_width.toStringAsFixed(0)} px'),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Slider(
              value: _width,
              min: 1,
              max: 18,
              onChanged: (value) => setState(() => _width = value),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(color: colors.outlineVariant),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: DrawingCanvas(
                    strokes: _strokes,
                    currentStroke: _current,
                    onStrokeStart: _start,
                    onStrokeUpdate: _update,
                    onStrokeEnd: _end,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _toolButton(DrawingTool tool, String label, IconData icon) {
    return ChoiceChip(
      selected: _tool == tool,
      avatar: Icon(icon, size: 18),
      label: Text(label),
      onSelected: (_) => setState(() => _tool = tool),
    );
  }
}
