import 'package:equatable/equatable.dart';
import '../../repository/notes_repository.dart';

abstract class NotesEvent extends Equatable {
  const NotesEvent();

  @override
  List<Object?> get props => [];
}

class LoadNotes extends NotesEvent {
  const LoadNotes();
}

class RefreshNotes extends NotesEvent {
  const RefreshNotes();
}

class CreateNote extends NotesEvent {
  final String title;
  final String body;

  const CreateNote({required this.title, required this.body});

  @override
  List<Object?> get props => [title, body];
}

class UpdateNote extends NotesEvent {
  final String id;
  final String title;
  final String body;

  const UpdateNote({required this.id, required this.title, required this.body});

  @override
  List<Object?> get props => [id, title, body];
}

class DeleteNote extends NotesEvent {
  final String id;

  const DeleteNote({required this.id});

  @override
  List<Object?> get props => [id];
}

class ResolveConflict extends NotesEvent {
  final String id;
  final ConflictResolution resolution;

  const ResolveConflict({required this.id, required this.resolution});

  @override
  List<Object?> get props => [id, resolution];
}
