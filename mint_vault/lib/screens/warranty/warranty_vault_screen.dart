import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/page_transitions.dart';
import '../../data/models/warranty_model.dart';
import '../../state/vault_controller.dart';
import '../../widgets/animated_entrance.dart';
import '../../widgets/scale_tap.dart';
import '../../widgets/top_vault_bar.dart';
import '../../widgets/vault_card.dart';
import 'add_warranty_screen.dart';
import 'warranty_detail_screen.dart';

class WarrantyVaultScreen extends StatefulWidget {
  final String? initialFilter;

  const WarrantyVaultScreen({super.key, this.initialFilter});

  @override
  State<WarrantyVaultScreen> createState() => _WarrantyVaultScreenState();
}

class _WarrantyVaultScreenState extends State<WarrantyVaultScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  late String _filter;

  @override
  void initState() {
    super.initState();
    _filter = widget.initialFilter ?? 'all';
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<VaultController>();
    final query = _searchCtrl.text.trim().toLowerCase();

    final filtered = ctrl.warranties.where((w) {
      final matchesFilter = switch (_filter) {
        'active' => w.status == WarrantyStatus.active,
        'expiring' => w.status == WarrantyStatus.expiringSoon,
        'expired' => w.status == WarrantyStatus.expired,
        _ => true,
      };
      final matchesQuery = query.isEmpty ||
          w.productName.toLowerCase().contains(query) ||
          w.brandOrStore.toLowerCase().contains(query) ||
          (w.serialNumber?.toLowerCase().contains(query) ?? false);
      return matchesFilter && matchesQuery;
    }).toList();

    return SafeArea(
      child: Column(
        children: [
          const TopVaultBar(),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    context.tr('warranty_vault'),
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                ),
                ScaleTap(
                  onTap: () {
                    Navigator.of(context).push(
                      VaultPageRoute(page: const AddWarrantyScreen()),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      gradient: AppColors.violetButtonGradient,
                      borderRadius: BorderRadius.circular(13),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.violet.withValues(alpha: 0.35),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.add_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          context.tr('add_warranty'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Search bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (_) => setState(() {}),
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: context.tr('search_warranties'),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: AppColors.textSecondary,
                ),
                suffixIcon: query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AppColors.textSecondary,
                        ),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() {});
                        },
                      )
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Status Filter Chips
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _chip('all', '${context.tr('all')} (${ctrl.warranties.length})'),
                _chip(
                  'expiring',
                  '${context.tr('status_expiring')} (${ctrl.expiringSoonWarranties.length})',
                  activeColor: AppColors.amber,
                ),
                _chip(
                  'active',
                  '${context.tr('status_active')} (${ctrl.activeWarranties.length})',
                  activeColor: AppColors.mint,
                ),
                _chip(
                  'expired',
                  '${context.tr('status_expired')} (${ctrl.expiredWarranties.length})',
                  activeColor: AppColors.coral,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Warranties List
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.verified_user_outlined,
                          size: 46,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          context.tr('no_warranties'),
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 2, 20, 28),
                    itemCount: filtered.length,
                    itemBuilder: (context, idx) {
                      final warranty = filtered[idx];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: AnimatedEntrance(
                          index: idx.clamp(0, 7),
                          child: _WarrantyVaultCard(warranty: warranty),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _chip(
    String key,
    String label, {
    Color activeColor = AppColors.violet,
  }) {
    final active = _filter == key;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ScaleTap(
        onTap: () => setState(() => _filter = key),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
          decoration: BoxDecoration(
            color: active
                ? activeColor.withValues(alpha: 0.18)
                : AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: active ? activeColor : AppColors.border,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: active ? activeColor : AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _WarrantyVaultCard extends StatelessWidget {
  final WarrantyModel warranty;

  const _WarrantyVaultCard({required this.warranty});

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (warranty.status) {
      WarrantyStatus.active => AppColors.mint,
      WarrantyStatus.expiringSoon => AppColors.amber,
      WarrantyStatus.expired => AppColors.coral,
    };

    final badgeText = switch (warranty.status) {
      WarrantyStatus.expired => context.tr('status_expired'),
      WarrantyStatus.expiringSoon => warranty.daysRemaining == 0
          ? context.tr('expires_today')
          : context.tr('days_left', params: {'n': '${warranty.daysRemaining}'}),
      WarrantyStatus.active => context.tr('status_active'),
    };

    return ScaleTap(
      onTap: () {
        Navigator.of(context).push(
          VaultPageRoute(page: WarrantyDetailScreen(warrantyId: warranty.id)),
        );
      },
      child: VaultCard(
        padding: const EdgeInsets.all(16),
        borderColor: warranty.status == WarrantyStatus.expiringSoon
            ? AppColors.amber.withValues(alpha: 0.35)
            : AppColors.border,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.verified_user_rounded,
                    color: statusColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        warranty.productName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${warranty.brandOrStore.isEmpty ? context.l10n.coverageLabel(warranty.coverageType) : warranty.brandOrStore} • ${context.tr('months_short', params: {'n': '${warranty.durationMonths}'})}',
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
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: statusColor.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    badgeText,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Container(
                height: 6,
                width: double.infinity,
                color: AppColors.background,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: warranty.remainingRatio),
                  duration: const Duration(milliseconds: 650),
                  curve: Curves.easeOutCubic,
                  builder: (_, val, __) {
                    return FractionallySizedBox(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: val,
                      child: Container(color: statusColor),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  AppFormatters.money(
                    warranty.purchasePrice,
                    warranty.currencyCode,
                  ),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.event_outlined,
                  size: 13,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 4),
                Text(
                  AppFormatters.shortDate(warranty.expiryDate),
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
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