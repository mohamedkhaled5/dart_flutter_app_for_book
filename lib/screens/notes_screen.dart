import 'package:material_ui/material_ui.dart';

import '../models/note.dart';
import '../state/note_store.dart';
import 'note_editor_screen.dart';

class NotesScreen extends StatelessWidget {
  const NotesScreen({super.key, required this.store});

  final NoteStore store;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final notes = store.visibleNotes;
        return Scaffold(
          appBar: AppBar(title: const Text('دفتر الملاحظات')),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: TextField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    labelText: 'ابحث في العنوان أو النص أو الوسم',
                  ),
                  onChanged: store.search,
                ),
              ),
              Expanded(
                child: notes.isEmpty
                    ? Center(
                        child: Text(
                          store.notes.isEmpty
                              ? 'لا ملاحظات بعد'
                              : 'لا نتيجة لهذا البحث',
                        ),
                      )
                    : ListView.separated(
                        itemCount: notes.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final note = notes[index];
                          return _NoteTile(store: store, note: note);
                        },
                      ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => NoteEditorScreen(store: store),
              ),
            ),
            icon: const Icon(Icons.note_add_outlined),
            label: const Text('ملاحظة جديدة'),
          ),
        );
      },
    );
  }
}

class _NoteTile extends StatelessWidget {
  const _NoteTile({required this.store, required this.note});

  final NoteStore store;
  final Note note;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(note.title),
      subtitle: note.tags.isEmpty
          ? (note.body.isEmpty ? null : Text(note.body, maxLines: 1))
          : Text(note.tags.map((tag) => '#$tag').join(' ')),
      trailing: IconButton(
        tooltip: 'حذف',
        icon: const Icon(Icons.delete_outline),
        onPressed: () => store.remove(note.id),
      ),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => NoteEditorScreen(store: store, note: note),
        ),
      ),
    );
  }
}
