import 'package:flutter_bloc/flutter_bloc.dart';
import '../../repository/notes_repository.dart';
import 'sync_event.dart';
import 'sync_state.dart';

class SyncBloc extends Bloc<SyncEvent, SyncState> {
  final NotesRepository _repository;

  SyncBloc(this._repository) : super(const SyncIdle()) {
    on<TriggerSync>(_onTriggerSync);
  }

  Future<void> _onTriggerSync(
      TriggerSync event, Emitter<SyncState> emit) async {
    if (state is SyncInProgress) return;

    emit(const SyncInProgress());
    try {
      await _repository.syncNotes();
      emit(SyncSuccess(DateTime.now()));
    } catch (e) {
      emit(SyncFailure(e.toString()));
    }
  }
}
