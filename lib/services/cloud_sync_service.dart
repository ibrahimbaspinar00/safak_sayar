import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../config/note_limits.dart';
import '../models/note_item.dart';
import '../models/soldier_profile.dart';

abstract class CloudSyncService {
  const CloudSyncService();

  bool get isAvailable;
  String? get userId;

  Future<void> initialize();
  Future<SoldierProfile?> loadProfile();
  Future<List<NoteItem>> loadNotes();
  Future<void> saveProfile(SoldierProfile profile);
  Future<void> saveNotes(List<NoteItem> notes);
  Future<void> upsertNote(NoteItem note);
  Future<void> deleteNote(String id);
  Future<void> clearAllData();
  void resetSession();
}

class NoopCloudSyncService extends CloudSyncService {
  const NoopCloudSyncService();

  @override
  bool get isAvailable => false;

  @override
  String? get userId => null;

  @override
  Future<void> initialize() async {}

  @override
  Future<SoldierProfile?> loadProfile() async => null;

  @override
  Future<List<NoteItem>> loadNotes() async => <NoteItem>[];

  @override
  Future<void> saveProfile(SoldierProfile profile) async {}

  @override
  Future<void> saveNotes(List<NoteItem> notes) async {}

  @override
  Future<void> upsertNote(NoteItem note) async {}

  @override
  Future<void> deleteNote(String id) async {}

  @override
  Future<void> clearAllData() async {}

  @override
  void resetSession() {}
}

class FirebaseCloudSyncService extends CloudSyncService {
  FirebaseCloudSyncService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  bool _initialized = false;
  String? _userId;
  static const Duration _operationTimeout = Duration(seconds: 12);

  @override
  bool get isAvailable => _initialized && _userId != null;

  @override
  String? get userId => _userId;

  @override
  Future<void> initialize() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null || currentUser.isAnonymous) {
      resetSession();
      throw const CloudSyncException(
        'Bulut esitleme icin giris yapilmasi gerekiyor.',
      );
    }

    if (_initialized && _userId == currentUser.uid) {
      return;
    }

    _userId = currentUser.uid;
    _initialized = true;
  }

  @override
  Future<SoldierProfile?> loadProfile() async {
    final profileMap = await _runWithReadyUser<Map<String, dynamic>?>(() async {
      final userSnapshot = await _userDocRef.get();
      final data = userSnapshot.data();
      if (data == null) {
        return null;
      }
      final profileRaw = data['profile'];
      if (profileRaw is! Map<String, dynamic>) {
        return null;
      }
      final profileUpdatedAt = _parseDateTime(data['profileUpdatedAt']);
      if (profileUpdatedAt == null) {
        return profileRaw;
      }
      return <String, dynamic>{
        ...profileRaw,
        'updatedAt': profileRaw['updatedAt'] ?? profileUpdatedAt,
      };
    }, operation: 'Bulut profil yukleme');

    if (profileMap == null) {
      return null;
    }

    return SoldierProfile.fromJson(_normalizeProfileMap(profileMap));
  }

  @override
  Future<List<NoteItem>> loadNotes() async {
    final notes = await _runWithReadyUser<List<NoteItem>>(() async {
      final querySnapshot = await _notesCollectionRef
          .orderBy('createdAt', descending: true)
          .limit(NoteLimits.maxCount)
          .get();

      final loaded = <NoteItem>[];
      for (final doc in querySnapshot.docs) {
        final parsed = _parseNoteDocument(doc.id, doc.data());
        if (parsed != null) {
          loaded.add(parsed);
        }
      }
      return loaded;
    }, operation: 'Bulut not yukleme');

    return notes;
  }

  @override
  Future<void> saveProfile(SoldierProfile profile) {
    return _runWithReadyUser<void>(() async {
      await _userDocRef.set({
        'profile': _profileToFirestore(profile),
        'profileUpdatedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }, operation: 'Bulut profil kaydi');
  }

  @override
  Future<void> saveNotes(List<NoteItem> notes) {
    return _runWithReadyUser<void>(() async {
      final sanitized = _sanitizeNotes(notes);
      final keepIds = sanitized.map((note) => note.id).toSet();

      final existingNotes = await _notesCollectionRef.get();
      final operations = <void Function(WriteBatch)>[];

      for (final note in sanitized) {
        operations.add((batch) {
          batch.set(
            _notesCollectionRef.doc(note.id),
            _noteToFirestore(note),
            SetOptions(merge: true),
          );
        });
      }

      for (final doc in existingNotes.docs) {
        if (!keepIds.contains(doc.id)) {
          operations.add((batch) => batch.delete(doc.reference));
        }
      }

      operations.add((batch) {
        batch.set(_userDocRef, {
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      });

      await _commitInChunks(operations);
    }, operation: 'Bulut not toplu kaydi');
  }

  @override
  Future<void> upsertNote(NoteItem note) {
    return _runWithReadyUser<void>(() async {
      final normalized = _normalizeNote(note);
      if (normalized == null) {
        throw const CloudSyncException('Bulut not verisi gecersiz.');
      }

      final batch = _firestore.batch();
      batch.set(
        _notesCollectionRef.doc(normalized.id),
        _noteToFirestore(normalized),
        SetOptions(merge: true),
      );
      batch.set(_userDocRef, {
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      await batch.commit();
    }, operation: 'Bulut not kaydi');
  }

  @override
  Future<void> deleteNote(String id) {
    return _runWithReadyUser<void>(() async {
      final trimmedId = id.trim();
      if (trimmedId.isEmpty) {
        throw const CloudSyncException('Silinecek bulut not kimligi gecersiz.');
      }

      final batch = _firestore.batch();
      batch.delete(_notesCollectionRef.doc(trimmedId));
      batch.set(_userDocRef, {
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      await batch.commit();
    }, operation: 'Bulut not silme');
  }

  @override
  Future<void> clearAllData() {
    return _runWithReadyUser<void>(() async {
      final noteDocs = await _notesCollectionRef.get();
      final operations = <void Function(WriteBatch)>[];

      for (final doc in noteDocs.docs) {
        operations.add((batch) => batch.delete(doc.reference));
      }
      operations.add((batch) => batch.delete(_userDocRef));

      await _commitInChunks(operations);
    }, operation: 'Bulut veri temizleme');
  }

  DocumentReference<Map<String, dynamic>> get _userDocRef {
    return _firestore.collection('users').doc(_requireUserId());
  }

  CollectionReference<Map<String, dynamic>> get _notesCollectionRef {
    return _userDocRef.collection('notes');
  }

  Future<T> _runWithReadyUser<T>(
    Future<T> Function() action, {
    required String operation,
  }) async {
    try {
      await initialize().timeout(_operationTimeout);
      return await action().timeout(_operationTimeout);
    } on TimeoutException catch (error, stackTrace) {
      _logError(operation, error, stackTrace);
      throw CloudSyncException('$operation zaman asimina ugradi.');
    } on FirebaseAuthException catch (error, stackTrace) {
      _logError(operation, error, stackTrace);
      throw CloudSyncException('$operation kimlik dogrulama hatasi.');
    } on FirebaseException catch (error, stackTrace) {
      _logError(operation, error, stackTrace);
      throw CloudSyncException('$operation bulut servisi hatasi.');
    } on CloudSyncException {
      rethrow;
    } catch (error, stackTrace) {
      _logError(operation, error, stackTrace);
      throw CloudSyncException('$operation basarisiz oldu.');
    }
  }

  List<NoteItem> _sanitizeNotes(List<NoteItem> notes) {
    final seen = <String>{};
    final result = <NoteItem>[];

    for (final note in notes) {
      final normalized = _normalizeNote(note);
      if (normalized == null || seen.contains(normalized.id)) {
        continue;
      }
      if (result.length >= NoteLimits.maxCount) {
        break;
      }
      seen.add(normalized.id);
      result.add(normalized);
    }
    return result;
  }

  NoteItem? _normalizeNote(NoteItem note) {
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

  NoteItem? _parseNoteDocument(String fallbackId, Map<String, dynamic> data) {
    final idRaw = data['id'];
    final id = (idRaw is String ? idRaw : fallbackId).trim();
    final content = (data['content'] as String? ?? '').trim();
    if (id.isEmpty || content.isEmpty) {
      return null;
    }
    if (content.length > NoteLimits.maxContentLength) {
      return null;
    }

    final createdAt = _parseDateTime(data['createdAt']) ?? DateTime.now();
    final updatedAt = _parseDateTime(data['updatedAt']) ?? createdAt;
    return NoteItem(
      id: id,
      content: content,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> _profileToFirestore(SoldierProfile profile) {
    final updatedAt = profile.updatedAt ?? DateTime.now();
    return <String, dynamic>{
      'fullName': profile.fullName,
      'hometown': profile.hometown,
      'dutyCity': profile.dutyCity,
      'unitName': profile.unitName,
      'deliveryDate': Timestamp.fromDate(profile.deliveryDate),
      'dischargeDate': Timestamp.fromDate(profile.dischargeDate),
      'shortNote': profile.shortNote,
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  Map<String, dynamic> _noteToFirestore(NoteItem note) {
    final updatedAt = note.updatedAt ?? note.createdAt;
    return <String, dynamic>{
      'id': note.id,
      'content': note.content,
      'createdAt': Timestamp.fromDate(note.createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  Map<String, dynamic> _normalizeProfileMap(Map<String, dynamic> source) {
    return <String, dynamic>{
      'fullName': (source['fullName'] as String? ?? '').trim(),
      'hometown': (source['hometown'] as String? ?? '').trim(),
      'dutyCity': (source['dutyCity'] as String? ?? '').trim(),
      'unitName': (source['unitName'] as String? ?? '').trim(),
      'deliveryDate': (_parseDateTime(source['deliveryDate']) ?? DateTime.now())
          .toIso8601String(),
      'dischargeDate':
          (_parseDateTime(source['dischargeDate']) ?? DateTime.now())
              .toIso8601String(),
      'shortNote': (source['shortNote'] as String? ?? '').trim(),
      'updatedAt':
          (_parseDateTime(source['updatedAt']) ?? DateTime.now())
              .toIso8601String(),
    };
  }

  DateTime? _parseDateTime(Object? raw) {
    if (raw is Timestamp) {
      return raw.toDate();
    }
    if (raw is DateTime) {
      return raw;
    }
    if (raw is String) {
      return DateTime.tryParse(raw);
    }
    return null;
  }

  Future<void> _commitInChunks(
    List<void Function(WriteBatch)> operations,
  ) async {
    const chunkSize = 400;
    var index = 0;

    while (index < operations.length) {
      final batch = _firestore.batch();
      final end = (index + chunkSize < operations.length)
          ? index + chunkSize
          : operations.length;

      for (var i = index; i < end; i++) {
        operations[i](batch);
      }

      await batch.commit();
      index = end;
    }
  }

  String _requireUserId() {
    final uid = _userId;
    if (uid == null || uid.isEmpty) {
      throw const CloudSyncException('Bulut kimligi hazir degil.');
    }
    return uid;
  }

  @override
  void resetSession() {
    _initialized = false;
    _userId = null;
  }

  void _logError(String context, Object error, StackTrace stackTrace) {
    assert(() {
      debugPrint(
        'FirebaseCloudSyncService [$context] error: $error\n$stackTrace',
      );
      return true;
    }());
  }
}

class CloudSyncException implements Exception {
  const CloudSyncException(this.message);

  final String message;

  @override
  String toString() => message;
}
