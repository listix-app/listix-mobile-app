import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/locale_controller.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_colors_context.dart';
import '../../../../core/widgets/content_width.dart';
import '../controllers/backup_controller.dart';
import '../controllers/backup_state.dart';

class BackupScreen extends ConsumerWidget {
  const BackupScreen({super.key});

  Future<void> _showRestoreDialog(
    BuildContext context,
    WidgetRef ref,
    AppStrings tr,
    int listsCount,
    int itemsCount,
  ) async {
    final notifier = ref.read(backupControllerProvider.notifier);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(tr.restoreConfirmTitle),
          content: Text(tr.restoreConfirmMessage(listsCount, itemsCount)),
          actions: [
            TextButton(
              onPressed: () {
                notifier.clearPendingImport();
                Navigator.of(dialogContext).pop();
              },
              child: Text(tr.cancel),
            ),
            OutlinedButton(
              key: const Key('restore_dialog_merge_button'),
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                final res = await notifier.confirmRestore(
                  replaceExisting: false,
                );
                if (context.mounted && res != null && res.success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        tr.restoreSuccess(res.listsRestored, res.itemsRestored),
                      ),
                      backgroundColor: AppColors.primary,
                    ),
                  );
                }
              },
              child: Text(tr.restoreMerge),
            ),
            FilledButton(
              key: const Key('restore_dialog_replace_button'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.delete,
                foregroundColor: AppColors.onPrimary,
              ),
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                final res = await notifier.confirmRestore(
                  replaceExisting: true,
                );
                if (context.mounted && res != null && res.success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        tr.restoreSuccess(res.listsRestored, res.itemsRestored),
                      ),
                      backgroundColor: AppColors.primary,
                    ),
                  );
                }
              },
              child: Text(tr.restoreReplace),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = ref.watch(stringsProvider);
    final backupAsync = ref.watch(backupControllerProvider);
    final notifier = ref.read(backupControllerProvider.notifier);
    final textTitleColor = context.primaryTextColor;
    final textSubColor = context.secondaryTextColor;

    final backupState = backupAsync.value ?? const BackupState();

    return Scaffold(
      appBar: AppBar(
        title: Text(tr.backupAndExport),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: tr.back,
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            }
          },
        ),
      ),
      body: ContentWidth(
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            20 + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: context.accentColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.storage_rounded,
                        color: context.accentColor,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr.listsSummaryTitle,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: textTitleColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${tr.totalListsCount(backupState.totalLists)} • ${tr.totalItemsCount(backupState.totalItems)}',
                            style: TextStyle(fontSize: 13, color: textSubColor),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            _SectionHeader(title: tr.exportDataCsv),
            const SizedBox(height: 10),
            Card(
              child: ListTile(
                key: const Key('export_data_csv_tile'),
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: context.syncDoneColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.table_chart_rounded,
                    color: context.syncDoneColor,
                    size: 22,
                  ),
                ),
                title: Text(
                  tr.exportDataCsv,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: textTitleColor,
                  ),
                ),
                subtitle: Text(
                  tr.exportDataCsvDesc,
                  style: TextStyle(fontSize: 12, color: textSubColor),
                ),
                trailing: Icon(
                  Icons.chevron_right_rounded,
                  color: context.mutedTextColor,
                ),
                onTap: () async {
                  final res = await notifier.exportAndSaveCsvFile();
                  if (context.mounted && res != null && res.success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(tr.csvExportSuccess),
                        backgroundColor: AppColors.primary,
                      ),
                    );
                  }
                },
              ),
            ),
            const SizedBox(height: 24),
            _SectionHeader(title: tr.backupDataJson),
            const SizedBox(height: 10),
            Card(
              child: ListTile(
                key: const Key('backup_data_json_tile'),
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: context.accentColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.save_alt_rounded,
                    color: context.accentColor,
                    size: 22,
                  ),
                ),
                title: Text(
                  tr.backupDataJson,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: textTitleColor,
                  ),
                ),
                subtitle: Text(
                  tr.backupDataJsonDesc,
                  style: TextStyle(fontSize: 12, color: textSubColor),
                ),
                trailing: Icon(
                  Icons.chevron_right_rounded,
                  color: context.mutedTextColor,
                ),
                onTap: () async {
                  final res = await notifier.exportAndSaveJsonFile();
                  if (context.mounted && res != null && res.success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(tr.backupSuccess),
                        backgroundColor: AppColors.primary,
                      ),
                    );
                  }
                },
              ),
            ),
            const SizedBox(height: 24),
            _SectionHeader(title: tr.restoreJson),
            const SizedBox(height: 10),
            Card(
              child: ListTile(
                key: const Key('restore_json_tile'),
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: context.indigoAccentColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.folder_open_rounded,
                    color: context.indigoAccentColor,
                    size: 22,
                  ),
                ),
                title: Text(
                  tr.restoreJson,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: textTitleColor,
                  ),
                ),
                subtitle: Text(
                  tr.restoreJsonDesc,
                  style: TextStyle(fontSize: 12, color: textSubColor),
                ),
                trailing: Icon(
                  Icons.chevron_right_rounded,
                  color: context.mutedTextColor,
                ),
                onTap: () async {
                  final parsed = await notifier.pickBackupFile();
                  if (context.mounted && parsed != null) {
                    await _showRestoreDialog(
                      context,
                      ref,
                      tr,
                      parsed.totalLists,
                      parsed.totalItems,
                    );
                  } else if (context.mounted) {
                    final latestState =
                        ref.read(backupControllerProvider).value ??
                        const BackupState();
                    if (latestState.status == BackupStatus.error &&
                        latestState.message != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(latestState.message!),
                          backgroundColor: AppColors.delete,
                        ),
                      );
                    }
                  }
                },
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title.toUpperCase(),
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
        color: context.accentColor,
      ),
    );
  }
}
