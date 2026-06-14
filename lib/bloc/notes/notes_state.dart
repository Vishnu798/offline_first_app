import 'package:equatable/equatable.dart';
import '../../models/note.dart';

abstract class NotesState extends Equatable {
  const NotesState();

  @override
  List<Object?> get props => [];
}

class NotesInitial extends NotesState {
  const NotesInitial();
}

class NotesLoading extends NotesState {
  const NotesLoading();
}

class NotesLoaded extends NotesState {
  final List<Note> notes;

  // Version is incremented on every emission so that Bloc always sees
  // oldState != newState, even when Hive returns the same (mutated in-place)
  // Note object references it had before. Without this, Equatable would
  // declare the states equal and BlocBuilder would never rebuild.
  final int version;

  const NotesLoaded(this.notes, {required this.version});

  @override
  List<Object?> get props => [notes, version];
}

class NotesError extends NotesState {
  final String message;

  const NotesError(this.message);

  @override
  List<Object?> get props => [message];
}
