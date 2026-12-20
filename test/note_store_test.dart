import 'package:dart_flutter_app/data/note_storage.dart';
import 'package:dart_flutter_app/models/note.dart';
import 'package:dart_flutter_app/state/note_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late InMemoryNoteStorage storage;
  late NoteStore store;

  setUp(() {
    storage = InMemoryNoteStorage();
    store = NoteStore(storage: storage);
  });

  test('starts empty and becomes loaded after load', () async {
    expect(store.notes, isEmpty);
    expect(store.loaded, isFalse);

    await store.load();

    expect(store.loaded, isTrue);
  });

  test('add puts the note first and saves once', () async {
    await store.add(title: '  الأولى  ');
    await store.add(title: 'الثانية');

    expect(store.notes.first.title, 'الثانية');
    expect(store.notes.last.title, 'الأولى');
    expect(storage.writes, 2);
  });

  test('update changes the note in place', () async {
    final note = await store.add(title: 'قديم');

    await store.update(note.copyWith(title: 'جديد'));

    expect(store.byId(note.id)!.title, 'جديد');
    expect(store.notes, hasLength(1));
  });

  test('update on a missing id does nothing and does not save', () async {
    final before = storage.writes;

    await store.update(const Note(id: 'ghost', title: 'x'));

    expect(storage.writes, before);
  });

  test('remove deletes once and a second remove saves nothing', () async {
    final note = await store.add(title: 'مؤقتة');
    await store.remove(note.id);
    final afterFirst = storage.writes;

    await store.remove(note.id);

    expect(store.notes, isEmpty);
    expect(storage.writes, afterFirst);
  });

  test('search looks in the title, the body and the tags', () async {
    await store.add(title: 'تقرير', body: 'أرقام الربع الأول', tags: ['عمل']);
    await store.add(title: 'وصفة', body: 'طحين وماء', tags: ['بيت']);

    store.search('ربع');
    expect(store.visibleNotes.single.title, 'تقرير');

    store.search('بيت');
    expect(store.visibleNotes.single.title, 'وصفة');

    store.search('تقرير');
    expect(store.visibleNotes.single.title, 'تقرير');

    store.search('');
    expect(store.visibleNotes, hasLength(2));
  });

  test('load replaces what was in memory with what is on storage', () async {
    await storage.write([const Note(id: 'x', title: 'من الملف')]);

    await store.load();

    expect(store.notes.single.title, 'من الملف');
  });
}
