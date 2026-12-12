import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/currency_data.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/supported_languages.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/page_transitions.dart';
import '../../state/vault_controller.dart';
import '../../widgets/animated_entrance.dart';
import '../../widgets/scale_tap.dart';
import '../../widgets/top_vault_bar.dart';
import '../../widgets/vault_card.dart';
import '../lock/pin_lock_screen.dart';
import 'backup_restore_sheet.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _editProfileName(BuildContext context, VaultController ctrl) {
    final nameCtrl = TextEditingController(text: ctrl.settings.userName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border),
        ),
        title: Text(context.tr('display_name')),
        content: TextField(
          controller: nameCtrl,
          autofocus: true,
          style: const TextStyle(color: AppColors.textPrimary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(context.tr('cancel')),
          ),
          TextButton(
            onPressed: () async {
              final cleaned = nameCtrl.text.trim();
              if (cleaned.isNotEmpty) {
                await ctrl.updateSettings(userName: cleaned);
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(
              context.tr('save'),
              style: const TextStyle(color: AppColors.mint),
            ),
          ),
        ],
      ),
    );
  }

  void _editMonthlyBudget(BuildContext context, VaultController ctrl) {
    final budgetCtrl = TextEditingController(
      text: ctrl.settings.monthlyBudget.toStringAsFixed(0),
    );
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border),
        ),
        title: Text(context.tr('monthly_budget')),
        content: TextField(
          controller: budgetCtrl,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: InputDecoration(
            prefixText:
                '${CurrencyData.byCode(ctrl.settings.baseCurrencyCode).symbol} ',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(context.tr('cancel')),
          ),
          TextButton(
            onPressed: () async {
              final val = double.tryParse(budgetCtrl.text.trim());
              if (val != null && val > 0) {
                await ctrl.updateSettings(monthlyBudget: val);
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(
              context.tr('save'),
              style: const TextStyle(color: AppColors.mint),
            ),
          ),
        ],
      ),
    );
  }

  void _openLanguagePicker(BuildContext context, VaultController ctrl) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.74,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    context.tr('select_language'),
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: SupportedLanguages.all.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, idx) {
                        final lang = SupportedLanguages.all[idx];
                        final selected =
                            lang.code == ctrl.settings.languageCode;
                        return ScaleTap(
                          onTap: () async {
                            await ctrl.setLanguage(lang.code);
                            if (ctx.mounted) Navigator.pop(ctx);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.mintSoft
                                  : AppColors.surfaceElevated,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: selected
                                    ? AppColors.mint
                                    : AppColors.border,
                              ),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  lang.flag,
                                  style: const TextStyle(fontSize: 22),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        lang.nativeName,
                                        style: const TextStyle(
                                          color: AppColors.textPrimary,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14.5,
                                        ),
                                      ),
                                      Text(
                                        lang.englishName,
                                        style: const TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (selected)
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    color: AppColors.mint,
                                  ),
                              ],
                            ),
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
      },
    );
  }

  void _openExchangeRatesSheet(BuildContext context, VaultController ctrl) {
    final controllers = {
      for (final c in CurrencyData.supported)
        c.code: TextEditingController(
          text: (ctrl.settings.exchangeRates[c.code] ?? c.defaultRateToUsd)
              .toString(),
        ),
    };

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              14,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.72,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${context.tr('exchange_rates')} (1 USD =)',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () async {
                          final updated = Map<String, double>.from(
                            ctrl.settings.exchangeRates,
                          );
                          controllers.forEach((code, c) {
                            final parsed = double.tryParse(c.text.trim());
                            if (parsed != null && parsed > 0) {
                              updated[code] = parsed;
                            }
                          });
                          await ctrl.updateSettings(exchangeRates: updated);
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                        child: Text(
                          context.tr('save'),
                          style: const TextStyle(
                            color: AppColors.mint,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: CurrencyData.supported.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, idx) {
                        final cur = CurrencyData.supported[idx];
                        return Row(
                          children: [
                            SizedBox(
                              width: 78,
                              child: Text(
                                '${cur.symbol} ${cur.code}',
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Expanded(
                              child: TextField(
                                controller: controllers[cur.code],
                                enabled: cur.code != 'USD',
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmReset(BuildContext context, VaultController ctrl) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border),
        ),
        title: Text(context.tr('reset_all_data')),
        content: Text(
          context.tr('reset_confirm_msg'),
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
    if (ok == true) {
      await ctrl.resetAllLocalData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<VaultController>();
    final s = ctrl.settings;
    final currentLang = SupportedLanguages.byCode(s.languageCode);

    return SafeArea(
      child: Column(
        children: [
          const TopVaultBar(),
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              children: [
                AnimatedEntrance(
                  index: 0,
                  child: Text(
                    context.tr('settings'),
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Profile Card
                AnimatedEntrance(
                  index: 1,
                  child: ScaleTap(
                    onTap: () => _editProfileName(context, ctrl),
                    child: VaultCard(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              gradient: AppColors.mintButtonGradient,
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Center(
                              child: Text(
                                s.initials,
                                style: const TextStyle(
                                  color: AppColors.textOnMint,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.userName,
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  context.tr('offline_badge'),
                                  style: const TextStyle(
                                    color: AppColors.mint,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.edit_outlined,
                            color: AppColors.textSecondary,
                            size: 19,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Language, Currency & Budget
                AnimatedEntrance(
                  index: 2,
                  child: VaultCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _groupLabel(context.tr('currency_budget')),
                        const SizedBox(height: 12),
                        _settingRow(
                          icon: Icons.language_rounded,
                          iconColor: AppColors.mint,
                          title: context.tr('language'),
                          trailingText:
                              '${currentLang.flag} ${currentLang.nativeName}',
                          onTap: () => _openLanguagePicker(context, ctrl),
                        ),
                        const Divider(height: 22),
                        _settingRow(
                          icon: Icons.account_balance_wallet_outlined,
                          iconColor: AppColors.mint,
                          title: context.tr('monthly_budget'),
                          trailingText: AppFormatters.money(
                            s.monthlyBudget,
                            s.baseCurrencyCode,
                          ),
                          onTap: () => _editMonthlyBudget(context, ctrl),
                        ),
                        const Divider(height: 22),
                        _settingRow(
                          icon: Icons.currency_exchange_rounded,
                          iconColor: AppColors.sky,
                          title: context.tr('exchange_rates'),
                          trailingText: '1 USD',
                          onTap: () => _openExchangeRatesSheet(context, ctrl),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Reminders Card (30d / 7d / 1d + Live Test)
                AnimatedEntrance(
                  index: 3,
                  child: VaultCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _groupLabel(context.tr('reminders_section')),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(
                              Icons.notifications_active_outlined,
                              color: AppColors.violetBright,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                context.tr('warranty_reminders'),
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Switch(
                              value: s.warrantyRemindersEnabled,
                              onChanged: (v) => ctrl.updateSettings(
                                warrantyRemindersEnabled: v,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: AppConstants.reminderDayOptions.map((d) {
                            final active = s.defaultReminderDays.contains(d);
                            return ScaleTap(
                              onTap: () {
                                final updated = Set<int>.from(
                                  s.defaultReminderDays,
                                );
                                if (active) {
                                  updated.remove(d);
                                } else {
                                  updated.add(d);
                                }
                                ctrl.updateSettings(
                                  defaultReminderDays: updated.toList()
                                    ..sort((a, b) => b.compareTo(a)),
                                );
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: active
                                      ? AppColors.violetSoft
                                      : AppColors.surfaceElevated,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: active
                                        ? AppColors.violet
                                        : AppColors.border,
                                  ),
                                ),
                                child: Text(
                                  context.tr('days_before', params: {'n': '$d'}),
                                  style: TextStyle(
                                    color: active
                                        ? AppColors.violetBright
                                        : AppColors.textSecondary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const Divider(height: 22),
                        _settingRow(
                          icon: Icons.notifications_outlined,
                          iconColor: AppColors.mint,
                          title: context.tr('notifications'),
                          trailingText: '30d • 7d • 1d',
                          onTap: () => ctrl.sendTestWarrantyNotification(),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Security & Local Backup / Restore
                AnimatedEntrance(
                  index: 4,
                  child: VaultCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _groupLabel(context.tr('security_data')),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(
                              Icons.lock_outline_rounded,
                              color: AppColors.mint,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    context.tr('app_lock'),
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    context.tr('app_lock_sub'),
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: s.appLockEnabled,
                              onChanged: (enabled) async {
                                if (enabled) {
                                  await Navigator.of(context).push<bool>(
                                    VaultPageRoute(
                                      page: const PinLockScreen(
                                        mode: PinLockMode.setup,
                                      ),
                                    ),
                                  );
                                } else {
                                  await ctrl.setAppLock(enabled: false);
                                }
                              },
                            ),
                          ],
                        ),
                        const Divider(height: 22),
                        _settingRow(
                          icon: Icons.sd_storage_rounded,
                          iconColor: AppColors.mint,
                          title: context.tr('backup_restore'),
                          subtitle: context.tr('backup_restore_sub'),
                          onTap: () => BackupRestoreSheet.show(context),
                        ),
                        const Divider(height: 22),
                        _settingRow(
                          icon: Icons.delete_forever_outlined,
                          iconColor: AppColors.coral,
                          title: context.tr('reset_all_data'),
                          titleColor: AppColors.coral,
                          onTap: () => _confirmReset(context, ctrl),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 18),
                Center(
                  child: Text(
                    '${AppConstants.appName} v${AppConstants.appVersion}',
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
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

  Widget _groupLabel(String text) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        color: AppColors.textMuted,
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.9,
      ),
    );
  }

  Widget _settingRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    String? subtitle,
    String? trailingText,
    Color? titleColor,
    required VoidCallback onTap,
  }) {
    return ScaleTap(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: titleColor ?? AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11.5,
                    ),
                  ),
              ],
            ),
          ),
          if (trailingText != null) ...[
            const SizedBox(width: 8),
            Text(
              trailingText,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(width: 4),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.textMuted,
            size: 20,
          ),
        ],
      ),
    );
  }
}