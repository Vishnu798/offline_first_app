import 'package:dio/dio.dart';
import '../../models/note.dart';
import 'api_client.dart';

class NoteDto {
  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final DateTime updatedAt;

  const NoteDto({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.updatedAt,
  });

  factory NoteDto.fromJson(Map<String, dynamic> json) => NoteDto(
        id: json['id'] as String,
        title: json['title'] as String,
        body: json['body'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };
}

class NotesRemoteDatasource {
  final ApiClient _client;

  NotesRemoteDatasource(this._client);

  Future<List<NoteDto>> getAllNotes() async {
    final response = await _client.dio.get('/notes');
    return (response.data as List)
        .map((e) => NoteDto.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<NoteDto?> getNote(String id) async {
    try {
      final response = await _client.dio.get('/notes/$id');
      return NoteDto.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<NoteDto> createNote(Note note) async {
    final response = await _client.dio.post('/notes', data: note.toApiJson());
    return NoteDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<NoteDto> updateNote(String id, Note note) async {
    final response = await _client.dio.put('/notes/$id', data: {
      'title': note.title,
      'body': note.body,
    });
    return NoteDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> deleteNote(String id) async {
    try {
      await _client.dio.delete('/notes/$id');
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return;
      rethrow;
    }
  }
}
