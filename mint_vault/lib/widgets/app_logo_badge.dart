import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';
import 'asset_or_fallback.dart';

class AppLogoBadge extends StatelessWidget {
  final double size;
  final double borderRadius;
  final bool showGlow;

  const AppLogoBadge({
    super.key,
    this.size = 36,
    this.borderRadius = 11,
    this.showGlow = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.mintSoft,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: AppColors.mint.withValues(alpha: 0.45),
          width: 1.1,
        ),
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: AppColors.mint.withValues(alpha: 0.28),
                  blurRadius: 28,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius - 1),
        child: AssetOrFallback(
          assetPath: AppConstants.appIconAsset,
          fit: BoxFit.cover,
          fallback: Center(
            child: Icon(
              Icons.shield_rounded,
              color: AppColors.mint,
              size: size * 0.56,
            ),
          ),
        ),
      ),
    );
  }
}