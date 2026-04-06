import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:safak_sayar/config/note_limits.dart';
import 'package:safak_sayar/models/note_item.dart';
import 'package:safak_sayar/services/local_storage_service.dart';

void main() {
  test('loadNotes repairs corrupted index and keeps valid notes', () async {
    final now = DateTime.utc(2026, 1, 1);

    SharedPreferences.setMockInitialValues(<String, Object>{
      'military_notes_index_v2': <String>['n1', 'n2', 'n1', ''],
      'military_note_n1': jsonEncode(
        NoteItem(id: 'n1', content: 'gecerli not', createdAt: now).toJson(),
      ),
      'military_note_n2': '{broken-json',
    });

    final storage = LocalStorageService();
    final notes = await storage.loadNotes();
    final prefs = await SharedPreferences.getInstance();

    expect(notes.length, 1);
    expect(notes.first.id, 'n1');
    expect(prefs.getStringList('military_notes_index_v2'), <String>['n1']);
    expect(prefs.getString('military_note_n2'), isNull);
  });

  test('addNote rejects writes when note count limit is exceeded', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'military_notes_index_v2': List<String>.generate(
        NoteLimits.maxCount,
        (index) => 'note-$index',
      ),
    });

    final storage = LocalStorageService();
    final note = NoteItem(
      id: 'new-note',
      content: 'limit asimi testi',
      createdAt: DateTime.utc(2026, 1, 2),
    );

    await expectLater(
      storage.addNote(note),
      throwsA(isA<LocalStorageException>()),
    );
  });

  test('updateNote persists updated content safely', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    final storage = LocalStorageService();
    final createdAt = DateTime.utc(2026, 1, 3);

    await storage.addNote(
      NoteItem(id: 'update-1', content: 'ilk', createdAt: createdAt),
    );

    await storage.updateNote(
      NoteItem(id: 'update-1', content: 'guncel', createdAt: createdAt),
    );

    final notes = await storage.loadNotes();
    expect(notes.length, 1);
    expect(notes.first.content, 'guncel');
  });
}
