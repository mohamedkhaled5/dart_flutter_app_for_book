import 'package:material_ui/material_ui.dart';

import 'di/locator.dart';
import 'screens/notes_screen.dart';
import 'state/note_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerDependencies();
  final store = locator<NoteStore>();
  await store.load();
  runApp(DartFlutterApp(store: store));
}

class DartFlutterApp extends StatelessWidget {
  const DartFlutterApp({super.key, required this.store});

  final NoteStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'دفتر الملاحظات',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF37474F)),
      ),
      home: NotesScreen(store: store),
    );
  }
}
