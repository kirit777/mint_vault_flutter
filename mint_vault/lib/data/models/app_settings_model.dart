import '../../core/constants/currency_data.dart';

class AppSettingsModel {
  final String userName;
  final String languageCode;
  final String baseCurrencyCode;
  final double monthlyBudget;
  final bool warrantyRemindersEnabled;
  final List<int> defaultReminderDays;
  final bool appLockEnabled;
  final String? pinCode;
  final bool hasCompletedOnboarding;
  final DateTime? lastBackupAt;
  final Map<String, double> exchangeRates;

  const AppSettingsModel({
    this.userName = 'My Vault',
    this.languageCode = 'en',
    this.baseCurrencyCode = 'USD',
    this.monthlyBudget = 2000.0,
    this.warrantyRemindersEnabled = true,
    this.defaultReminderDays = const [30, 7, 1],
    this.appLockEnabled = false,
    this.pinCode,
    this.hasCompletedOnboarding = false,
    this.lastBackupAt,
    required this.exchangeRates,
  });

  factory AppSettingsModel.defaults() {
    return AppSettingsModel(
      exchangeRates: CurrencyData.defaultRatesMap(),
    );
  }

  String get initials {
    final parts = userName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'MV';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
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
    String? pinCode,
    bool clearPin = false,
    bool? hasCompletedOnboarding,
    DateTime? lastBackupAt,
    Map<String, double>? exchangeRates,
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
      pinCode: clearPin ? null : (pinCode ?? this.pinCode),
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      lastBackupAt: lastBackupAt ?? this.lastBackupAt,
      exchangeRates: exchangeRates ?? this.exchangeRates,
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
      'hasCompletedOnboarding': hasCompletedOnboarding,
      'lastBackupAt': lastBackupAt?.toIso8601String(),
      'exchangeRates': exchangeRates,
    };
  }

  factory AppSettingsModel.fromJson(
    Map<String, dynamic> json, {
    String? existingPin,
  }) {
    final defaultRates = CurrencyData.defaultRatesMap();
    final rawRates = json['exchangeRates'];
    if (rawRates is Map) {
      rawRates.forEach((key, value) {
        if (value is num && value > 0) {
          defaultRates[key.toString()] = value.toDouble();
        }
      });
    }

    final rawReminders = json['defaultReminderDays'];
    final reminders = rawReminders is List
        ? rawReminders.map((e) => (e as num).toInt()).toList()
        : [30, 7, 1];

    return AppSettingsModel(
      userName: (json['userName'] as String?) ?? 'My Vault',
      languageCode: (json['languageCode'] as String?) ?? 'en',
      baseCurrencyCode: (json['baseCurrencyCode'] as String?) ?? 'USD',
      monthlyBudget: (json['monthlyBudget'] as num?)?.toDouble() ?? 2000.0,
      warrantyRemindersEnabled:
          (json['warrantyRemindersEnabled'] as bool?) ?? true,
      defaultReminderDays: reminders,
      appLockEnabled: (json['appLockEnabled'] as bool?) ?? false,
      pinCode: existingPin,
      hasCompletedOnboarding: (json['hasCompletedOnboarding'] as bool?) ?? true,
      lastBackupAt: json['lastBackupAt'] != null
          ? DateTime.tryParse(json['lastBackupAt'] as String)
          : null,
      exchangeRates: defaultRates,
    );
  }
}