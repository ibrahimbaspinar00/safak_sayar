import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/note_item.dart';
import '../models/soldier_profile.dart';

class LocalStorageService {
  static const String _profileKey = 'soldier_profile';
  static const String _notesKey = 'military_notes';
  static const String _themeKey = 'is_dark_mode';

  Future<void> saveProfile(SoldierProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(profile.toJson());
    await prefs.setString(_profileKey, encoded);
  }

  Future<SoldierProfile?> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_profileKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return SoldierProfile.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveNotes(List<NoteItem> notes) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = notes.map((note) => jsonEncode(note.toJson())).toList();
    await prefs.setStringList(_notesKey, encoded);
  }

  Future<List<NoteItem>> loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final items = prefs.getStringList(_notesKey) ?? <String>[];

    final notes = <NoteItem>[];
    for (final item in items) {
      try {
        final decoded = jsonDecode(item) as Map<String, dynamic>;
        notes.add(NoteItem.fromJson(decoded));
      } catch (_) {
        continue;
      }
    }

    notes.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return notes;
  }

  Future<void> saveThemeMode(bool isDarkMode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, isDarkMode);
  }

  Future<bool> loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_themeKey) ?? false;
  }

  Future<void> clearAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_profileKey);
    await prefs.remove(_notesKey);
    await prefs.remove(_themeKey);
  }
}
