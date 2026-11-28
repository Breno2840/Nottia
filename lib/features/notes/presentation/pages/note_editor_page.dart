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
    _contentController = TextEditingController(text: widget.note?.content ?? '');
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
      MaterialPageRoute(builder: (_) => DrawingPage(initialStrokes: _strokes)),
    );
    if (result != null && mounted) setState(() => _strokes = result);
  }

  void _save() {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();
    final drawingData = _strokes.isEmpty ? null : DrawingStroke.encode(_strokes);
    if (title.isEmpty && content.isEmpty && drawingData == null) {
      Navigator.of(context).pop();
      return;
    }
    Navigator.of(context).pop((
      title: title, content: content, drawingData: drawingData,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final editing = widget.note != null;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Voltar',
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(editing ? 'Editar nota' : 'Nova nota'),
        actions: [
          IconButton(
            tooltip: 'Adicionar desenho',
            onPressed: _openDrawing,
            icon: const Icon(Icons.draw_outlined),
          ),
          const SizedBox(width: 4),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check_rounded, size: 18),
            label: const Text('Salvar'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 36),
          children: [
            Row(children: [
              Icon(Icons.edit_note_rounded, size: 17, color: colors.primary),
              const SizedBox(width: 7),
              Text(editing ? 'SUA NOTA' : 'NOVA IDEIA',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.primary, fontWeight: FontWeight.w800,
                  letterSpacing: 1.5)),
              const Spacer(),
              if (widget.note != null)
                Text('Editada em ' + _dateLabel(widget.note!.updatedAt),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant)),
            ]),
            const SizedBox(height: 20),
            TextField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800, letterSpacing: -0.8, height: 1.15),
              decoration: InputDecoration(
                hintText: 'Dê um título à sua ideia',
                hintStyle: TextStyle(
                  color: colors.onSurfaceVariant.withValues(alpha: 0.65)),
                border: InputBorder.none, filled: false,
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const SizedBox(height: 14),
            Container(height: 1,
              color: colors.outlineVariant.withValues(alpha: 0.55)),
            const SizedBox(height: 16),
            if (_strokes.isNotEmpty)
              Card(
                color: colors.secondaryContainer.withValues(alpha: 0.5),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                  leading: Icon(Icons.brush_rounded, color: colors.primary),
                  title: const Text('Desenho anexado'),
                  subtitle: Text(_strokes.length.toString() + ' traços salvos'),
                  trailing: IconButton(
                    tooltip: 'Editar desenho', onPressed: _openDrawing,
                    icon: const Icon(Icons.edit_outlined)),
                  onTap: _openDrawing,
                ),
              )
            else
              Align(
                alignment: Alignment.centerLeft,
                child: ActionChip(
                  avatar: const Icon(Icons.draw_outlined, size: 18),
                  label: const Text('Adicionar desenho'),
                  onPressed: _openDrawing,
                ),
              ),
            const SizedBox(height: 12),
            TextField(
              controller: _contentController,
              minLines: 15,
              maxLines: null,
              keyboardType: TextInputType.multiline,
              textCapitalization: TextCapitalization.sentences,
              textAlignVertical: TextAlignVertical.top,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                height: 1.65, letterSpacing: 0.1),
              decoration: InputDecoration(
                hintText: 'Comece a escrever…\n\nRegistre pensamentos, planos, listas ou qualquer coisa que queira guardar.',
                hintStyle: TextStyle(
                  color: colors.onSurfaceVariant.withValues(alpha: 0.7),
                  height: 1.6),
                border: InputBorder.none, filled: false,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _dateLabel(DateTime date) {
    final value = date.toLocal();
    return value.day.toString().padLeft(2, '0') + '/' +
        value.month.toString().padLeft(2, '0');
  }
}
