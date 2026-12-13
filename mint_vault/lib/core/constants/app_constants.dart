import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class ExpenseCategoryItem {
  final String name;
  final IconData icon;
  final Color color;
  final bool isCustom;

  const ExpenseCategoryItem({
    required this.name,
    required this.icon,
    required this.color,
    this.isCustom = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'iconIndex': AppConstants.iconIndexFor(icon),
      'colorValue': color.toARGB32(),
      'isCustom': isCustom,
    };
  }

  factory ExpenseCategoryItem.fromJson(Map<String, dynamic> json) {
    final idx = (json['iconIndex'] as num?)?.toInt() ?? 0;
    final icons = AppConstants.customCategoryIcons;
    final safeIcon =
        (idx >= 0 && idx < icons.length) ? icons[idx] : icons.first;
    final colorVal =
        (json['colorValue'] as num?)?.toInt() ?? AppColors.mint.toARGB32();
    return ExpenseCategoryItem(
      name: (json['name'] as String?) ?? 'Custom',
      icon: safeIcon,
      color: Color(colorVal),
      isCustom: (json['isCustom'] as bool?) ?? true,
    );
  }
}

class AppConstants {
  AppConstants._();

  static const String appName = 'MintVault';
  static const String appTagline =
      'Private expense & warranty vault — 100% offline.';
  static const String appVersion = '1.0.0';

  static const String appIconAsset = 'assets/images/app_icon.png';
  static const String intro1Asset = 'assets/images/intro_1.png';
  static const String intro2Asset = 'assets/images/intro_2.png';
  static const String intro3Asset = 'assets/images/intro_3.png';

  static const List<ExpenseCategoryItem> categories = [
    ExpenseCategoryItem(
      name: 'Food & Dining',
      icon: Icons.restaurant_rounded,
      color: AppColors.mint,
    ),
    ExpenseCategoryItem(
      name: 'Tech & Gear',
      icon: Icons.devices_other_rounded,
      color: AppColors.violet,
    ),
    ExpenseCategoryItem(
      name: 'Transport',
      icon: Icons.directions_car_rounded,
      color: AppColors.sky,
    ),
    ExpenseCategoryItem(
      name: 'Shopping',
      icon: Icons.shopping_bag_rounded,
      color: AppColors.amber,
    ),
    ExpenseCategoryItem(
      name: 'Bills & Home',
      icon: Icons.home_rounded,
      color: AppColors.teal,
    ),
    ExpenseCategoryItem(
      name: 'Health',
      icon: Icons.favorite_rounded,
      color: AppColors.coral,
    ),
    ExpenseCategoryItem(
      name: 'Travel',
      icon: Icons.flight_takeoff_rounded,
      color: Color(0xFF60A5FA),
    ),
    ExpenseCategoryItem(
      name: 'Other',
      icon: Icons.category_rounded,
      color: Color(0xFF94A3B8),
    ),
  ];

  static const List<IconData> customCategoryIcons = [
    Icons.local_cafe_rounded,
    Icons.fitness_center_rounded,
    Icons.school_rounded,
    Icons.movie_rounded,
    Icons.pets_rounded,
    Icons.card_giftcard_rounded,
    Icons.sports_esports_rounded,
    Icons.music_note_rounded,
    Icons.local_gas_station_rounded,
    Icons.subscriptions_rounded,
    Icons.child_care_rounded,
    Icons.savings_rounded,
    Icons.build_rounded,
    Icons.bolt_rounded,
    Icons.local_grocery_store_rounded,
    Icons.work_rounded,
  ];

  static const List<Color> customCategoryColors = [
    AppColors.mint,
    AppColors.violet,
    AppColors.sky,
    AppColors.amber,
    AppColors.coral,
    AppColors.teal,
    Color(0xFFF472B6),
    Color(0xFFA3E635),
  ];

  static int iconIndexFor(IconData icon) {
    final idx = customCategoryIcons.indexOf(icon);
    return idx >= 0 ? idx : 0;
  }

  static const List<String> paymentMethods = [
    'Card',
    'UPI / Bank',
    'Cash',
    'Wallet',
  ];

  static const List<String> coverageTypes = [
    'Manufacturer',
    'Extended',
    'Store',
  ];

  static const List<int> durationPresetsMonths = [6, 12, 24, 36];

  static const List<int> reminderDayOptions = [30, 7, 1];

  static ExpenseCategoryItem categoryFor(
    String name, {
    List<ExpenseCategoryItem> custom = const [],
  }) {
    final lower = name.toLowerCase();
    for (final c in custom) {
      if (c.name.toLowerCase() == lower) return c;
    }
    return categories.firstWhere(
      (c) => c.name.toLowerCase() == lower,
      orElse: () => categories.last,
    );
  }
}