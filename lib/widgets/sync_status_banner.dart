import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../viewmodels/sync_viewmodel.dart';

/// Shows whether the user's changes are synced, waiting, offline or failed.
class SyncStatusBanner extends StatelessWidget {
  const SyncStatusBanner({super.key});

  String _changes(int count) => count == 1 ? '1 change' : '$count changes';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sync = context.watch<SyncViewModel>();
    final pending = sync.pendingCount;

    final (icon, color, message) = switch (sync.status) {
      SyncStatus.synced => (
          Icons.cloud_done_outlined,
          AppColors.primary,
          'Online · all changes synced',
        ),
      SyncStatus.pending => (
          Icons.cloud_upload_outlined,
          AppColors.water,
          'Syncing ${_changes(pending)}…',
        ),
      SyncStatus.offline => (
          Icons.cloud_off_outlined,
          AppColors.calories,
          pending > 0
              ? 'Offline · ${_changes(pending)} saved on this device'
              : 'Offline · showing data saved on this device',
        ),
      SyncStatus.failed => (
          Icons.error_outline,
          AppColors.error,
          sync.errorMessage ?? 'Sync failed',
        ),
    };

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (sync.status == SyncStatus.failed)
            InkWell(
              onTap: sync.dismissError,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Icon(Icons.close, size: 18, color: color),
              ),
            ),
        ],
      ),
    );
  }
}