import 'dart:convert';
import 'dart:io';

import '../models/note.dart';

/// Where notes are kept between runs. The interface is what the rest of the app
/// sees, so tests use an in-memory version and the app uses a real file.
abstract class NoteStorage {
  Future<List<Note>> read();
  Future<void> write(List<Note> notes);
}

/// Stores the notes as one JSON array in a file whose path is injected. Nothing
/// here knows about platform folders, which is why it can be tested on its own.
class JsonFileNoteStorage implements NoteStorage {
  JsonFileNoteStorage(this.file);

  final File file;

  @override
  Future<List<Note>> read() async {
    if (!await file.exists()) return [];
    final text = await file.readAsString();
    if (text.trim().isEmpty) return [];
    final decoded = jsonDecode(text);
    if (decoded is! List) {
      throw const FormatException('the notes file does not hold a list');
    }
    return decoded
        .cast<Map<String, dynamic>>()
        .map(Note.fromJson)
        .toList(growable: false);
  }

  @override
  Future<void> write(List<Note> notes) async {
    await file.parent.create(recursive: true);
    await file.writeAsString(
      jsonEncode(notes.map((note) => note.toJson()).toList()),
    );
  }
}

/// The same interface with no disk at all, used by tests and by the preview.
class InMemoryNoteStorage implements NoteStorage {
  InMemoryNoteStorage([List<Note>? seed]) : _notes = [...?seed];

  List<Note> _notes;
  int writes = 0;

  @override
  Future<List<Note>> read() async => List.unmodifiable(_notes);

  @override
  Future<void> write(List<Note> notes) async {
    writes += 1;
    _notes = [...notes];
  }
}
