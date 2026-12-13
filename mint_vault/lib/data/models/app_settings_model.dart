import '../../core/constants/app_constants.dart';

class AppSettingsModel {
  final String userName;
  final String languageCode;
  final String baseCurrencyCode;
  final double monthlyBudget;
  final bool warrantyRemindersEnabled;
  final List<int> defaultReminderDays;
  final bool appLockEnabled;
  final bool biometricEnabled;
  final String? pinCode;
  final bool hasCompletedOnboarding;
  final DateTime? lastBackupAt;
  final List<ExpenseCategoryItem> customCategories;

  const AppSettingsModel({
    this.userName = 'My Vault',
    this.languageCode = 'en',
    this.baseCurrencyCode = 'USD',
    this.monthlyBudget = 2000.0,
    this.warrantyRemindersEnabled = true,
    this.defaultReminderDays = const [30, 7, 1],
    this.appLockEnabled = false,
    this.biometricEnabled = false,
    this.pinCode,
    this.hasCompletedOnboarding = false,
    this.lastBackupAt,
    this.customCategories = const [],
  });

  factory AppSettingsModel.defaults() => const AppSettingsModel();

  String get initials {
    final parts = userName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'MV';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  AppSettingsModel copyWith({
    String? userName,
    String? languageCode,
    String? baseCurrencyCode,
    double? monthlyBudget,
    bool? warrantyRemindersEnabled,
    List<int>? defaultReminderDays,
    bool? appLockEnabled,
    bool? biometricEnabled,
    String? pinCode,
    bool clearPin = false,
    bool? hasCompletedOnboarding,
    DateTime? lastBackupAt,
    List<ExpenseCategoryItem>? customCategories,
  }) {
    return AppSettingsModel(
      userName: userName ?? this.userName,
      languageCode: languageCode ?? this.languageCode,
      baseCurrencyCode: baseCurrencyCode ?? this.baseCurrencyCode,
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      warrantyRemindersEnabled:
          warrantyRemindersEnabled ?? this.warrantyRemindersEnabled,
      defaultReminderDays: defaultReminderDays ?? this.defaultReminderDays,
      appLockEnabled: appLockEnabled ?? this.appLockEnabled,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      pinCode: clearPin ? null : (pinCode ?? this.pinCode),
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      lastBackupAt: lastBackupAt ?? this.lastBackupAt,
      customCategories: customCategories ?? this.customCategories,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userName': userName,
      'languageCode': languageCode,
      'baseCurrencyCode': baseCurrencyCode,
      'monthlyBudget': monthlyBudget,
      'warrantyRemindersEnabled': warrantyRemindersEnabled,
      'defaultReminderDays': defaultReminderDays,
      'appLockEnabled': appLockEnabled,
      'biometricEnabled': biometricEnabled,
      'hasCompletedOnboarding': hasCompletedOnboarding,
      'lastBackupAt': lastBackupAt?.toIso8601String(),
      'customCategories': customCategories.map((c) => c.toJson()).toList(),
    };
  }

  factory AppSettingsModel.fromJson(
    Map<String, dynamic> json, {
    String? existingPin,
  }) {
    final rawReminders = json['defaultReminderDays'];
    final reminders = rawReminders is List
        ? rawReminders.map((e) => (e as num).toInt()).toList()
        : const [30, 7, 1];

    final rawCats = json['customCategories'];
    final customCats = rawCats is List
        ? rawCats
            .whereType()
            .map(
              (m) => ExpenseCategoryItem.fromJson(Map<String, dynamic>.from(m)),
            )
            .toList()
        : <ExpenseCategoryItem>[];

    return AppSettingsModel(
      userName: (json['userName'] as String?) ?? 'My Vault',
      languageCode: (json['languageCode'] as String?) ?? 'en',
      baseCurrencyCode: (json['baseCurrencyCode'] as String?) ?? 'USD',
      monthlyBudget: (json['monthlyBudget'] as num?)?.toDouble() ?? 2000.0,
      warrantyRemindersEnabled:
          (json['warrantyRemindersEnabled'] as bool?) ?? true,
      defaultReminderDays: reminders,
      appLockEnabled: (json['appLockEnabled'] as bool?) ?? false,
      biometricEnabled: (json['biometricEnabled'] as bool?) ?? false,
      pinCode: existingPin,
      hasCompletedOnboarding: (json['hasCompletedOnboarding'] as bool?) ?? true,
      lastBackupAt: json['lastBackupAt'] != null
          ? DateTime.tryParse(json['lastBackupAt'] as String)
          : null,
      customCategories: customCats,
    );
  }
}