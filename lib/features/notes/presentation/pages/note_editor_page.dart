import 'package:flutter/material.dart';

import '../../../drawing/domain/models/drawing_stroke.dart';
import '../../../drawing/presentation/pages/drawing_page.dart';
import '../../domain/models/note.dart';

class NoteEditorPage extends StatefulWidget {
  const NoteEditorPage({this.note, super.key});

  final Note? note;

  @override
  State<NoteEditorPage> createState() => _NoteEditorPageState();
}

class _NoteEditorPageState extends State<NoteEditorPage> {
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  late List<DrawingStroke> _strokes;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _contentController =
        TextEditingController(text: widget.note?.content ?? '');
    _strokes = DrawingStroke.decode(widget.note?.drawingData);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _openDrawing() async {
    final result = await Navigator.of(context).push<List<DrawingStroke>>(
      MaterialPageRoute(
        builder: (_) => DrawingPage(initialStrokes: _strokes),
      ),
    );
    if (result != null && mounted) {
      setState(() => _strokes = result);
    }
  }

  void _save() {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();
    final drawingData =
        _strokes.isEmpty ? null : DrawingStroke.encode(_strokes);
    if (title.isEmpty && content.isEmpty && drawingData == null) {
      Navigator.of(context).pop();
      return;
    }
    Navigator.of(context).pop((
      title: title,
      content: content,
      drawingData: drawingData,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.note == null ? 'Nova nota' : 'Editar nota'),
        actions: [
          IconButton(
            tooltip: 'Adicionar desenho',
            onPressed: _openDrawing,
            icon: const Icon(Icons.draw_outlined),
          ),
          TextButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check_rounded),
            label: const Text('Salvar'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
              decoration: const InputDecoration(
                hintText: 'Título',
                border: InputBorder.none,
                filled: false,
              ),
            ),
            if (_strokes.isNotEmpty)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _openDrawing,
                  icon: const Icon(Icons.draw_rounded),
                  label: Text(
                    'Editar desenho (${_strokes.length} traços)',
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Expanded(
              child: TextField(
                controller: _contentController,
                expands: true,
                minLines: null,
                maxLines: null,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                textAlignVertical: TextAlignVertical.top,
                decoration: const InputDecoration(
                  hintText: 'Comece a escrever...',
                  border: InputBorder.none,
                  filled: false,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
