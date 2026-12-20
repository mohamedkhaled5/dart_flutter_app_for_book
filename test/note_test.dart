import 'package:dart_flutter_app/models/note.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a json round trip keeps every field', () {
    final note = Note(
      id: 'n1',
      title: 'خطة الأسبوع',
      body: 'اثنان ثم ثلاثة',
      tags: const ['عمل', 'خطة'],
      updatedAt: DateTime(2026, 12, 20, 9, 30),
    );

    final restored = Note.fromJson(note.toJson());

    expect(restored.id, note.id);
    expect(restored.title, note.title);
    expect(restored.body, note.body);
    expect(restored.tags, note.tags);
    expect(restored.updatedAt, note.updatedAt);
  });

  test('copyWith keeps the id and stamps a new time', () {
    final note = Note(id: 'n2', title: 'قديم', updatedAt: DateTime(2026, 1, 1));

    final updated = note.copyWith(title: 'جديد');

    expect(updated.id, 'n2');
    expect(updated.title, 'جديد');
    expect(updated.updatedAt!.isAfter(DateTime(2026, 1, 1)), isTrue);
  });

  test('missing optional fields do not throw', () {
    final note = Note.fromJson({'id': 'n3', 'title': 'بلا نص'});

    expect(note.body, '');
    expect(note.tags, isEmpty);
    expect(note.updatedAt, isNull);
  });
}
