import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/page_transitions.dart';
import '../../data/models/alert_model.dart';
import '../../state/vault_controller.dart';
import '../../widgets/animated_entrance.dart';
import '../../widgets/scale_tap.dart';
import '../../widgets/vault_card.dart';
import '../warranty/warranty_detail_screen.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<VaultController>();
    final unread = ctrl.alerts.where((a) => !a.isRead).toList();
    final read = ctrl.alerts.where((a) => a.isRead).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(context.tr('notifications')),
        actions: [
          if (unread.isNotEmpty)
            TextButton(
              onPressed: () => ctrl.markAllAlertsRead(),
              child: Text(
                context.tr('mark_all_read'),
                style: const TextStyle(
                  color: AppColors.mint,
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                ),
              ),
            ),
        ],
      ),
      body: ctrl.alerts.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.notifications_none_rounded,
                    size: 48,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    context.tr('no_alerts'),
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            )
          : ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
              children: [
                if (unread.isNotEmpty) ...[
                  _sectionTitle(context.tr('new_alerts')),
                  const SizedBox(height: 10),
                  ...List.generate(
                    unread.length,
                    (i) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: AnimatedEntrance(
                        index: i,
                        child: _AlertTile(alert: unread[i]),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                if (read.isNotEmpty) ...[
                  _sectionTitle(context.tr('earlier')),
                  const SizedBox(height: 10),
                  ...List.generate(
                    read.length,
                    (i) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: AnimatedEntrance(
                        index: i + unread.length,
                        child: _AlertTile(alert: read[i]),
                      ),
                    ),
                  ),
                ],
              ],
            ),
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 12.5,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  final AlertModel alert;

  const _AlertTile({required this.alert});

  @override
  Widget build(BuildContext context) {
    final ctrl = context.read<VaultController>();
    final (icon, color) = switch (alert.type) {
      AlertType.warranty => (Icons.verified_user_rounded, AppColors.amber),
      AlertType.budget => (Icons.pie_chart_rounded, AppColors.violet),
      AlertType.system => (Icons.backup_rounded, AppColors.mint),
    };

    return ScaleTap(
      onTap: () async {
        if (!alert.isRead) {
          await ctrl.markAlertRead(alert.id);
        }
        if (alert.type == AlertType.warranty &&
            alert.referenceId != null &&
            context.mounted) {
          Navigator.of(context).push(
            VaultPageRoute(
              page: WarrantyDetailScreen(warrantyId: alert.referenceId!),
            ),
          );
        }
      },
      child: VaultCard(
        padding: const EdgeInsets.all(14),
        borderColor: !alert.isRead
            ? color.withValues(alpha: 0.45)
            : AppColors.border,
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    alert.title,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    alert.subtitle,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  AppFormatters.dayMonth(alert.createdAt),
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                  ),
                ),
                if (!alert.isRead) ...[
                  const SizedBox(height: 6),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}