import 'dart:io';

import 'package:get_it/get_it.dart';

import '../data/note_storage.dart';
import '../state/note_store.dart';

/// One place that knows how the app's pieces are built. Tests call
/// [registerDependencies] with their own storage, so nothing here touches disk
/// unless the app asks for it.
final GetIt locator = GetIt.instance;

void registerDependencies({NoteStorage? storage, bool reset = false}) {
  if (reset) {
    locator.reset();
  }
  // get_it throws StateError if a type is registered twice, so registering is
  // guarded: calling this again is harmless, which is what hot restart needs.
  if (!locator.isRegistered<NoteStorage>()) {
    locator.registerLazySingleton<NoteStorage>(
      () =>
          storage ??
          JsonFileNoteStorage(
            File(
              '${Directory.current.path}${Platform.pathSeparator}notes.json',
            ),
          ),
    );
  }
  if (!locator.isRegistered<NoteStore>()) {
    // get_it 9.3.0: a lazy factory that resolves another lazy singleton throws
    // "Bad state: Future already completed". Resolving the storage first and
    // registering the store as a ready instance avoids that path entirely.
    locator.registerSingleton<NoteStore>(
      NoteStore(storage: locator<NoteStorage>()),
    );
  }
}
