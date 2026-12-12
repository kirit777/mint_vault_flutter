import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/page_transitions.dart';
import '../../data/models/expense_model.dart';
import '../../state/vault_controller.dart';
import '../../widgets/mint_button.dart';
import '../../widgets/scale_tap.dart';
import '../../widgets/vault_card.dart';
import '../warranty/warranty_detail_screen.dart';
import 'add_expense_screen.dart';

class ExpenseDetailSheet extends StatelessWidget {
  final ExpenseModel expense;

  const ExpenseDetailSheet({super.key, required this.expense});

  static void show(BuildContext context, ExpenseModel expense) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => ExpenseDetailSheet(expense: expense),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<VaultController>();
    final cat = AppConstants.categoryFor(expense.category);
    final baseCur = ctrl.settings.baseCurrencyCode;
    final hasReceipt =
        expense.receiptPath != null && File(expense.receiptPath!).existsSync();

    return SafeArea(
      child: SingleChildScrollView(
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
            const SizedBox(height: 18),
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: cat.color.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: cat.color.withValues(alpha: 0.4)),
                  ),
                  child: Icon(cat.icon, color: cat.color, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        expense.title,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${context.l10n.categoryLabel(expense.category)} • ${AppFormatters.shortDate(expense.date)}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  AppFormatters.money(expense.amount, expense.currencyCode),
                  style: const TextStyle(
                    color: AppColors.mint,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            VaultCard(
              padding: const EdgeInsets.all(14),
              color: AppColors.background,
              child: Column(
                children: [
                  _infoRow(
                    context.tr('payment_method'),
                    context.l10n.paymentLabel(expense.paymentMethod),
                  ),
                  if (expense.currencyCode != baseCur) ...[
                    const Divider(height: 18),
                    _infoRow(
                      '≈ $baseCur',
                      AppFormatters.money(
                        ctrl.toBaseCurrency(
                          expense.amount,
                          expense.currencyCode,
                        ),
                        baseCur,
                      ),
                    ),
                  ],
                  if (expense.notes != null && expense.notes!.isNotEmpty) ...[
                    const Divider(height: 18),
                    _infoRow(context.tr('notes'), expense.notes!),
                  ],
                ],
              ),
            ),
            if (expense.linkedWarrantyId != null) ...[
              const SizedBox(height: 12),
              ScaleTap(
                onTap: () {
                  Navigator.pop(context);
                  Navigator.of(context).push(
                    VaultPageRoute(
                      page: WarrantyDetailScreen(
                        warrantyId: expense.linkedWarrantyId!,
                      ),
                    ),
                  );
                },
                child: VaultCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  color: AppColors.violetSoft,
                  borderColor: AppColors.violet.withValues(alpha: 0.45),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.verified_user_rounded,
                        color: AppColors.violetBright,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          context.tr('linked_warranty'),
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.violetBright,
                      ),
                    ],
                  ),
                ),
              ),
            ],
            if (hasReceipt) ...[
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.file(
                  File(expense.receiptPath!),
                  height: 170,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: MintButton(
                    label: context.tr('edit'),
                    icon: Icons.edit_rounded,
                    outlined: true,
                    height: 48,
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.of(context).push(
                        VaultPageRoute(
                          page: AddExpenseScreen(existingExpense: expense),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ScaleTap(
                    onTap: () async {
                      await ctrl.deleteExpense(expense.id);
                      if (context.mounted) Navigator.pop(context);
                    },
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.coralSoft,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.coral.withValues(alpha: 0.5),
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
                          const SizedBox(width: 6),
                          Text(
                            context.tr('delete'),
                            style: const TextStyle(
                              color: AppColors.coral,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}