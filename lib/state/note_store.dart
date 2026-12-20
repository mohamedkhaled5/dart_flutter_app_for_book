import 'package:material_ui/material_ui.dart';

import '../data/note_storage.dart';
import '../models/note.dart';

class NoteStore extends ChangeNotifier {
  NoteStore({required this.storage});

  final NoteStorage storage;

  final List<Note> _notes = [];
  String _query = '';
  int _counter = 0;
  bool _loaded = false;

  bool get loaded => _loaded;
  List<Note> get notes => List.unmodifiable(_notes);
  String get query => _query;

  List<Note> get visibleNotes {
    if (_query.trim().isEmpty) return notes;
    final needle = _query.toLowerCase();
    return _notes
        .where(
          (note) =>
              note.title.toLowerCase().contains(needle) ||
              note.body.toLowerCase().contains(needle) ||
              note.tags.any((tag) => tag.toLowerCase().contains(needle)),
        )
        .toList();
  }

  Future<void> load() async {
    final stored = await storage.read();
    _notes
      ..clear()
      ..addAll(stored);
    _loaded = true;
    notifyListeners();
  }

  void search(String value) {
    if (_query == value) return;
    _query = value;
    notifyListeners();
  }

  Future<Note> add({
    required String title,
    String body = '',
    List<String> tags = const [],
  }) async {
    _counter += 1;
    final note = Note(
      id: 'n$_counter',
      title: title.trim(),
      body: body.trim(),
      tags: tags,
      updatedAt: DateTime.now(),
    );
    _notes.insert(0, note);
    await _persist();
    return note;
  }

  Future<void> update(Note note) async {
    final index = _notes.indexWhere((n) => n.id == note.id);
    if (index == -1) return;
    _notes[index] = note;
    await _persist();
  }

  Future<void> remove(String id) async {
    final before = _notes.length;
    _notes.removeWhere((note) => note.id == id);
    if (_notes.length == before) return;
    await _persist();
  }

  Note? byId(String id) {
    for (final note in _notes) {
      if (note.id == id) return note;
    }
    return null;
  }

  Future<void> _persist() async {
    await storage.write(_notes);
    notifyListeners();
  }
}
