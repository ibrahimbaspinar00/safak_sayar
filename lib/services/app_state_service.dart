import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../config/note_limits.dart';
import '../models/note_item.dart';
import '../models/soldier_profile.dart';
import '../services/auth_service.dart';
import '../services/cloud_sync_service.dart';
import '../services/local_storage_service.dart';
import '../theme/theme_controller.dart';
import '../utils/app_quotes.dart';

enum CloudSyncStatus { localOnly, connecting, connected, synced, error }

class AppStateService extends ChangeNotifier {
  AppStateService({
    LocalStorageService? storageService,
    AuthService? authService,
    CloudSyncService? cloudSyncService,
    this.allowCloudWithoutAuth = false,
  }) : _storageService = storageService ?? LocalStorageService(),
       _authService = authService ?? NoopAuthService(),
       _cloudSyncService = cloudSyncService ?? const NoopCloudSyncService();

  static const int maxNoteLength = NoteLimits.maxContentLength;
  static const int maxNoteCount = NoteLimits.maxCount;

  final LocalStorageService _storageService;
  final AuthService _authService;
  final CloudSyncService _cloudSyncService;
  final bool allowCloudWithoutAuth;

  bool _isLoading = true;
  ThemeMode _themeMode = ThemeController.defaultThemeMode;
  SoldierProfile? _profile;
  List<NoteItem> _notes = <NoteItem>[];
  String? _errorMessage;
  bool _isCloudSyncActive = false;
  String? _cloudUserId;
  CloudSyncStatus _cloudSyncStatus = CloudSyncStatus.localOnly;
  String? _cloudSyncStatusDetail;
  DateTime? _lastCloudSyncAt;
  User? _authUser;
  StreamSubscription<User?>? _authStateSubscription;

  bool get isLoading => _isLoading;
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  SoldierProfile? get profile => _profile;
  List<NoteItem> get notes => List<NoteItem>.unmodifiable(_notes);
  bool get hasError => _errorMessage != null;
  String? get errorMessage => _errorMessage;
  bool get isCloudSyncActive => _isCloudSyncActive;
  String? get cloudUserId => _cloudUserId;
  CloudSyncStatus get cloudSyncStatus => _cloudSyncStatus;
  String? get cloudSyncStatusDetail => _cloudSyncStatusDetail;
  DateTime? get lastCloudSyncAt => _lastCloudSyncAt;
  User? get authUser => _authUser;
  bool get isSignedIn => _authUser != null && !_authUser!.isAnonymous;

  String? get userDisplayName {
    final rawName = _authUser?.displayName?.trim();
    if (rawName != null && rawName.isNotEmpty) {
      return rawName;
    }

    final email = _authUser?.email?.trim();
    if (email != null && email.isNotEmpty) {
      return email.split('@').first;
    }
    return null;
  }

  String? get userEmail => _authUser?.email;

  String get authMethodLabel {
    final providers = _authUser?.providerData;
    if (providers != null) {
      for (final provider in providers) {
        if (provider.providerId == GoogleAuthProvider.PROVIDER_ID) {
          return 'Google ile bağlı';
        }
        if (provider.providerId == EmailAuthProvider.PROVIDER_ID) {
          return 'E-posta ile giriş yaptı';
        }
      }
    }
    return isSignedIn ? 'Kimlik doğrulandı' : 'Giriş yapılmadı';
  }

  bool get _supportsCloudSync => _cloudSyncService is! NoopCloudSyncService;
  bool get _canUseCloudSync =>
      _supportsCloudSync && (isSignedIn || allowCloudWithoutAuth);

  String get dailyQuote {
    final now = DateTime.now();
    final dayIndex = int.parse(DateFormat('D').format(now));
    return AppQuotes.items[dayIndex % AppQuotes.items.length];
  }

  Future<void> initialize() async {
    _isLoading = true;
    _errorMessage = null;
    _setCloudStatus(
      _supportsCloudSync
          ? CloudSyncStatus.connecting
          : CloudSyncStatus.localOnly,
      detail: null,
    );
    notifyListeners();

    final startupErrors = <String>[];
    _themeMode = await _loadThemeModeSafely(startupErrors);
    _profile = await _loadProfileSafely(startupErrors);
    _notes = await _loadNotesSafely(startupErrors);
    await _initializeAuthState(startupErrors);
    await _syncCloudOnStartup(startupErrors);

    if (startupErrors.isNotEmpty) {
      _errorMessage =
          'Bazı veriler yüklenemedi (${startupErrors.join(', ')}). Güvenli varsayılanlarla devam edildi.';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _initializeAuthState(List<String> startupErrors) async {
    try {
      _authUser = _authService.currentUser;
      _authStateSubscription ??= _authService.authStateChanges().listen(
        _handleAuthStateChanged,
        onError: (Object error, StackTrace stackTrace) {
          _logError('Auth state degisimi', error, stackTrace);
        },
      );
    } catch (error, stackTrace) {
      startupErrors.add('kimlik');
      _authUser = null;
      _logError('Auth baslatma', error, stackTrace);
    }
  }

  void _handleAuthStateChanged(User? user) {
    final changed =
        _authUser?.uid != user?.uid ||
        _authUser?.isAnonymous != user?.isAnonymous;
    _authUser = user;

    if (!changed) {
      return;
    }

    if (!_canUseCloudSync) {
      _isCloudSyncActive = false;
      _cloudUserId = null;
      _setCloudStatus(
        CloudSyncStatus.localOnly,
        detail: 'Bulut yedekleme için giriş yapmalısın.',
      );
      notifyListeners();
      return;
    }

    unawaited(_syncCloudAfterAuthChange());
  }

  Future<void> _syncCloudAfterAuthChange() async {
    final syncErrors = <String>[];
    await _syncCloudOnStartup(syncErrors);
    if (!_isLoading) {
      notifyListeners();
    }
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
    if (!_canUseCloudSync) {
      _isCloudSyncActive = false;
      _cloudUserId = null;
      _setCloudStatus(
        CloudSyncStatus.localOnly,
        detail: _supportsCloudSync
            ? 'Bulut yedekleme için giriş yapmalısın.'
            : null,
      );
      return;
    }

    try {
      _setCloudStatus(CloudSyncStatus.connecting, detail: null);
      await _cloudSyncService.initialize();
      _isCloudSyncActive = _cloudSyncService.isAvailable;
      _cloudUserId = _cloudSyncService.userId;
    } catch (error, stackTrace) {
      startupErrors.add('bulut');
      _isCloudSyncActive = false;
      _cloudUserId = null;
      _setCloudStatus(
        CloudSyncStatus.error,
        detail: 'Bulut bağlantısı başlatılamadı. Tekrar giriş yapmayı dene.',
      );
      _logError('Bulut baglanti baslatma', error, stackTrace);
      return;
    }

    if (!_isCloudSyncActive) {
      _setCloudStatus(
        CloudSyncStatus.localOnly,
        detail: 'Bulut servisi kullanılamıyor. Yerel modda devam ediliyor.',
      );
      return;
    }

    _setCloudStatus(CloudSyncStatus.connected, detail: null);
    await _hydrateFromCloudIfNeeded(startupErrors);
    await _pushLocalStateToCloud(startupErrors);

    final hasCloudError = startupErrors.any(
      (value) => value == 'bulut-profil' || value == 'bulut-not',
    );
    final hasCloudWriteError = startupErrors.any(
      (value) => value == 'profil-esitleme' || value == 'not-esitleme',
    );

    if (hasCloudError || hasCloudWriteError) {
      _setCloudStatus(
        CloudSyncStatus.error,
        detail: 'Bulut eşitlemede kısmi sorun yaşandı. Yerel veri korunuyor.',
      );
      return;
    }

    _lastCloudSyncAt = DateTime.now();
    _setCloudStatus(CloudSyncStatus.synced, detail: null);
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

  Future<void> _syncProfileToCloudBestEffort(SoldierProfile profile) {
    return _runCloudTaskBestEffort(
      operation: 'Buluta profil kaydi',
      action: () => _cloudSyncService.saveProfile(profile),
    );
  }

  Future<void> _syncNoteUpsertToCloudBestEffort(NoteItem note) {
    return _runCloudTaskBestEffort(
      operation: 'Buluta not kaydi',
      action: () => _cloudSyncService.upsertNote(note),
    );
  }

  Future<void> _syncNoteDeleteToCloudBestEffort(String noteId) {
    return _runCloudTaskBestEffort(
      operation: 'Buluttan not silme',
      action: () => _cloudSyncService.deleteNote(noteId),
    );
  }

  Future<void> _clearCloudDataBestEffort() {
    return _runCloudTaskBestEffort(
      operation: 'Bulut veri temizleme',
      action: _cloudSyncService.clearAllData,
      successStatus: CloudSyncStatus.connected,
    );
  }

  Future<void> _runCloudTaskBestEffort({
    required String operation,
    required Future<void> Function() action,
    CloudSyncStatus successStatus = CloudSyncStatus.synced,
  }) async {
    if (!_canUseCloudSync) {
      _isCloudSyncActive = false;
      _cloudUserId = null;
      _setCloudStatus(
        CloudSyncStatus.localOnly,
        detail: _supportsCloudSync
            ? 'Bulut eşitleme için önce giriş yapmalısın.'
            : null,
        notify: true,
      );
      return;
    }

    try {
      _setCloudStatus(CloudSyncStatus.connecting, detail: null, notify: true);
      await _cloudSyncService.initialize();
      _isCloudSyncActive = _cloudSyncService.isAvailable;
      _cloudUserId = _cloudSyncService.userId;
      if (!_isCloudSyncActive) {
        _setCloudStatus(
          CloudSyncStatus.localOnly,
          detail: 'Bulut servisi kullanılamıyor. Yerel modda devam ediliyor.',
          notify: true,
        );
        return;
      }

      _setCloudStatus(CloudSyncStatus.connected, detail: null, notify: true);
      await action();
      _lastCloudSyncAt = DateTime.now();
      _setCloudStatus(successStatus, detail: null, notify: true);
    } catch (error, stackTrace) {
      _setCloudStatus(
        CloudSyncStatus.error,
        detail:
            'Bağlantı veya yetki hatası nedeniyle bulut eşitleme yapılamadı.',
        notify: true,
      );
      _logError(operation, error, stackTrace);
    }
  }

  void _setCloudStatus(
    CloudSyncStatus status, {
    required String? detail,
    bool notify = false,
  }) {
    final changed =
        _cloudSyncStatus != status || _cloudSyncStatusDetail != detail;
    _cloudSyncStatus = status;
    _cloudSyncStatusDetail = detail;
    if (notify && changed) {
      notifyListeners();
    }
  }

  Future<bool> signInWithGoogle() async {
    try {
      await _authService.signInWithGoogle();
      _authUser = _authService.currentUser;
      _errorMessage = null;
      await _syncCloudAfterAuthChange();
      return true;
    } catch (error, stackTrace) {
      final mapped = mapAuthException(error);
      _setError(_authErrorMessage(mapped), error, stackTrace);
      notifyListeners();
      return false;
    }
  }

  Future<bool> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    try {
      await _authService.signInWithEmailPassword(
        email: email,
        password: password,
      );
      _authUser = _authService.currentUser;
      _errorMessage = null;
      await _syncCloudAfterAuthChange();
      return true;
    } catch (error, stackTrace) {
      final mapped = mapAuthException(error);
      _setError(_authErrorMessage(mapped), error, stackTrace);
      notifyListeners();
      return false;
    }
  }

  Future<bool> signUpWithEmailPassword({
    required String email,
    required String password,
  }) async {
    try {
      await _authService.signUpWithEmailPassword(
        email: email,
        password: password,
      );
      _authUser = _authService.currentUser;
      _errorMessage = null;
      await _syncCloudAfterAuthChange();
      return true;
    } catch (error, stackTrace) {
      final mapped = mapAuthException(error);
      _setError(_authErrorMessage(mapped), error, stackTrace);
      notifyListeners();
      return false;
    }
  }

  Future<bool> signOutUser() async {
    try {
      await _authService.signOut();
      _authUser = null;
      _isCloudSyncActive = false;
      _cloudUserId = null;
      _cloudSyncStatus = CloudSyncStatus.localOnly;
      _cloudSyncStatusDetail =
          'Çıkış yapıldı. Bulut eşitleme için tekrar giriş yap.';
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (error, stackTrace) {
      _setError('Çıkış yapılamadı.', error, stackTrace);
      notifyListeners();
      return false;
    }
  }

  String _authErrorMessage(AuthFlowException error) {
    switch (error.code) {
      case AuthErrorCode.invalidCredentials:
        return 'E-posta veya şifre hatalı.';
      case AuthErrorCode.invalidEmail:
        return 'E-posta adresi geçerli değil.';
      case AuthErrorCode.userNotFound:
        return 'Bu e-posta ile kayıtlı bir hesap bulunamadı.';
      case AuthErrorCode.wrongPassword:
        return 'Şifre yanlış. Lütfen tekrar dene.';
      case AuthErrorCode.emailAlreadyInUse:
        return 'Bu e-posta adresi zaten kullanımda.';
      case AuthErrorCode.weakPassword:
        return 'Şifre çok zayıf. En az 6 karakter kullan.';
      case AuthErrorCode.networkError:
        return 'İnternet bağlantısı yok. Lütfen bağlantını kontrol et.';
      case AuthErrorCode.tooManyRequests:
        return 'Çok fazla deneme yapıldı. Lütfen biraz sonra tekrar dene.';
      case AuthErrorCode.googleCancelled:
        return 'Google ile giriş iptal edildi.';
      case AuthErrorCode.firebaseUnavailable:
        return 'Firebase bağlantısı hazır değil. Lütfen tekrar dene.';
      case AuthErrorCode.unknown:
        return 'Giriş işlemi sırasında beklenmeyen bir hata oluştu.';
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

  @override
  void dispose() {
    _authStateSubscription?.cancel();
    super.dispose();
  }
}
