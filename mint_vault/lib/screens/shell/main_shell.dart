import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../state/vault_controller.dart';
import '../analytics/analytics_screen.dart';
import '../expense/add_expense_screen.dart';
import '../overview/overview_screen.dart';
import '../settings/settings_screen.dart';
import '../warranty/warranty_vault_screen.dart';

class MainShell extends StatefulWidget {
  final int initialIndex;

  const MainShell({super.key, this.initialIndex = 0});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _currentIndex;
  String? _vaultFilterRequest;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<VaultController>().requestNotificationPermissionsAndSync();
    });
  }

  void _switchTab(int index, {String? vaultFilter}) {
    HapticFeedback.selectionClick();
    setState(() {
      _currentIndex = index;
      if (vaultFilter != null) {
        _vaultFilterRequest = vaultFilter;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      OverviewScreen(
        onOpenVaultExpiring: () => _switchTab(2, vaultFilter: 'expiring'),
        onOpenAddTab: () => _switchTab(1),
      ),
      AddExpenseScreen(
        onSavedSuccess: () => _switchTab(0),
      ),
      WarrantyVaultScreen(
        key: ValueKey('vault_${_vaultFilterRequest ?? "all"}'),
        initialFilter: _vaultFilterRequest,
      ),
      const AnalyticsScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: KeyedSubtree(
          key: ValueKey<int>(_currentIndex),
          child: pages[_currentIndex],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(
            top: BorderSide(color: AppColors.border, width: 1),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              children: [
                _navItem(
                  index: 0,
                  icon: Icons.grid_view_rounded,
                  label: context.tr('nav_overview'),
                ),
                _navItem(
                  index: 1,
                  icon: Icons.add_circle_rounded,
                  label: context.tr('nav_add'),
                  isPrimaryAction: true,
                ),
                _navItem(
                  index: 2,
                  icon: Icons.verified_user_rounded,
                  label: context.tr('nav_vault'),
                  activeColor: AppColors.violet,
                ),
                _navItem(
                  index: 3,
                  icon: Icons.bar_chart_rounded,
                  label: context.tr('nav_analytics'),
                ),
                _navItem(
                  index: 4,
                  icon: Icons.settings_rounded,
                  label: context.tr('nav_settings'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem({
    required int index,
    required IconData icon,
    required String label,
    Color activeColor = AppColors.mint,
    bool isPrimaryAction = false,
  }) {
    final active = _currentIndex == index;
    final color = active ? activeColor : AppColors.textMuted;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _switchTab(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          decoration: BoxDecoration(
            color: active
                ? activeColor.withValues(alpha: 0.13)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: active ? 1.12 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  icon,
                  color: isPrimaryAction && !active
                      ? AppColors.mint.withValues(alpha: 0.8)
                      : color,
                  size: isPrimaryAction ? 24 : 22,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: 10.5,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}