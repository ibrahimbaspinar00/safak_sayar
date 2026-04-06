import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../config/note_limits.dart';
import '../models/note_item.dart';
import '../models/soldier_profile.dart';
import '../services/cloud_sync_service.dart';
import '../services/local_storage_service.dart';
import '../theme/theme_controller.dart';
import '../utils/app_quotes.dart';

class AppStateService extends ChangeNotifier {
  AppStateService({
    LocalStorageService? storageService,
    CloudSyncService? cloudSyncService,
  }) : _storageService = storageService ?? LocalStorageService(),
       _cloudSyncService = cloudSyncService ?? const NoopCloudSyncService();

  static const int maxNoteLength = NoteLimits.maxContentLength;
  static const int maxNoteCount = NoteLimits.maxCount;

  final LocalStorageService _storageService;
  final CloudSyncService _cloudSyncService;

  bool _isLoading = true;
  ThemeMode _themeMode = ThemeController.defaultThemeMode;
  SoldierProfile? _profile;
  List<NoteItem> _notes = <NoteItem>[];
  String? _errorMessage;
  bool _isCloudSyncActive = false;
  String? _cloudUserId;

  bool get isLoading => _isLoading;
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  SoldierProfile? get profile => _profile;
  List<NoteItem> get notes => List<NoteItem>.unmodifiable(_notes);
  bool get hasError => _errorMessage != null;
  String? get errorMessage => _errorMessage;
  bool get isCloudSyncActive => _isCloudSyncActive;
  String? get cloudUserId => _cloudUserId;

  String get dailyQuote {
    final now = DateTime.now();
    final dayIndex = int.parse(DateFormat('D').format(now));
    return AppQuotes.items[dayIndex % AppQuotes.items.length];
  }

  Future<void> initialize() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final startupErrors = <String>[];
    _themeMode = await _loadThemeModeSafely(startupErrors);
    _profile = await _loadProfileSafely(startupErrors);
    _notes = await _loadNotesSafely(startupErrors);
    await _syncCloudOnStartup(startupErrors);

    if (startupErrors.isNotEmpty) {
      _errorMessage =
          'Bazı veriler yüklenemedi (${startupErrors.join(', ')}). Güvenli varsayılanlarla devam edildi.';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<ThemeMode> _loadThemeModeSafely(List<String> startupErrors) async {
    try {
      return await _storageService.loadThemeMode();
    } catch (error, stackTrace) {
      startupErrors.add('tema');
      _logError('Tema yukleme', error, stackTrace);
      return ThemeController.defaultThemeMode;
    }
  }

  Future<SoldierProfile?> _loadProfileSafely(List<String> startupErrors) async {
    try {
      return await _storageService.loadProfile();
    } catch (error, stackTrace) {
      startupErrors.add('profil');
      _logError('Profil yukleme', error, stackTrace);
      return null;
    }
  }

  Future<List<NoteItem>> _loadNotesSafely(List<String> startupErrors) async {
    try {
      return await _storageService.loadNotes();
    } catch (error, stackTrace) {
      startupErrors.add('notlar');
      _logError('Not yukleme', error, stackTrace);
      return <NoteItem>[];
    }
  }

  Future<void> _syncCloudOnStartup(List<String> startupErrors) async {
    try {
      await _cloudSyncService.initialize();
      _isCloudSyncActive = _cloudSyncService.isAvailable;
      _cloudUserId = _cloudSyncService.userId;
    } catch (error, stackTrace) {
      startupErrors.add('bulut');
      _isCloudSyncActive = false;
      _cloudUserId = null;
      _logError('Bulut baglanti baslatma', error, stackTrace);
      return;
    }

    if (!_isCloudSyncActive) {
      return;
    }

    await _hydrateFromCloudIfNeeded(startupErrors);
    await _pushLocalStateToCloud(startupErrors);
  }

  Future<void> _hydrateFromCloudIfNeeded(List<String> startupErrors) async {
    if (!_isCloudSyncActive) {
      return;
    }

    if (_profile == null) {
      try {
        final remoteProfile = await _cloudSyncService.loadProfile();
        if (remoteProfile != null) {
          _profile = remoteProfile;
          await _storageService.saveProfile(remoteProfile);
        }
      } catch (error, stackTrace) {
        startupErrors.add('bulut-profil');
        _logError('Buluttan profil yukleme', error, stackTrace);
      }
    }

    if (_notes.isEmpty) {
      try {
        final remoteNotes = await _cloudSyncService.loadNotes();
        if (remoteNotes.isNotEmpty) {
          _notes = remoteNotes;
          await _storageService.saveNotes(remoteNotes);
        }
      } catch (error, stackTrace) {
        startupErrors.add('bulut-not');
        _logError('Buluttan not yukleme', error, stackTrace);
      }
    }
  }

  Future<void> _pushLocalStateToCloud(List<String> startupErrors) async {
    if (!_isCloudSyncActive) {
      return;
    }

    if (_profile != null) {
      try {
        await _cloudSyncService.saveProfile(_profile!);
      } catch (error, stackTrace) {
        startupErrors.add('profil-esitleme');
        _logError('Buluta profil esitleme', error, stackTrace);
      }
    }

    if (_notes.isNotEmpty) {
      try {
        await _cloudSyncService.saveNotes(_notes);
      } catch (error, stackTrace) {
        startupErrors.add('not-esitleme');
        _logError('Buluta not esitleme', error, stackTrace);
      }
    }
  }

  Future<void> _syncProfileToCloudBestEffort(SoldierProfile profile) async {
    try {
      await _cloudSyncService.initialize();
      _isCloudSyncActive = _cloudSyncService.isAvailable;
      _cloudUserId = _cloudSyncService.userId;
      if (!_isCloudSyncActive) {
        return;
      }
      await _cloudSyncService.saveProfile(profile);
    } catch (error, stackTrace) {
      _logError('Buluta profil kaydi', error, stackTrace);
    }
  }

  Future<void> _syncNoteUpsertToCloudBestEffort(NoteItem note) async {
    try {
      await _cloudSyncService.initialize();
      _isCloudSyncActive = _cloudSyncService.isAvailable;
      _cloudUserId = _cloudSyncService.userId;
      if (!_isCloudSyncActive) {
        return;
      }
      await _cloudSyncService.upsertNote(note);
    } catch (error, stackTrace) {
      _logError('Buluta not kaydi', error, stackTrace);
    }
  }

  Future<void> _syncNoteDeleteToCloudBestEffort(String noteId) async {
    try {
      await _cloudSyncService.initialize();
      _isCloudSyncActive = _cloudSyncService.isAvailable;
      _cloudUserId = _cloudSyncService.userId;
      if (!_isCloudSyncActive) {
        return;
      }
      await _cloudSyncService.deleteNote(noteId);
    } catch (error, stackTrace) {
      _logError('Buluttan not silme', error, stackTrace);
    }
  }

  Future<void> _clearCloudDataBestEffort() async {
    try {
      await _cloudSyncService.initialize();
      _isCloudSyncActive = _cloudSyncService.isAvailable;
      _cloudUserId = _cloudSyncService.userId;
      if (!_isCloudSyncActive) {
        return;
      }
      await _cloudSyncService.clearAllData();
    } catch (error, stackTrace) {
      _logError('Bulut veri temizleme', error, stackTrace);
    }
  }

  void clearError({bool notify = true}) {
    if (_errorMessage == null) {
      return;
    }
    _errorMessage = null;
    if (notify) {
      notifyListeners();
    }
  }

  Future<bool> loadSampleUser({bool notify = true}) async {
    final now = DateTime.now();
    final sampleProfile = _buildSampleProfile(now);
    final sampleNotes = _buildSampleNotes(now);

    try {
      await _storageService.saveProfile(sampleProfile);
      await _storageService.saveNotes(sampleNotes);
      _profile = sampleProfile;
      _notes = sampleNotes;
      _errorMessage = null;
      unawaited(_syncProfileToCloudBestEffort(sampleProfile));
      for (final note in sampleNotes) {
        unawaited(_syncNoteUpsertToCloudBestEffort(note));
      }
    } catch (error, stackTrace) {
      _setError('Örnek veriler yüklenemedi.', error, stackTrace);
      if (notify) {
        notifyListeners();
      }
      return false;
    }

    if (notify) {
      notifyListeners();
    }
    return true;
  }

  SoldierProfile _buildSampleProfile(DateTime now) {
    final deliveryDate = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(const Duration(days: 96));
    final dischargeDate = deliveryDate.add(const Duration(days: 365));

    return SoldierProfile(
      fullName: 'Ahmet Yilmaz',
      hometown: 'Ankara',
      dutyCity: 'Isparta',
      unitName: '40. Piyade Egitim Alayi',
      deliveryDate: deliveryDate,
      dischargeDate: dischargeDate,
      shortNote:
          'Ilk hedefim sureci planli ve motive sekilde tamamlamak. Her hafta ailemi aramayi unutmuyorum.',
    );
  }

  List<NoteItem> _buildSampleNotes(DateTime now) {
    return <NoteItem>[
      NoteItem(
        id: 'sample-note-1',
        content:
            'Bu hafta izin tarihlerini netlestirmek icin komutanla tekrar konus.',
        createdAt: now.subtract(const Duration(days: 1, hours: 4)),
      ),
      NoteItem(
        id: 'sample-note-2',
        content:
            'Aileye hafta sonu video aramasi yap. Bir sonraki sevk evraki icin hatirlatici kur.',
        createdAt: now.subtract(const Duration(days: 3, hours: 2)),
      ),
    ];
  }

  Future<bool> saveProfile(SoldierProfile profile) async {
    try {
      await _storageService.saveProfile(profile);
      _profile = profile;
      _errorMessage = null;
      unawaited(_syncProfileToCloudBestEffort(profile));
      notifyListeners();
      return true;
    } catch (error, stackTrace) {
      _setError('Profil bilgileri kaydedilemedi.', error, stackTrace);
      notifyListeners();
      return false;
    }
  }

  Future<bool> addNote(String rawContent) async {
    final content = rawContent.trim();
    if (content.isEmpty) {
      return false;
    }
    if (content.length > maxNoteLength) {
      _errorMessage = 'Not en fazla $maxNoteLength karakter olabilir.';
      notifyListeners();
      return false;
    }
    if (_notes.length >= maxNoteCount) {
      _errorMessage = 'En fazla $maxNoteCount not saklanabilir.';
      notifyListeners();
      return false;
    }

    final note = NoteItem(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      content: content,
      createdAt: DateTime.now(),
    );

    try {
      await _storageService.addNote(note);
      _notes = <NoteItem>[note, ..._notes];
      _errorMessage = null;
      unawaited(_syncNoteUpsertToCloudBestEffort(note));
      notifyListeners();
      return true;
    } catch (error, stackTrace) {
      _setError('Not kaydedilemedi.', error, stackTrace);
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteNote(String id) async {
    try {
      await _storageService.deleteNote(id);
      _notes = _notes.where((note) => note.id != id).toList();
      _errorMessage = null;
      unawaited(_syncNoteDeleteToCloudBestEffort(id));
      notifyListeners();
      return true;
    } catch (error, stackTrace) {
      _setError('Not silinemedi.', error, stackTrace);
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateNote({
    required String id,
    required String rawContent,
  }) async {
    final content = rawContent.trim();
    if (content.isEmpty) {
      _errorMessage = 'Not boş olamaz.';
      notifyListeners();
      return false;
    }
    if (content.length > maxNoteLength) {
      _errorMessage = 'Not en fazla $maxNoteLength karakter olabilir.';
      notifyListeners();
      return false;
    }

    final existingIndex = _notes.indexWhere((note) => note.id == id);
    if (existingIndex < 0) {
      _errorMessage = 'Güncellenecek not bulunamadı.';
      notifyListeners();
      return false;
    }

    final existing = _notes[existingIndex];
    final updatedNote = NoteItem(
      id: existing.id,
      content: content,
      createdAt: existing.createdAt,
    );

    try {
      await _storageService.updateNote(updatedNote);
      final nextNotes = List<NoteItem>.from(_notes);
      nextNotes[existingIndex] = updatedNote;
      _notes = nextNotes;
      _errorMessage = null;
      unawaited(_syncNoteUpsertToCloudBestEffort(updatedNote));
      notifyListeners();
      return true;
    } catch (error, stackTrace) {
      _setError('Not güncellenemedi.', error, stackTrace);
      notifyListeners();
      return false;
    }
  }

  Future<bool> setThemeMode(ThemeMode themeMode) async {
    try {
      await _storageService.saveThemeMode(themeMode);
      _themeMode = themeMode;
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (error, stackTrace) {
      _setError('Tema ayarı kaydedilemedi.', error, stackTrace);
      notifyListeners();
      return false;
    }
  }

  Future<bool> resetAllData() async {
    try {
      await _storageService.clearAllData();
      _profile = null;
      _notes = <NoteItem>[];
      _themeMode = ThemeController.defaultThemeMode;
      _errorMessage = null;
      unawaited(_clearCloudDataBestEffort());
      notifyListeners();
      return true;
    } catch (error, stackTrace) {
      _setError('Veriler sıfırlanamadı.', error, stackTrace);
      notifyListeners();
      return false;
    }
  }

  void _setError(String message, Object error, StackTrace stackTrace) {
    _errorMessage = message;
    _logError(message, error, stackTrace);
  }

  void _logError(String context, Object error, StackTrace stackTrace) {
    assert(() {
      debugPrint('AppStateService [$context] error: $error\n$stackTrace');
      return true;
    }());
  }
}
