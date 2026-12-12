import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/page_transitions.dart';
import '../../data/models/warranty_model.dart';
import '../../state/vault_controller.dart';
import '../../widgets/animated_entrance.dart';
import '../../widgets/mint_button.dart';
import '../../widgets/scale_tap.dart';
import '../../widgets/vault_card.dart';
import 'add_warranty_screen.dart';

class WarrantyDetailScreen extends StatelessWidget {
  final String warrantyId;

  const WarrantyDetailScreen({super.key, required this.warrantyId});

  void _openFullScreenReceipt(BuildContext context, String path) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            title: Text(context.tr('receipt_document')),
          ),
          body: Center(
            child: InteractiveViewer(
              minScale: 0.8,
              maxScale: 4.5,
              child: Image.file(File(path)),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    VaultController ctrl,
    WarrantyModel warranty,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border),
        ),
        title: Text(context.tr('delete_warranty')),
        content: Text(
          context.tr('confirm_delete'),
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.tr('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              context.tr('delete'),
              style: const TextStyle(color: AppColors.coral),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ctrl.deleteWarranty(warranty.id);
      if (context.mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<VaultController>();
    final match = ctrl.warranties.where((w) => w.id == warrantyId).toList();
    if (match.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: Text(context.tr('warranty_details'))),
        body: Center(child: Text(context.tr('no_warranties'))),
      );
    }

    final warranty = match.first;
    final statusColor = switch (warranty.status) {
      WarrantyStatus.active => AppColors.mint,
      WarrantyStatus.expiringSoon => AppColors.amber,
      WarrantyStatus.expired => AppColors.coral,
    };
    final statusLabel = switch (warranty.status) {
      WarrantyStatus.expired => context.tr('status_expired'),
      WarrantyStatus.expiringSoon => warranty.daysRemaining == 0
          ? context.tr('expires_today')
          : context.tr('days_left', params: {'n': '${warranty.daysRemaining}'}),
      WarrantyStatus.active => context.tr('status_active'),
    };
    final hasReceipt =
        warranty.receiptPath != null && File(warranty.receiptPath!).existsSync();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(context.tr('warranty_details')),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              Navigator.of(context).push(
                VaultPageRoute(
                  page: AddWarrantyScreen(existingWarranty: warranty),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
        children: [
          // Product Hero Card
          AnimatedEntrance(
            index: 0,
            child: VaultCard(
              padding: const EdgeInsets.all(18),
              borderColor: statusColor.withValues(alpha: 0.4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          Icons.verified_user_rounded,
                          color: statusColor,
                          size: 25,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              warranty.productName,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              warranty.brandOrStore.isEmpty
                                  ? context.l10n.coverageLabel(
                                      warranty.coverageType,
                                    )
                                  : warranty.brandOrStore,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          statusLabel,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Text(
                        context.tr('coverage_remaining'),
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${(warranty.remainingRatio * 100).round()}%',
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      height: 8,
                      color: AppColors.background,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(
                          begin: 0,
                          end: warranty.remainingRatio,
                        ),
                        duration: const Duration(milliseconds: 700),
                        curve: Curves.easeOutCubic,
                        builder: (_, val, __) => FractionallySizedBox(
                          alignment: AlignmentDirectional.centerStart,
                          widthFactor: val,
                          child: Container(color: statusColor),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Specifications Card
          AnimatedEntrance(
            index: 1,
            child: VaultCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _detailRow(
                    context.tr('purchase_price'),
                    AppFormatters.money(
                      warranty.purchasePrice,
                      warranty.currencyCode,
                    ),
                  ),
                  const Divider(height: 22),
                  _detailRow(
                    context.tr('coverage_type'),
                    context.l10n.coverageLabel(warranty.coverageType),
                  ),
                  const Divider(height: 22),
                  _detailRow(
                    context.tr('purchase_date'),
                    AppFormatters.shortDate(warranty.purchaseDate),
                  ),
                  const Divider(height: 22),
                  _detailRow(
                    context.tr('expiry_date'),
                    AppFormatters.shortDate(warranty.expiryDate),
                    valueColor: statusColor,
                  ),
                  if (warranty.serialNumber != null) ...[
                    const Divider(height: 22),
                    _detailRow(
                      context.tr('serial_number'),
                      warranty.serialNumber!,
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Receipt Preview Card
          AnimatedEntrance(
            index: 2,
            child: VaultCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        context.tr('receipt_document'),
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      if (hasReceipt)
                        Text(
                          context.tr('tap_to_zoom'),
                          style: const TextStyle(
                            color: AppColors.mint,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (hasReceipt)
                    ScaleTap(
                      onTap: () => _openFullScreenReceipt(
                        context,
                        warranty.receiptPath!,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.file(
                          File(warranty.receiptPath!),
                          height: 180,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 22),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.borderSubtle),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.receipt_long_outlined,
                            color: AppColors.textMuted,
                            size: 28,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            context.tr('no_receipt_attached'),
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Active Reminder Chips
          if (warranty.reminderDays.isNotEmpty)
            AnimatedEntrance(
              index: 3,
              child: VaultCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('reminder_alerts'),
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: warranty.reminderDays.map((d) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.violetSoft,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppColors.violet.withValues(alpha: 0.45),
                            ),
                          ),
                          child: Text(
                            context.tr('days_before', params: {'n': '$d'}),
                            style: const TextStyle(
                              color: AppColors.violetBright,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 22),

          MintButton(
            label: context.tr('edit_warranty'),
            icon: Icons.edit_rounded,
            onPressed: () {
              Navigator.of(context).push(
                VaultPageRoute(
                  page: AddWarrantyScreen(existingWarranty: warranty),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          ScaleTap(
            onTap: () => _confirmDelete(context, ctrl, warranty),
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                color: AppColors.coralSoft,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.coral.withValues(alpha: 0.45),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.coral,
                    size: 19,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    context.tr('delete_warranty'),
                    style: const TextStyle(
                      color: AppColors.coral,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value, {Color? valueColor}) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? AppColors.textPrimary,
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}