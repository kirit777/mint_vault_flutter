import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/page_transitions.dart';
import '../screens/notifications/notifications_screen.dart';
import '../state/vault_controller.dart';
import 'app_logo_badge.dart';
import 'scale_tap.dart';

class TopVaultBar extends StatelessWidget {
  final String? titleOverride;
  final Widget? trailingExtra;

  const TopVaultBar({
    super.key,
    this.titleOverride,
    this.trailingExtra,
  });

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<VaultController>();
    final unread = ctrl.unreadAlertsCount;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
      child: Row(
        children: [
          const AppLogoBadge(size: 34, borderRadius: 10),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              titleOverride ?? AppConstants.appName,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 19,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
          ),
          if (trailingExtra != null) ...[
            trailingExtra!,
            const SizedBox(width: 8),
          ],
          ScaleTap(
            onTap: () {
              Navigator.of(context).push(
                VaultPageRoute(page: const NotificationsScreen()),
              );
            },
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(
                    Icons.notifications_none_rounded,
                    color: AppColors.textPrimary,
                    size: 20,
                  ),
                  if (unread > 0)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.mint,
                          shape: BoxShape.circle,
                        ),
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
}