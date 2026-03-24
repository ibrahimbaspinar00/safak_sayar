import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/note_item.dart';
import '../models/soldier_profile.dart';
import '../services/local_storage_service.dart';
import '../utils/app_quotes.dart';

class AppStateService extends ChangeNotifier {
  AppStateService({LocalStorageService? storageService})
    : _storageService = storageService ?? LocalStorageService();

  final LocalStorageService _storageService;

  bool _isLoading = true;
  bool _isDarkMode = false;
  SoldierProfile? _profile;
  List<NoteItem> _notes = <NoteItem>[];

  bool get isLoading => _isLoading;
  bool get isDarkMode => _isDarkMode;
  SoldierProfile? get profile => _profile;
  List<NoteItem> get notes => List<NoteItem>.unmodifiable(_notes);

  String get dailyQuote {
    final now = DateTime.now();
    final dayIndex = int.parse(DateFormat('D').format(now));
    return AppQuotes.items[dayIndex % AppQuotes.items.length];
  }

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    _isDarkMode = await _storageService.loadThemeMode();
    _profile = await _storageService.loadProfile();
    _notes = await _storageService.loadNotes();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> saveProfile(SoldierProfile profile) async {
    _profile = profile;
    await _storageService.saveProfile(profile);
    notifyListeners();
  }

  Future<void> addNote(String rawContent) async {
    final content = rawContent.trim();
    if (content.isEmpty) {
      return;
    }

    final note = NoteItem(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      content: content,
      createdAt: DateTime.now(),
    );

    _notes = <NoteItem>[note, ..._notes];
    await _storageService.saveNotes(_notes);
    notifyListeners();
  }

  Future<void> deleteNote(String id) async {
    _notes = _notes.where((note) => note.id != id).toList();
    await _storageService.saveNotes(_notes);
    notifyListeners();
  }

  Future<void> toggleTheme(bool isDarkMode) async {
    _isDarkMode = isDarkMode;
    await _storageService.saveThemeMode(isDarkMode);
    notifyListeners();
  }

  Future<void> resetAllData() async {
    await _storageService.clearAllData();
    _profile = null;
    _notes = <NoteItem>[];
    _isDarkMode = false;
    notifyListeners();
  }
}
