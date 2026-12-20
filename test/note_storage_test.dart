import 'dart:io';

import 'package:dart_flutter_app/data/note_storage.dart';
import 'package:dart_flutter_app/models/note.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory dir;
  late File file;
  late JsonFileNoteStorage storage;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('notes_test_');
    file = File('${dir.path}/nested/notes.json');
    storage = JsonFileNoteStorage(file);
  });

  tearDown(() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  test('reading a file that does not exist gives an empty list', () async {
    expect(await storage.read(), isEmpty);
  });

  test('what is written comes back', () async {
    await storage.write([
      const Note(id: 'a', title: 'الأولى'),
      const Note(id: 'b', title: 'الثانية', tags: ['عمل']),
    ]);

    final back = await storage.read();

    expect(back, hasLength(2));
    expect(back.first.title, 'الأولى');
    expect(back.last.tags, ['عمل']);
    expect(await file.exists(), isTrue, reason: 'the nested folder is created');
  });

  test('an empty file is treated as no notes', () async {
    await file.parent.create(recursive: true);
    await file.writeAsString('   ');

    expect(await storage.read(), isEmpty);
  });

  test('a file that is not a list is refused, not half-read', () async {
    await file.parent.create(recursive: true);
    await file.writeAsString('{"notes":[]}');

    expect(() => storage.read(), throwsA(isA<FormatException>()));
  });

  test('writing twice replaces the content instead of appending', () async {
    await storage.write([const Note(id: 'a', title: 'واحدة')]);
    await storage.write([const Note(id: 'b', title: 'اثنتان')]);

    final back = await storage.read();
    expect(back.single.id, 'b');
  });
}
