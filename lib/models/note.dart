import 'package:hive/hive.dart';
import 'sync_status.dart';

class Note extends HiveObject {
  String id;
  String title;
  String body;
  DateTime createdAt;
  DateTime updatedAt;
  DateTime? serverUpdatedAt;
  int syncStatusIndex;
  bool isDeleted;
  String? conflictServerTitle;
  String? conflictServerBody;
  DateTime? conflictServerUpdatedAt;

  Note({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.updatedAt,
    this.serverUpdatedAt,
    this.syncStatusIndex = 1,
    this.isDeleted = false,
    this.conflictServerTitle,
    this.conflictServerBody,
    this.conflictServerUpdatedAt,
  });

  SyncStatus get syncStatus => SyncStatus.values[syncStatusIndex];
  set syncStatus(SyncStatus status) => syncStatusIndex = status.index;

  factory Note.create({required String id, required String title, required String body}) {
    final now = DateTime.now();
    return Note(
      id: id,
      title: title,
      body: body,
      createdAt: now,
      updatedAt: now,
      syncStatusIndex: SyncStatus.pending.index,
    );
  }

  factory Note.fromServerDto(Map<String, dynamic> json) {
    final updatedAt = DateTime.parse(json['updatedAt'] as String);
    return Note(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: updatedAt,
      serverUpdatedAt: updatedAt,
      syncStatusIndex: SyncStatus.synced.index,
    );
  }

  Map<String, dynamic> toApiJson() => {
        'id': id,
        'title': title,
        'body': body,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      };
}
