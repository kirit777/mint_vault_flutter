import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/page_transitions.dart';
import '../../data/models/expense_model.dart';
import '../../state/vault_controller.dart';
import '../../widgets/animated_counter.dart';
import '../../widgets/animated_entrance.dart';
import '../../widgets/scale_tap.dart';
import '../../widgets/top_vault_bar.dart';
import '../../widgets/vault_card.dart';
import '../expense/expense_detail_sheet.dart';
import 'all_expenses_screen.dart';

class OverviewScreen extends StatelessWidget {
  final VoidCallback onOpenVaultExpiring;
  final VoidCallback onOpenAddTab;

  const OverviewScreen({
    super.key,
    required this.onOpenVaultExpiring,
    required this.onOpenAddTab,
  });

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<VaultController>();
    final baseCur = ctrl.settings.baseCurrencyCode;
    final monthSpent = ctrl.currentMonthTotal;
    final budget = ctrl.settings.monthlyBudget;
    final ratio = ctrl.budgetUsageRatio;
    final pct = (ratio * 100).round();
    final delta = ctrl.monthOverMonthDeltaPercent;
    final expiringCount = ctrl.expiringSoonWarranties.length;
    final recent = ctrl.expenses.take(6).toList();

    final barColor = ratio >= 1.0
        ? AppColors.coral
        : (ratio >= 0.8 ? AppColors.amber : AppColors.mint);

    return SafeArea(
      child: Column(
        children: [
          const TopVaultBar(),
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
              children: [
                // Monthly Spending Hero Card
                AnimatedEntrance(
                  index: 0,
                  child: VaultCard(
                    padding: const EdgeInsets.all(20),
                    borderRadius: 22,
                    borderColor: AppColors.mint.withValues(alpha: 0.25),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.mint.withValues(alpha: 0.06),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              context.tr('monthly_spending'),
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: (delta <= 0
                                        ? AppColors.mint
                                        : AppColors.amber)
                                    .withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    delta <= 0
                                        ? Icons.trending_down_rounded
                                        : Icons.trending_up_rounded,
                                    size: 14,
                                    color: delta <= 0
                                        ? AppColors.mint
                                        : AppColors.amber,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${delta >= 0 ? '+' : ''}${delta.toStringAsFixed(1)}%',
                                    style: TextStyle(
                                      color: delta <= 0
                                          ? AppColors.mint
                                          : AppColors.amber,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        AnimatedCounter(
                          value: monthSpent,
                          currencyCode: baseCur,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1.0,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            height: 8,
                            width: double.infinity,
                            color: AppColors.background,
                            child: TweenAnimationBuilder<double>(
                              tween: Tween<double>(begin: 0, end: ratio),
                              duration: const Duration(milliseconds: 700),
                              curve: Curves.easeOutCubic,
                              builder: (_, val, __) {
                                return FractionallySizedBox(
                                  alignment: AlignmentDirectional.centerStart,
                                  widthFactor: val,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: barColor,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Text(
                              context.tr('budget_used', params: {'pct': '$pct'}),
                              style: TextStyle(
                                color: barColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              context.tr(
                                'of_budget',
                                params: {
                                  'amount': AppFormatters.money(budget, baseCur),
                                },
                              ),
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Expiring Warranties Alert Banner
                if (expiringCount > 0) ...[
                  const SizedBox(height: 14),
                  AnimatedEntrance(
                    index: 1,
                    child: ScaleTap(
                      onTap: onOpenVaultExpiring,
                      child: VaultCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        gradient: AppColors.warningBannerGradient,
                        borderColor: AppColors.amber.withValues(alpha: 0.45),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.amber.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.shield_outlined,
                                color: AppColors.amber,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    context.tr(
                                      'expiring_warranties_title',
                                      params: {'n': '$expiringCount'},
                                    ),
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    context.tr('expiring_warranties_sub'),
                                    style: const TextStyle(
                                      color: AppColors.amber,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: AppColors.amber,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 22),

                // Recent Expenses Header
                AnimatedEntrance(
                  index: 2,
                  child: Row(
                    children: [
                      Text(
                        context.tr('recent_expenses'),
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      ScaleTap(
                        onTap: () {
                          Navigator.of(context).push(
                            VaultPageRoute(page: const AllExpensesScreen()),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 4,
                          ),
                          child: Text(
                            context.tr('see_all'),
                            style: const TextStyle(
                              color: AppColors.mint,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                if (recent.isEmpty)
                  AnimatedEntrance(
                    index: 3,
                    child: ScaleTap(
                      onTap: onOpenAddTab,
                      child: VaultCard(
                        padding: const EdgeInsets.symmetric(
                          vertical: 34,
                          horizontal: 20,
                        ),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.receipt_long_rounded,
                              size: 42,
                              color: AppColors.textMuted,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              context.tr('no_expenses_yet'),
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              context.tr('add_first_expense'),
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  ...List.generate(recent.length, (i) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: AnimatedEntrance(
                        index: i + 3,
                        child: ExpenseListTileCard(expense: recent[i]),
                      ),
                    );
                  }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ExpenseListTileCard extends StatelessWidget {
  final ExpenseModel expense;

  const ExpenseListTileCard({super.key, required this.expense});

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<VaultController>();
    final cat = AppConstants.categoryFor(expense.category);
    final baseCur = ctrl.settings.baseCurrencyCode;
    final showConverted = expense.currencyCode != baseCur;
    final converted = ctrl.toBaseCurrency(expense.amount, expense.currencyCode);

    return ScaleTap(
      onTap: () => ExpenseDetailSheet.show(context, expense),
      child: VaultCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        borderRadius: 16,
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: cat.color.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                  color: cat.color.withValues(alpha: 0.35),
                ),
              ),
              child: Icon(cat.icon, color: cat.color, size: 21),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          expense.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (expense.linkedWarrantyId != null) ...[
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.verified_user_rounded,
                          size: 14,
                          color: AppColors.violet,
                        ),
                      ],
                      if (expense.receiptPath != null) ...[
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.attachment_rounded,
                          size: 14,
                          color: AppColors.mint,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${context.l10n.categoryLabel(expense.category)} • ${AppFormatters.relativeDate(expense.date)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  AppFormatters.money(expense.amount, expense.currencyCode),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                if (showConverted)
                  Text(
                    '≈ ${AppFormatters.money(converted, baseCur)}',
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}