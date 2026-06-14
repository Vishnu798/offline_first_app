import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../models/note.dart';
import '../../repository/notes_repository.dart';
import 'notes_event.dart';
import 'notes_state.dart';

class NotesBloc extends Bloc<NotesEvent, NotesState> {
  final NotesRepository _repository;
  final _uuid = const Uuid();
  int _version = 0;

  // Every emission gets a unique version so Bloc always re-emits even when
  // Hive returns the same mutated Note object references.
  NotesLoaded _loaded() =>
      NotesLoaded(_repository.getNotes(), version: ++_version);

  NotesBloc(this._repository) : super(const NotesInitial()) {
    on<LoadNotes>(_onLoad);
    on<RefreshNotes>(_onRefresh);
    on<CreateNote>(_onCreate);
    on<UpdateNote>(_onUpdate);
    on<DeleteNote>(_onDelete);
    on<ResolveConflict>(_onResolveConflict);
  }

  void _onLoad(LoadNotes event, Emitter<NotesState> emit) {
    emit(const NotesLoading());
    try {
      emit(_loaded());
    } catch (e) {
      emit(NotesError(e.toString()));
    }
  }

  void _onRefresh(RefreshNotes event, Emitter<NotesState> emit) {
    try {
      emit(_loaded());
    } catch (e) {
      emit(NotesError(e.toString()));
    }
  }

  Future<void> _onCreate(CreateNote event, Emitter<NotesState> emit) async {
    final note = Note.create(
      id: _uuid.v4(),
      title: event.title,
      body: event.body,
    );
    await _repository.createNote(note);
    emit(_loaded());
  }

  Future<void> _onUpdate(UpdateNote event, Emitter<NotesState> emit) async {
    final note = _repository.getNoteById(event.id);
    if (note == null) return;
    note.title = event.title;
    note.body = event.body;
    await _repository.updateNote(note);
    emit(_loaded());
  }

  Future<void> _onDelete(DeleteNote event, Emitter<NotesState> emit) async {
    await _repository.deleteNote(event.id);
    emit(_loaded());
  }

  Future<void> _onResolveConflict(
      ResolveConflict event, Emitter<NotesState> emit) async {
    await _repository.resolveConflict(event.id, event.resolution);
    emit(_loaded());
  }
}
