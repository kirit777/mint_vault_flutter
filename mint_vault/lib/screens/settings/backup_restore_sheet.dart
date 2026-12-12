import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/services/backup_service.dart';
import '../../state/vault_controller.dart';
import '../../widgets/mint_button.dart';
import '../../widgets/scale_tap.dart';
import '../../widgets/vault_card.dart';

class BackupRestoreSheet extends StatefulWidget {
  const BackupRestoreSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => const BackupRestoreSheet(),
    );
  }

  @override
  State<BackupRestoreSheet> createState() => _BackupRestoreSheetState();
}

class _BackupRestoreSheetState extends State<BackupRestoreSheet> {
  bool _busy = false;

  Future<void> _createBackup({required bool share}) async {
    setState(() => _busy = true);
    try {
      final ctrl = context.read<VaultController>();
      await ctrl.createAndSaveLocalBackup(shareAfterSave: share);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('backup_created'))),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restoreFile(File file) async {
    final replaceMode = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border),
        ),
        title: Text(context.tr('restore_mode_title')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.sync_rounded, color: AppColors.mint),
              title: Text(context.tr('merge_data')),
              onTap: () => Navigator.pop(ctx, false),
            ),
            ListTile(
              leading: const Icon(
                Icons.restore_rounded,
                color: AppColors.amber,
              ),
              title: Text(context.tr('replace_all')),
              onTap: () => Navigator.pop(ctx, true),
            ),
          ],
        ),
      ),
    );

    if (replaceMode == null || !mounted) return;

    setState(() => _busy = true);
    try {
      final ctrl = context.read<VaultController>();
      final result = await ctrl.restoreFromFile(
        file,
        replaceExisting: replaceMode,
      );
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr(
              'restore_success',
              params: {
                'e': '${result.expenses.length}',
                'w': '${result.warranties.length}',
              },
            ),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickAndRestore() async {
    final file = await BackupService.instance.pickBackupFile();
    if (file == null || !mounted) return;
    await _restoreFile(file);
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<VaultController>();
    final backups = ctrl.localBackups;
    final lastBackup = ctrl.settings.lastBackupAt;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.82,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.mintSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.sd_storage_rounded,
                      color: AppColors.mint,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr('backup_restore'),
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 17.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${context.tr('last_backup')}: ${lastBackup != null ? AppFormatters.shortDate(lastBackup) : context.tr('never')}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              MintButton(
                label: context.tr('create_backup'),
                icon: Icons.save_alt_rounded,
                height: 48,
                isLoading: _busy,
                onPressed: () => _createBackup(share: false),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: MintButton(
                      label: context.tr('share_backup'),
                      icon: Icons.ios_share_rounded,
                      outlined: true,
                      height: 46,
                      isLoading: _busy,
                      onPressed: () => _createBackup(share: true),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: MintButton(
                      label: context.tr('restore_backup'),
                      icon: Icons.folder_open_rounded,
                      useViolet: true,
                      outlined: true,
                      height: 46,
                      isLoading: _busy,
                      onPressed: _pickAndRestore,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                context.tr('saved_backups'),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              if (backups.isEmpty)
                VaultCard(
                  color: AppColors.background,
                  padding: const EdgeInsets.symmetric(vertical: 22),
                  child: Center(
                    child: Text(
                      context.tr('no_backups_yet'),
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                      ),
                    ),
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: backups.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, idx) {
                      final file = backups[idx];
                      final name = p.basename(file.path);
                      final sizeKb = (file.lengthSync() / 1024).toStringAsFixed(1);
                      return VaultCard(
                        color: AppColors.background,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.description_outlined,
                              color: AppColors.mint,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    '$sizeKb KB',
                                    style: const TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: context.tr('share_backup'),
                              icon: const Icon(
                                Icons.share_outlined,
                                color: AppColors.textSecondary,
                                size: 19,
                              ),
                              onPressed: () =>
                                  BackupService.instance.shareBackupFile(file),
                            ),
                            ScaleTap(
                              onTap: () => _restoreFile(file),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.violetSoft,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  context.tr('confirm'),
                                  style: const TextStyle(
                                    color: AppColors.violetBright,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}