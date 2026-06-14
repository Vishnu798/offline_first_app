import 'package:flutter/material.dart';
import '../../models/sync_status.dart';

class SyncStatusBadge extends StatelessWidget {
  final SyncStatus status;

  const SyncStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      SyncStatus.synced => _Badge(
          icon: Icons.check_circle_outline,
          label: 'Synced',
          color: Colors.green,
        ),
      SyncStatus.pending => _Badge(
          icon: Icons.schedule,
          label: 'Pending',
          color: Colors.amber.shade700,
        ),
      SyncStatus.conflict => _Badge(
          icon: Icons.warning_amber_rounded,
          label: 'Conflict',
          color: Colors.red,
        ),
    };
  }
}

class _Badge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _Badge({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
