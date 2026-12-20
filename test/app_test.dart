import 'package:dart_flutter_app/data/note_storage.dart';
import 'package:dart_flutter_app/main.dart';
import 'package:dart_flutter_app/state/note_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<NoteStore> emptyStore() async {
  final store = NoteStore(storage: InMemoryNoteStorage());
  await store.load();
  return store;
}

void main() {
  testWidgets('the empty app says so', (tester) async {
    await tester.pumpWidget(DartFlutterApp(store: await emptyStore()));
    await tester.pumpAndSettle();

    expect(find.text('لا ملاحظات بعد'), findsOneWidget);
  });

  testWidgets('a note added through the editor appears in the list', (
    tester,
  ) async {
    final store = await emptyStore();
    await tester.pumpWidget(DartFlutterApp(store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.text('ملاحظة جديدة'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'قائمة الشراء');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(find.text('قائمة الشراء'), findsOneWidget);
    expect(store.notes, hasLength(1));
  });

  testWidgets('an empty title is refused', (tester) async {
    final store = await emptyStore();
    await tester.pumpWidget(DartFlutterApp(store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.text('ملاحظة جديدة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(find.text('العنوان مطلوب'), findsOneWidget);
    expect(store.notes, isEmpty);
  });

  testWidgets('search narrows the list', (tester) async {
    final store = await emptyStore();
    await store.add(title: 'تقرير', body: 'أرقام');
    await store.add(title: 'وصفة', body: 'طحين');
    await tester.pumpWidget(DartFlutterApp(store: store));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'وصفة');
    await tester.pumpAndSettle();

    expect(find.text('تقرير'), findsNothing);
    expect(find.byType(ListTile), findsOneWidget);
  });
}
