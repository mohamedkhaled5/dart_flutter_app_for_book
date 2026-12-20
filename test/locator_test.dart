import 'package:dart_flutter_app/data/note_storage.dart';
import 'package:dart_flutter_app/di/locator.dart';
import 'package:dart_flutter_app/state/note_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(
    () => registerDependencies(storage: InMemoryNoteStorage(), reset: true),
  );
  tearDown(() => registerDependencies(reset: true));

  test('registering twice is harmless instead of a StateError', () {
    expect(() => registerDependencies(), returnsNormally);
    expect(() => registerDependencies(), returnsNormally);
  });

  test('the store and the storage are singletons', () {
    final first = locator<NoteStore>();
    final second = locator<NoteStore>();

    expect(identical(first, second), isTrue);
    expect(locator<NoteStorage>(), isA<InMemoryNoteStorage>());
  });

  test('the store the locator gives uses the injected storage', () async {
    final store = locator<NoteStore>();

    await store.add(title: 'عبر الحاقن');

    expect((locator<NoteStorage>() as InMemoryNoteStorage).writes, 1);
  });
}
