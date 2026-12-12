import 'package:flutter/material.dart';

class AssetOrFallback extends StatelessWidget {
  final String assetPath;
  final BoxFit fit;
  final Widget fallback;

  const AssetOrFallback({
    super.key,
    required this.assetPath,
    required this.fallback,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      fit: fit,
      errorBuilder: (context, error, stackTrace) => fallback,
    );
  }
}