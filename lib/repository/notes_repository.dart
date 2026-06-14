// ignore_for_file: prefer_initializing_formals
import '../data/local/notes_local_datasource.dart';
import '../data/remote/notes_remote_datasource.dart';
import '../models/note.dart';
import '../models/sync_status.dart';

enum ConflictResolution { keepLocal, keepServer }

class NotesRepository {
  final NotesLocalDatasource _local;
  final NotesRemoteDatasource _remote;

  NotesRepository({
    required NotesLocalDatasource local,
    required NotesRemoteDatasource remote,
  })  : _local = local, _remote = remote;

  List<Note> getNotes() => _local.getAllNotes();

  Note? getNoteById(String id) => _local.getNoteById(id);

  Future<void> createNote(Note note) async {
    await _local.saveNote(note);
  }

  Future<void> updateNote(Note note) async {
    note.syncStatus = SyncStatus.pending;
    note.updatedAt = DateTime.now();
    await _local.saveNote(note);
  }

  Future<void> deleteNote(String id) async {
    final note = _local.getNoteById(id);
    if (note == null) return;

    if (note.serverUpdatedAt == null) {
      // Never reached the server, safe to remove immediately.
      await _local.hardDeleteNote(id);
    } else {
      note.isDeleted = true;
      note.syncStatus = SyncStatus.pending;
      await _local.saveNote(note);
    }
  }

  Future<void> resolveConflict(
      String id, ConflictResolution resolution) async {
    final note = _local.getNoteById(id);
    if (note == null || note.syncStatus != SyncStatus.conflict) return;

    if (resolution == ConflictResolution.keepLocal) {
      // Advance serverUpdatedAt to the conflict version so the next PUT
      // doesn't look like a conflict again.
      note.serverUpdatedAt = note.conflictServerUpdatedAt;
      note.syncStatus = SyncStatus.pending;
    } else {
      note.title = note.conflictServerTitle!;
      note.body = note.conflictServerBody!;
      note.updatedAt = note.conflictServerUpdatedAt!;
      note.serverUpdatedAt = note.conflictServerUpdatedAt;
      note.syncStatus = SyncStatus.synced;
    }

    note.conflictServerTitle = null;
    note.conflictServerBody = null;
    note.conflictServerUpdatedAt = null;
    await _local.saveNote(note);
  }

  /// Synchronises local changes with the server.
  /// Phase 1: push pending local notes.
  /// Phase 2: pull and apply server-side changes.
  Future<void> syncNotes() async {
    await _pushPendingNotes();
    await _pullServerNotes();
  }

  Future<void> _pushPendingNotes() async {
    final pending = _local.getNotesPendingSync();

    for (final note in pending) {
      try {
        if (note.isDeleted) {
          await _remote.deleteNote(note.id);
          await _local.hardDeleteNote(note.id);
          continue;
        }

        if (note.serverUpdatedAt == null) {
          // New note — POST to server.
          final dto = await _remote.createNote(note);
          note.serverUpdatedAt = dto.updatedAt;
          note.syncStatus = SyncStatus.synced;
          await _local.saveNote(note);
        } else {
          // Existing note — check for conflict before pushing.
          final serverDto = await _remote.getNote(note.id);

          if (serverDto == null) {
            // Server note is gone; re-create it.
            final dto = await _remote.createNote(note);
            note.serverUpdatedAt = dto.updatedAt;
            note.syncStatus = SyncStatus.synced;
            await _local.saveNote(note);
          } else if (serverDto.updatedAt
              .isAfter(note.serverUpdatedAt!)) {
            // Server changed since our last sync → conflict.
            note.conflictServerTitle = serverDto.title;
            note.conflictServerBody = serverDto.body;
            note.conflictServerUpdatedAt = serverDto.updatedAt;
            note.syncStatus = SyncStatus.conflict;
            await _local.saveNote(note);
          } else {
            // No conflict — overwrite server with local changes.
            final dto = await _remote.updateNote(note.id, note);
            note.serverUpdatedAt = dto.updatedAt;
            note.syncStatus = SyncStatus.synced;
            await _local.saveNote(note);
          }
        }
      } catch (_) {
        // Skip on network error; note stays pending for the next sync cycle.
      }
    }
  }

  Future<void> _pullServerNotes() async {
    final serverNotes = await _remote.getAllNotes();

    final localMap = <String, Note>{
      for (final n in _local.getAllNotes()) n.id: n,
    };

    for (final dto in serverNotes) {
      final local = localMap[dto.id];

      if (local == null) {
        // Brand-new note from the server (created by another client).
        await _local.saveNote(Note.fromServerDto(dto.toJson()));
        continue;
      }

      if (local.syncStatus == SyncStatus.synced &&
          dto.updatedAt.isAfter(local.serverUpdatedAt!)) {
        // Server has a newer version and we have no local edits — update.
        local.title = dto.title;
        local.body = dto.body;
        local.updatedAt = dto.updatedAt;
        local.serverUpdatedAt = dto.updatedAt;
        await _local.saveNote(local);
      }
      // pending or conflict notes are handled by _pushPendingNotes.
    }
  }
}
