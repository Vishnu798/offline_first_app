import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../bloc/notes/notes_bloc.dart';
import '../../bloc/notes/notes_event.dart';
import '../../models/note.dart';
import '../../repository/notes_repository.dart';

class ConflictResolutionScreen extends StatelessWidget {
  final Note note;

  const ConflictResolutionScreen({super.key, required this.note});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Resolve Conflict'),
        backgroundColor: Colors.red.shade50,
        foregroundColor: Colors.red.shade800,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _InfoBanner(),
            const SizedBox(height: 20),
            _VersionCard(
              label: 'Your Version',
              labelColor: Colors.blue.shade700,
              icon: Icons.person_outline,
              title: note.title,
              body: note.body,
              updatedAt: note.updatedAt,
              actionLabel: 'Keep Mine',
              actionColor: Colors.blue,
              onAction: () {
                context.read<NotesBloc>().add(
                      ResolveConflict(
                        id: note.id,
                        resolution: ConflictResolution.keepLocal,
                      ),
                    );
                Navigator.popUntil(context, (r) => r.isFirst);
              },
            ),
            const SizedBox(height: 16),
            _VersionCard(
              label: 'Server Version',
              labelColor: Colors.orange.shade700,
              icon: Icons.cloud_outlined,
              title: note.conflictServerTitle ?? '',
              body: note.conflictServerBody ?? '',
              updatedAt: note.conflictServerUpdatedAt ?? DateTime.now(),
              actionLabel: 'Use Server Version',
              actionColor: Colors.orange.shade700,
              onAction: () {
                context.read<NotesBloc>().add(
                      ResolveConflict(
                        id: note.id,
                        resolution: ConflictResolution.keepServer,
                      ),
                    );
                Navigator.popUntil(context, (r) => r.isFirst);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: Colors.red.shade700),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'This note was edited both locally and on the server. '
              'Choose which version to keep.',
              style: TextStyle(color: Colors.red.shade800, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _VersionCard extends StatelessWidget {
  final String label;
  final Color labelColor;
  final IconData icon;
  final String title;
  final String body;
  final DateTime updatedAt;
  final String actionLabel;
  final Color actionColor;
  final VoidCallback onAction;

  const _VersionCard({
    required this.label,
    required this.labelColor,
    required this.icon,
    required this.title,
    required this.body,
    required this.updatedAt,
    required this.actionLabel,
    required this.actionColor,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('MMM d, y  h:mm a').format(updatedAt);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: labelColor),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: labelColor,
                    fontSize: 14,
                  ),
                ),
                const Spacer(),
                Text(
                  dateStr,
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
            const Divider(height: 20),
            Text(
              title.isEmpty ? '(no title)' : title,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            if (body.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                body,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: actionColor),
                onPressed: onAction,
                child: Text(actionLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
