import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class ExpenseCategoryItem {
  final String name;
  final IconData icon;
  final Color color;

  const ExpenseCategoryItem({
    required this.name,
    required this.icon,
    required this.color,
  });
}



class AppConstants {
  AppConstants._();

  static const String appName = 'MintVault';
  static const String appTagline = 'Private expense & warranty vault — 100% offline.';
  static const String appVersion = '1.0.0';

  // Image assets (replace anytime in assets/images/)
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

  static ExpenseCategoryItem categoryFor(String name) {
    return categories.firstWhere(
      (c) => c.name.toLowerCase() == name.toLowerCase(),
      orElse: () => categories.last,
    );
  }
}