import 'package:hive/hive.dart';
import '../../core/constants.dart';
import '../../models/note.dart';
import '../../models/sync_status.dart';

class NotesLocalDatasource {
  Box<Note> get _box => Hive.box<Note>(kNotesBox);

  List<Note> getAllNotes() {
    return _box.values
        .where((n) => !n.isDeleted)
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  List<Note> getNotesPendingSync() {
    return _box.values
        .where((n) => n.syncStatus == SyncStatus.pending)
        .toList();
  }

  Note? getNoteById(String id) => _box.get(id);

  Future<void> saveNote(Note note) async {
    await _box.put(note.id, note);
  }

  Future<void> hardDeleteNote(String id) async {
    await _box.delete(id);
  }
}
