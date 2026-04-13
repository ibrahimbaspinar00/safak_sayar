import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/note_limits.dart';
import '../models/note_item.dart';
import '../models/soldier_profile.dart';
import '../theme/theme_controller.dart';

class LocalStorageService {
  static const String _profileKey = 'soldier_profile';
  static const String _notesLegacyKey = 'military_notes';
  static const String _notesIndexKey = 'military_notes_index_v2';
  static const String _noteItemPrefix = 'military_note_';
  static const String _themeModeKey = 'theme_mode';
  static const String _legacyThemeBoolKey = 'is_dark_mode';
  static const String _deletedNotesKey = 'military_deleted_notes_v1';
  static const Duration _deletedNoteRetention = Duration(days: 45);

  String _noteItemKey(String id) => '$_noteItemPrefix$id';

  Future<void> saveProfile(SoldierProfile profile) {
    return _withStorageGuard('Profil kaydi', () async {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(profile.toJson());
      _requireWrite(
        await prefs.setString(_profileKey, encoded),
        operation: 'Profil kaydi',
      );
    });
  }

  Future<SoldierProfile?> loadProfile() {
    return _withStorageGuard('Profil yukleme', () async {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_profileKey);
      if (raw == null || raw.isEmpty) {
        return null;
      }

      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        return SoldierProfile.fromJson(decoded);
      } catch (_) {
        await _tryBestEffortRemove(prefs, _profileKey);
        return null;
      }
    });
  }

  Future<void> saveNotes(List<NoteItem> notes) {
    return _withStorageGuard('Not kaydi', () async {
      final prefs = await SharedPreferences.getInstance();
      final cleanedNotes = _sanitizeNotes(notes, allowTruncate: false);
      _validateNotesPayloadLimit(cleanedNotes);
      final nextIds = cleanedNotes
          .map((note) => note.id)
          .toList(growable: false);
      final nextIdSet = nextIds.toSet();
      final previousIds = _uniqueIds(
        prefs.getStringList(_notesIndexKey) ?? <String>[],
      );

      for (final note in cleanedNotes) {
        final key = _noteItemKey(note.id);
        final encoded = jsonEncode(note.toJson());
        _requireWrite(
          await prefs.setString(key, encoded),
          operation: 'Not kaydi',
        );
      }

      _requireWrite(
        await prefs.setStringList(_notesIndexKey, nextIds),
        operation: 'Not indeks kaydi',
      );

      await _removeDeletedNotesForIds(prefs, nextIdSet);

      for (final id in previousIds) {
        if (!nextIdSet.contains(id)) {
          await _tryBestEffortRemove(prefs, _noteItemKey(id));
        }
      }
      await _tryBestEffortRemove(prefs, _notesLegacyKey);
    });
  }

  Future<void> addNote(NoteItem note) {
    return _withStorageGuard('Yeni not kaydi', () async {
      final prefs = await SharedPreferences.getInstance();
      final normalized = _normalizeForWrite(note, operation: 'Yeni not kaydi');
      final currentIds = _uniqueIds(
        prefs.getStringList(_notesIndexKey) ?? <String>[],
      );

      final noteExists = currentIds.contains(normalized.id);
      if (!noteExists && currentIds.length >= NoteLimits.maxCount) {
        throw LocalStorageException(
          'En fazla ${NoteLimits.maxCount} not saklanabilir.',
        );
      }

      final updatedIds = <String>[
        normalized.id,
        ...currentIds.where((id) => id != normalized.id),
      ];
      final loaded = _loadIndexedNotes(prefs, currentIds).notes;
      final projectedNotes = <NoteItem>[
        normalized,
        ...loaded.where((item) => item.id != normalized.id),
      ];
      _validateNotesPayloadLimit(projectedNotes);

      _requireWrite(
        await prefs.setString(
          _noteItemKey(normalized.id),
          jsonEncode(normalized.toJson()),
        ),
        operation: 'Yeni not kaydi',
      );
      _requireWrite(
        await prefs.setStringList(_notesIndexKey, updatedIds),
        operation: 'Not indeks guncelleme',
      );
      await _removeDeletedNoteRecordIfExists(prefs, normalized.id);
    });
  }

  Future<void> updateNote(NoteItem note) {
    return _withStorageGuard('Not guncelleme', () async {
      final prefs = await SharedPreferences.getInstance();
      final normalized = _normalizeForWrite(note, operation: 'Not guncelleme');
      final currentIds = _uniqueIds(
        prefs.getStringList(_notesIndexKey) ?? <String>[],
      );

      final idExists = currentIds.contains(normalized.id);
      if (!idExists && currentIds.length >= NoteLimits.maxCount) {
        throw LocalStorageException(
          'En fazla ${NoteLimits.maxCount} not saklanabilir.',
        );
      }

      final updatedIds = idExists
          ? currentIds
          : <String>[normalized.id, ...currentIds];
      final loaded = _loadIndexedNotes(prefs, currentIds).notes;
      final projectedNotes = <NoteItem>[
        ...loaded.where((item) => item.id != normalized.id),
        normalized,
      ];
      _validateNotesPayloadLimit(projectedNotes);

      _requireWrite(
        await prefs.setString(
          _noteItemKey(normalized.id),
          jsonEncode(normalized.toJson()),
        ),
        operation: 'Not guncelleme',
      );
      _requireWrite(
        await prefs.setStringList(_notesIndexKey, updatedIds),
        operation: 'Not indeks guncelleme',
      );
      await _removeDeletedNoteRecordIfExists(prefs, normalized.id);
    });
  }

  Future<void> deleteNote(String id) {
    return _withStorageGuard('Not silme', () async {
      final prefs = await SharedPreferences.getInstance();
      final trimmedId = id.trim();
      if (trimmedId.isEmpty) {
        throw const LocalStorageException('Silinecek not kimligi gecersiz.');
      }

      final currentIds = _uniqueIds(
        prefs.getStringList(_notesIndexKey) ?? <String>[],
      );
      final updatedIds = currentIds
          .where((itemId) => itemId != trimmedId)
          .toList(growable: false);

      _requireWrite(
        await prefs.setStringList(_notesIndexKey, updatedIds),
        operation: 'Not indeks guncelleme',
      );
      await _tryBestEffortRemove(prefs, _noteItemKey(trimmedId));
      await _upsertDeletedNoteRecord(prefs, trimmedId, DateTime.now());
    });
  }

  Future<Map<String, DateTime>> loadDeletedNotes() {
    return _withStorageGuard('Silinen notlar yukleme', () async {
      final prefs = await SharedPreferences.getInstance();
      final deletedNotes = _readDeletedNotesFromPrefs(prefs);
      await _writeDeletedNotesIfChanged(prefs, deletedNotes);
      return deletedNotes;
    });
  }

  Future<void> saveDeletedNotes(Map<String, DateTime> deletedNotes) {
    return _withStorageGuard('Silinen notlar kaydi', () async {
      final prefs = await SharedPreferences.getInstance();
      final normalized = _sanitizeDeletedNotes(
        deletedNotes,
        now: DateTime.now(),
      );
      await _persistDeletedNotes(prefs, normalized);
    });
  }

  Future<void> clearDeletedNote(String id) {
    return _withStorageGuard('Silinen not temizleme', () async {
      final prefs = await SharedPreferences.getInstance();
      final trimmedId = id.trim();
      if (trimmedId.isEmpty) {
        return;
      }
      await _removeDeletedNoteRecordIfExists(prefs, trimmedId);
    });
  }

  Future<List<NoteItem>> loadNotes() {
    return _withStorageGuard('Not yukleme', () async {
      final prefs = await SharedPreferences.getInstance();
      final rawIndexedIds = prefs.getStringList(_notesIndexKey) ?? <String>[];
      final indexedIds = _uniqueIds(rawIndexedIds);
      if (indexedIds.isNotEmpty) {
        final loaded = _loadIndexedNotes(prefs, indexedIds);
        final requiresRepair =
            loaded.repairRequired || rawIndexedIds.length != indexedIds.length;
        if (requiresRepair) {
          await saveNotes(loaded.notes);
        }
        return loaded.notes;
      }

      final legacyItems = prefs.getStringList(_notesLegacyKey) ?? <String>[];
      if (legacyItems.isEmpty) {
        return <NoteItem>[];
      }

      final legacyNotes = <NoteItem>[];
      for (final item in legacyItems) {
        final decoded = _decodeNote(item);
        if (decoded != null) {
          legacyNotes.add(decoded);
        }
      }

      legacyNotes.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      final cleanedLegacy = _sanitizeNotes(legacyNotes, allowTruncate: true);
      if (cleanedLegacy.isNotEmpty) {
        await saveNotes(cleanedLegacy);
      } else {
        await _tryBestEffortRemove(prefs, _notesLegacyKey);
      }
      return cleanedLegacy;
    });
  }

  _IndexedNotesLoad _loadIndexedNotes(
    SharedPreferences prefs,
    List<String> ids,
  ) {
    final notes = <NoteItem>[];
    var repairRequired = ids.length > NoteLimits.maxCount;

    for (final id in ids.take(NoteLimits.maxCount)) {
      final raw = prefs.getString(_noteItemKey(id));
      if (raw == null || raw.isEmpty) {
        repairRequired = true;
        continue;
      }

      final decoded = _decodeNote(raw);
      if (decoded == null || decoded.id.trim() != id) {
        repairRequired = true;
        continue;
      }

      if (!_isValidNote(decoded)) {
        repairRequired = true;
        continue;
      }

      notes.add(decoded);
    }

    return _IndexedNotesLoad(notes: notes, repairRequired: repairRequired);
  }

  NoteItem? _decodeNote(String raw) {
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return NoteItem.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  bool _isValidNote(NoteItem note) {
    final id = note.id.trim();
    final content = note.content.trim();
    return id.isNotEmpty &&
        content.isNotEmpty &&
        content.length <= NoteLimits.maxContentLength;
  }

  NoteItem _normalizeForWrite(NoteItem note, {required String operation}) {
    final normalized = _normalizeIfValid(note);
    if (normalized == null) {
      throw LocalStorageException('$operation icin not verisi gecersiz.');
    }
    return normalized;
  }

  List<NoteItem> _sanitizeNotes(
    List<NoteItem> notes, {
    required bool allowTruncate,
  }) {
    final seen = <String>{};
    final result = <NoteItem>[];

    for (final note in notes) {
      final normalized = _normalizeIfValid(note);
      if (normalized == null || seen.contains(normalized.id)) {
        continue;
      }

      if (result.length >= NoteLimits.maxCount) {
        if (allowTruncate) {
          break;
        }
        throw LocalStorageException(
          'En fazla ${NoteLimits.maxCount} not saklanabilir.',
        );
      }

      seen.add(normalized.id);
      result.add(normalized);
    }
    return result;
  }

  NoteItem? _normalizeIfValid(NoteItem note) {
    final id = note.id.trim();
    final content = note.content.trim();
    if (id.isEmpty || content.isEmpty) {
      return null;
    }
    if (content.length > NoteLimits.maxContentLength) {
      return null;
    }

    return NoteItem(
      id: id,
      content: content,
      createdAt: note.createdAt,
      updatedAt: note.updatedAt,
    );
  }

  List<String> _uniqueIds(Iterable<String> ids) {
    final seen = <String>{};
    final result = <String>[];
    for (final rawId in ids) {
      final id = rawId.trim();
      if (id.isEmpty || seen.contains(id)) {
        continue;
      }
      seen.add(id);
      result.add(id);
    }
    return result;
  }

  void _validateNotesPayloadLimit(List<NoteItem> notes) {
    final payloadBytes = _estimateNotesPayloadBytes(notes);
    if (payloadBytes > NoteLimits.maxTotalPayloadBytes) {
      throw LocalStorageException(
        'Not depolama limiti doldu. Lütfen eski notları silerek devam et.',
      );
    }
  }

  int _estimateNotesPayloadBytes(List<NoteItem> notes) {
    final encoded = jsonEncode(
      notes.map((note) => note.toJson()).toList(growable: false),
    );
    return utf8.encode(encoded).length;
  }

  Map<String, DateTime> _readDeletedNotesFromPrefs(SharedPreferences prefs) {
    final raw = prefs.getString(_deletedNotesKey);
    if (raw == null || raw.isEmpty) {
      return <String, DateTime>{};
    }

    final decoded = _decodeDeletedNotesMap(raw);
    return _sanitizeDeletedNotes(decoded, now: DateTime.now());
  }

  Map<String, DateTime> _decodeDeletedNotesMap(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return <String, DateTime>{};
      }

      final parsed = <String, DateTime>{};
      for (final entry in decoded.entries) {
        final id = entry.key.trim();
        final date = DateTime.tryParse(entry.value.toString());
        if (id.isEmpty || date == null) {
          continue;
        }
        parsed[id] = date;
      }
      return parsed;
    } catch (_) {
      return <String, DateTime>{};
    }
  }

  Map<String, DateTime> _sanitizeDeletedNotes(
    Map<String, DateTime> deletedNotes, {
    required DateTime now,
  }) {
    final threshold = now.subtract(_deletedNoteRetention);
    final normalized = <String, DateTime>{};
    for (final entry in deletedNotes.entries) {
      final id = entry.key.trim();
      if (id.isEmpty) {
        continue;
      }
      final deletedAt = entry.value;
      if (deletedAt.isBefore(threshold)) {
        continue;
      }
      normalized[id] = deletedAt;
    }
    return normalized;
  }

  Future<void> _writeDeletedNotesIfChanged(
    SharedPreferences prefs,
    Map<String, DateTime> normalized,
  ) async {
    final current = _readDeletedNotesFromPrefsRaw(prefs);
    if (_deletedNotesEqual(current, normalized)) {
      return;
    }
    await _persistDeletedNotes(prefs, normalized);
  }

  bool _deletedNotesEqual(
    Map<String, DateTime> first,
    Map<String, DateTime> second,
  ) {
    if (identical(first, second)) {
      return true;
    }
    if (first.length != second.length) {
      return false;
    }
    for (final entry in first.entries) {
      if (second[entry.key] != entry.value) {
        return false;
      }
    }
    return true;
  }

  Map<String, DateTime> _readDeletedNotesFromPrefsRaw(SharedPreferences prefs) {
    final raw = prefs.getString(_deletedNotesKey);
    if (raw == null || raw.isEmpty) {
      return <String, DateTime>{};
    }
    return _decodeDeletedNotesMap(raw);
  }

  Future<void> _persistDeletedNotes(
    SharedPreferences prefs,
    Map<String, DateTime> deletedNotes,
  ) async {
    if (deletedNotes.isEmpty) {
      await _tryBestEffortRemove(prefs, _deletedNotesKey);
      return;
    }

    final serializable = <String, String>{
      for (final entry in deletedNotes.entries)
        entry.key: entry.value.toIso8601String(),
    };
    _requireWrite(
      await prefs.setString(_deletedNotesKey, jsonEncode(serializable)),
      operation: 'Silinen not kaydi',
    );
  }

  Future<void> _upsertDeletedNoteRecord(
    SharedPreferences prefs,
    String id,
    DateTime deletedAt,
  ) async {
    final deletedNotes = _readDeletedNotesFromPrefs(prefs);
    deletedNotes[id] = deletedAt;
    await _persistDeletedNotes(
      prefs,
      _sanitizeDeletedNotes(deletedNotes, now: DateTime.now()),
    );
  }

  Future<void> _removeDeletedNoteRecordIfExists(
    SharedPreferences prefs,
    String id,
  ) async {
    final deletedNotes = _readDeletedNotesFromPrefs(prefs);
    if (deletedNotes.remove(id) == null) {
      return;
    }
    await _persistDeletedNotes(
      prefs,
      _sanitizeDeletedNotes(deletedNotes, now: DateTime.now()),
    );
  }

  Future<void> _removeDeletedNotesForIds(
    SharedPreferences prefs,
    Set<String> ids,
  ) async {
    if (ids.isEmpty) {
      return;
    }
    final deletedNotes = _readDeletedNotesFromPrefs(prefs);
    var changed = false;
    for (final id in ids) {
      if (deletedNotes.remove(id) != null) {
        changed = true;
      }
    }
    if (!changed) {
      return;
    }
    await _persistDeletedNotes(
      prefs,
      _sanitizeDeletedNotes(deletedNotes, now: DateTime.now()),
    );
  }

  Future<void> saveThemeMode(ThemeMode themeMode) {
    return _withStorageGuard('Tema kaydi', () async {
      final prefs = await SharedPreferences.getInstance();
      _requireWrite(
        await prefs.setString(_themeModeKey, ThemeController.encode(themeMode)),
        operation: 'Tema kaydi',
      );
      if (prefs.containsKey(_legacyThemeBoolKey)) {
        _requireWrite(
          await prefs.remove(_legacyThemeBoolKey),
          operation: 'Eski tema verisini temizleme',
        );
      }
    });
  }

  Future<ThemeMode> loadThemeMode() {
    return _withStorageGuard('Tema yukleme', () async {
      final prefs = await SharedPreferences.getInstance();

      final encodedMode = prefs.getString(_themeModeKey);
      if (encodedMode != null && encodedMode.isNotEmpty) {
        return ThemeController.decode(encodedMode);
      }

      if (prefs.containsKey(_legacyThemeBoolKey)) {
        final legacyDark = prefs.getBool(_legacyThemeBoolKey) ?? true;
        return legacyDark ? ThemeMode.dark : ThemeMode.light;
      }

      return ThemeController.defaultThemeMode;
    });
  }

  Future<void> clearAllData() {
    return _withStorageGuard('Veri temizleme', () async {
      final prefs = await SharedPreferences.getInstance();
      final noteIds = _uniqueIds(
        prefs.getStringList(_notesIndexKey) ?? <String>[],
      );
      for (final noteId in noteIds) {
        await _tryBestEffortRemove(prefs, _noteItemKey(noteId));
      }

      await _removeIfExists(prefs, _profileKey, operation: 'Profil temizleme');
      await _removeIfExists(
        prefs,
        _notesLegacyKey,
        operation: 'Eski not temizleme',
      );
      await _removeIfExists(
        prefs,
        _notesIndexKey,
        operation: 'Not indeks temizleme',
      );
      await _removeIfExists(prefs, _themeModeKey, operation: 'Tema temizleme');
      await _removeIfExists(
        prefs,
        _legacyThemeBoolKey,
        operation: 'Eski tema temizleme',
      );
      await _removeIfExists(
        prefs,
        _deletedNotesKey,
        operation: 'Silinen not temizleme',
      );
    });
  }

  Future<void> _removeIfExists(
    SharedPreferences prefs,
    String key, {
    required String operation,
  }) async {
    if (!prefs.containsKey(key)) {
      return;
    }
    _requireWrite(await prefs.remove(key), operation: operation);
  }

  Future<void> _tryBestEffortRemove(SharedPreferences prefs, String key) async {
    try {
      if (prefs.containsKey(key)) {
        await prefs.remove(key);
      }
    } catch (_) {
      // ignore cleanup errors intentionally
    }
  }

  Future<T> _withStorageGuard<T>(
    String operation,
    Future<T> Function() action,
  ) async {
    try {
      return await action();
    } on LocalStorageException {
      rethrow;
    } catch (error, stackTrace) {
      _logStorageError(operation, error, stackTrace);
      throw LocalStorageException('$operation basarisiz oldu.');
    }
  }

  void _requireWrite(bool success, {required String operation}) {
    if (!success) {
      throw LocalStorageException('$operation basarisiz oldu.');
    }
  }

  void _logStorageError(String context, Object error, StackTrace stackTrace) {
    assert(() {
      debugPrint('LocalStorageService [$context] error: $error\n$stackTrace');
      return true;
    }());
  }
}

class LocalStorageException implements Exception {
  const LocalStorageException(this.message);

  final String message;

  @override
  String toString() => message;
}

class _IndexedNotesLoad {
  const _IndexedNotesLoad({required this.notes, required this.repairRequired});

  final List<NoteItem> notes;
  final bool repairRequired;
}
