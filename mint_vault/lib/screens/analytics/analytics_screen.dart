import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/services/export_service.dart';
import '../../state/vault_controller.dart';
import '../../widgets/animated_counter.dart';
import '../../widgets/animated_entrance.dart';
import '../../widgets/mint_button.dart';
import '../../widgets/scale_tap.dart';
import '../../widgets/top_vault_bar.dart';
import '../../widgets/vault_card.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  bool _isYearly = false;
  int _selectedBarIndex = -1;
  bool _exporting = false;

  Future<void> _exportExpenses(VaultController ctrl) async {
    setState(() => _exporting = true);
    try {
      await ExportService.instance.exportExpensesCsv(
        expenses: ctrl.expenses,
        rangeLabel: _isYearly ? 'Yearly' : 'Monthly',
      );
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _exportWarranties(VaultController ctrl) async {
    setState(() => _exporting = true);
    try {
      await ExportService.instance.exportWarrantiesCsv(ctrl.warranties);
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<VaultController>();
    final baseCur = ctrl.settings.baseCurrencyCode;
    final now = DateTime.now();

    final total = _isYearly
        ? ctrl.yearTotal(now.year)
        : ctrl.currentMonthTotal;
    final buckets = _isYearly
        ? ctrl.recentSixMonthBuckets()
        : ctrl.currentMonthWeeklyBuckets();
    final categories = ctrl.categoryBreakdown(isYearly: _isYearly);
    final maxBucket = buckets.fold<double>(
      1.0,
      (prev, e) => e.value > prev ? e.value : prev,
    );

    final peakIndex = buckets.isEmpty
        ? -1
        : buckets.indexWhere(
            (e) => e.value == maxBucket && maxBucket > 0,
          );
    final activeIdx = _selectedBarIndex >= 0 && _selectedBarIndex < buckets.length
        ? _selectedBarIndex
        : peakIndex;

    return SafeArea(
      child: Column(
        children: [
          const TopVaultBar(),
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              children: [
                AnimatedEntrance(
                  index: 0,
                  child: Text(
                    context.tr('analytics_reports'),
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Monthly / Yearly Segmented Control
                AnimatedEntrance(
                  index: 1,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        _segmentButton(
                          label: context.tr('monthly'),
                          active: !_isYearly,
                          onTap: () => setState(() {
                            _isYearly = false;
                            _selectedBarIndex = -1;
                          }),
                        ),
                        _segmentButton(
                          label: context.tr('yearly'),
                          active: _isYearly,
                          onTap: () => setState(() {
                            _isYearly = true;
                            _selectedBarIndex = -1;
                          }),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Total & Interactive Animated Bar Chart Card
                AnimatedEntrance(
                  index: 2,
                  child: VaultCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              context.tr('total_spent'),
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Spacer(),
                            if (activeIdx >= 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.mintSoft,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '${buckets[activeIdx].key}: ${AppFormatters.compactMoney(buckets[activeIdx].value, baseCur)}',
                                  style: const TextStyle(
                                    color: AppColors.mint,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        AnimatedCounter(
                          value: total,
                          currencyCode: baseCur,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.8,
                          ),
                        ),
                        const SizedBox(height: 22),
                        SizedBox(
                          height: 150,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: List.generate(buckets.length, (i) {
                              final item = buckets[i];
                              final ratio = maxBucket <= 0
                                  ? 0.08
                                  : (item.value / maxBucket).clamp(0.08, 1.0);
                              final isHighlighted = i == activeIdx;

                              return Expanded(
                                child: GestureDetector(
                                  onTap: () =>
                                      setState(() => _selectedBarIndex = i),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 5,
                                    ),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        Expanded(
                                          child: Align(
                                            alignment: Alignment.bottomCenter,
                                            child: TweenAnimationBuilder<double>(
                                              key: ValueKey(
                                                'bar_${_isYearly}_$i',
                                              ),
                                              tween: Tween<double>(
                                                begin: 0.05,
                                                end: ratio,
                                              ),
                                              duration: Duration(
                                                milliseconds: 450 + (i * 70),
                                              ),
                                              curve: Curves.easeOutCubic,
                                              builder: (_, val, __) {
                                                return FractionallySizedBox(
                                                  heightFactor: val,
                                                  widthFactor: 1,
                                                  child: AnimatedContainer(
                                                    duration: const Duration(
                                                      milliseconds: 220,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      gradient: isHighlighted
                                                          ? AppColors
                                                              .mintButtonGradient
                                                          : null,
                                                      color: isHighlighted
                                                          ? null
                                                          : AppColors.mint
                                                              .withValues(
                                                                alpha: 0.28,
                                                              ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        10,
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          item.key,
                                          style: TextStyle(
                                            color: isHighlighted
                                                ? AppColors.mint
                                                : AppColors.textSecondary,
                                            fontSize: 11.5,
                                            fontWeight: isHighlighted
                                                ? FontWeight.w800
                                                : FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Spending by Category Card
                AnimatedEntrance(
                  index: 3,
                  child: VaultCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr('spending_by_category'),
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 14),
                        if (categories.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Center(
                              child: Text(
                                context.tr('no_data_period'),
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          )
                        else
                          ...categories.map((entry) {
                            final cat = AppConstants.categoryFor(entry.key);
                            final ratio =
                                total <= 0 ? 0.0 : (entry.value / total);
                            final pct = (ratio * 100).round();

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        cat.icon,
                                        size: 16,
                                        color: cat.color,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          context.l10n.categoryLabel(entry.key),
                                          style: const TextStyle(
                                            color: AppColors.textPrimary,
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        '${AppFormatters.money(entry.value, baseCur)} ($pct%)',
                                        style: const TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 7),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: Container(
                                      height: 7,
                                      color: AppColors.background,
                                      child: TweenAnimationBuilder<double>(
                                        tween: Tween<double>(
                                          begin: 0,
                                          end: ratio.clamp(0.0, 1.0),
                                        ),
                                        duration:
                                            const Duration(milliseconds: 650),
                                        curve: Curves.easeOutCubic,
                                        builder: (_, val, __) {
                                          return FractionallySizedBox(
                                            alignment:
                                                AlignmentDirectional.centerStart,
                                            widthFactor: val,
                                            child: Container(color: cat.color),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Offline CSV Export Card
                AnimatedEntrance(
                  index: 4,
                  child: VaultCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.file_download_outlined,
                              color: AppColors.mint,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              context.tr('export_report'),
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        MintButton(
                          label: context.tr('export_expenses_csv'),
                          icon: Icons.table_chart_outlined,
                          height: 48,
                          isLoading: _exporting,
                          onPressed: () => _exportExpenses(ctrl),
                        ),
                        const SizedBox(height: 10),
                        MintButton(
                          label: context.tr('export_warranties_csv'),
                          icon: Icons.verified_user_outlined,
                          useViolet: true,
                          outlined: true,
                          height: 46,
                          isLoading: _exporting,
                          onPressed: () => _exportWarranties(ctrl),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _segmentButton({
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: ScaleTap(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? AppColors.surfaceElevated : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: active
                ? Border.all(color: AppColors.mint.withValues(alpha: 0.4))
                : null,
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: active ? AppColors.mint : AppColors.textSecondary,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}