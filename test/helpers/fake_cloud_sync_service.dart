import 'package:safak_sayar/models/note_item.dart';
import 'package:safak_sayar/models/soldier_profile.dart';
import 'package:safak_sayar/services/cloud_sync_service.dart';

class InMemoryCloudBackend {
  SoldierProfile? profile;
  final Map<String, NoteItem> notesById = <String, NoteItem>{};
}

class FakeCloudSyncService extends CloudSyncService {
  FakeCloudSyncService({
    required InMemoryCloudBackend backend,
    this.failInitialize = false,
    this.failRead = false,
    this.failWrite = false,
    this.forceUnavailableAfterInitialize = false,
    this.userIdValue = 'uid-test-123',
  }) : _backend = backend;

  final InMemoryCloudBackend _backend;
  final bool failInitialize;
  final bool failRead;
  final bool failWrite;
  final bool forceUnavailableAfterInitialize;
  final String userIdValue;

  bool _initialized = false;
  String? _userId;

  @override
  bool get isAvailable =>
      _initialized && _userId != null && !forceUnavailableAfterInitialize;

  @override
  String? get userId => _userId;

  @override
  Future<void> initialize() async {
    if (failInitialize) {
      throw const CloudSyncException('init failed');
    }
    _initialized = true;
    _userId = userIdValue;
  }

  @override
  Future<SoldierProfile?> loadProfile() async {
    _ensureReady();
    if (failRead) {
      throw const CloudSyncException('read failed');
    }
    return _backend.profile;
  }

  @override
  Future<List<NoteItem>> loadNotes() async {
    _ensureReady();
    if (failRead) {
      throw const CloudSyncException('read failed');
    }

    final notes = _backend.notesById.values.toList(growable: false)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return notes;
  }

  @override
  Future<void> saveProfile(SoldierProfile profile) async {
    _ensureReady();
    if (failWrite) {
      throw const CloudSyncException('write failed');
    }
    _backend.profile = profile;
  }

  @override
  Future<void> saveNotes(List<NoteItem> notes) async {
    _ensureReady();
    if (failWrite) {
      throw const CloudSyncException('write failed');
    }

    _backend.notesById
      ..clear()
      ..addEntries(notes.map((note) => MapEntry(note.id, note)));
  }

  @override
  Future<void> upsertNote(NoteItem note) async {
    _ensureReady();
    if (failWrite) {
      throw const CloudSyncException('write failed');
    }
    _backend.notesById[note.id] = note;
  }

  @override
  Future<void> deleteNote(String id) async {
    _ensureReady();
    if (failWrite) {
      throw const CloudSyncException('write failed');
    }
    _backend.notesById.remove(id);
  }

  @override
  Future<void> clearAllData() async {
    _ensureReady();
    if (failWrite) {
      throw const CloudSyncException('write failed');
    }
    _backend.profile = null;
    _backend.notesById.clear();
  }

  @override
  void resetSession() {
    _initialized = false;
    _userId = null;
  }

  void _ensureReady() {
    if (!isAvailable) {
      throw const CloudSyncException('service unavailable');
    }
  }
}
