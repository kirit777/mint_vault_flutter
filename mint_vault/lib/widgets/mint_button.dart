import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import 'scale_tap.dart';

class MintButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool useViolet;
  final bool outlined;
  final bool isLoading;
  final double height;

  const MintButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.useViolet = false,
    this.outlined = false,
    this.isLoading = false,
    this.height = 54,
  });

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null || isLoading;
    final accent = useViolet ? AppColors.violet : AppColors.mint;
    final textColor = outlined
        ? accent
        : (useViolet ? Colors.white : AppColors.textOnMint);

    return ScaleTap(
      onTap: disabled ? null : onPressed,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 180),
        opacity: disabled ? 0.5 : 1.0,
        child: Container(
          height: height,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: outlined
                ? null
                : (useViolet
                    ? AppColors.violetButtonGradient
                    : AppColors.mintButtonGradient),
            color: outlined ? Colors.transparent : null,
            borderRadius: BorderRadius.circular(16),
            border: outlined ? Border.all(color: accent, width: 1.3) : null,
            boxShadow: outlined
                ? null
                : [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.25),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
          ),
          child: Center(
            child: isLoading
                ? SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: textColor,
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, color: textColor, size: 20),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        label,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.1,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}