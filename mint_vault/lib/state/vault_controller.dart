import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../core/constants/app_constants.dart';
import '../data/models/alert_model.dart';
import '../data/models/app_settings_model.dart';
import '../data/models/expense_model.dart';
import '../data/models/warranty_model.dart';
import '../data/services/backup_service.dart';
import '../data/services/database_service.dart';
import '../data/services/notification_service.dart';
import '../data/services/receipt_storage_service.dart';
import '../data/services/widget_bridge_service.dart';

class VaultController extends ChangeNotifier {
  static const String _prefsSettingsKey = 'mint_vault_settings_v1';
  static const String _prefsPinKey = 'mint_vault_pin_v1';

  final _uuid = const Uuid();

  bool _isLoading = true;
  bool _isUnlocked = false;
  int? _pendingTabIndex;
  AppSettingsModel _settings = AppSettingsModel.defaults();
  List<ExpenseModel> _expenses = [];
  List<WarrantyModel> _warranties = [];
  List<AlertModel> _alerts = [];
  List<File> _localBackups = [];

  bool get isLoading => _isLoading;
  bool get isUnlocked => _isUnlocked;
  AppSettingsModel get settings => _settings;
  Locale get locale => Locale(_settings.languageCode);
  List<ExpenseModel> get expenses => List.unmodifiable(_expenses);
  List<WarrantyModel> get warranties => List.unmodifiable(_warranties);
  List<AlertModel> get alerts => List.unmodifiable(_alerts);
  List<File> get localBackups => List.unmodifiable(_localBackups);

  int get unreadAlertsCount => _alerts.where((a) => !a.isRead).length;

  int? consumePendingTab() {
    final tab = _pendingTabIndex;
    _pendingTabIndex = null;
    return tab;
  }

  List<ExpenseCategoryItem> get allCategories => [
        ...AppConstants.categories,
        ..._settings.customCategories,
      ];

  ExpenseCategoryItem categoryFor(String name) {
    return AppConstants.categoryFor(
      name,
      custom: _settings.customCategories,
    );
  }

  double get currentMonthTotal {
    final now = DateTime.now();
    return monthTotal(now.year, now.month);
  }

  double monthTotal(int year, int month) {
    return _expenses
        .where((e) => e.date.year == year && e.date.month == month)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  double yearTotal(int year) {
    return _expenses
        .where((e) => e.date.year == year)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  double get budgetUsageRatio {
    if (_settings.monthlyBudget <= 0) return 0;
    return (currentMonthTotal / _settings.monthlyBudget).clamp(0.0, 1.0);
  }

  double get monthOverMonthDeltaPercent {
    final now = DateTime.now();
    final prevMonth = DateTime(now.year, now.month - 1);
    final prev = monthTotal(prevMonth.year, prevMonth.month);
    if (prev <= 0) return 0;
    return ((currentMonthTotal - prev) / prev) * 100;
  }

  List<WarrantyModel> get expiringSoonWarranties => _warranties
      .where((w) => w.status == WarrantyStatus.expiringSoon)
      .toList();

  List<WarrantyModel> get activeWarranties =>
      _warranties.where((w) => w.status == WarrantyStatus.active).toList();

  List<WarrantyModel> get expiredWarranties =>
      _warranties.where((w) => w.status == WarrantyStatus.expired).toList();

  List<MapEntry<String, double>> categoryBreakdown({
    required bool isYearly,
    DateTime? referenceDate,
  }) {
    final ref = referenceDate ?? DateTime.now();
    final Map<String, double> totals = {};
    for (final e in _expenses) {
      final matches = isYearly
          ? e.date.year == ref.year
          : (e.date.year == ref.year && e.date.month == ref.month);
      if (!matches) continue;
      totals[e.category] = (totals[e.category] ?? 0) + e.amount;
    }
    final list = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return list;
  }

  List<MapEntry<String, double>> currentMonthWeeklyBuckets() {
    final now = DateTime.now();
    final buckets = [0.0, 0.0, 0.0, 0.0];
    for (final e in _expenses) {
      if (e.date.year != now.year || e.date.month != now.month) continue;
      final idx = ((e.date.day - 1) ~/ 8).clamp(0, 3);
      buckets[idx] += e.amount;
    }
    return [
      MapEntry('W1', buckets[0]),
      MapEntry('W2', buckets[1]),
      MapEntry('W3', buckets[2]),
      MapEntry('W4', buckets[3]),
    ];
  }

  List<MapEntry<String, double>> recentSixMonthBuckets() {
    const labels = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final now = DateTime.now();
    final List<MapEntry<String, double>> result = [];
    for (int i = 5; i >= 0; i--) {
      final target = DateTime(now.year, now.month - i, 1);
      result.add(MapEntry(
        labels[target.month - 1],
        monthTotal(target.year, target.month),
      ));
    }
    return result;
  }

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    WidgetBridgeService.instance.initialize();
    final initialAction =
        await WidgetBridgeService.instance.consumeInitialAction();
    if (initialAction == 'add_expense') {
      _pendingTabIndex = 2;
    }

    final prefs = await SharedPreferences.getInstance();
    final savedPin = prefs.getString(_prefsPinKey);
    final rawSettings = prefs.getString(_prefsSettingsKey);

    if (rawSettings != null) {
      _settings = AppSettingsModel.fromJson(
        jsonDecode(rawSettings) as Map<String, dynamic>,
        existingPin: savedPin,
      );
    } else {
      _settings = AppSettingsModel.defaults().copyWith(pinCode: savedPin);
    }

    _isUnlocked = !_settings.appLockEnabled || _settings.pinCode == null;

    await reloadFromDatabase();
    await _syncSmartAlerts();
    await refreshLocalBackups();
    await _syncLocalPushNotifications();
    await _syncHomeWidgets();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _syncHomeWidgets() async {
    await WidgetBridgeService.instance.syncWidgets(
      expenses: _expenses,
      monthlyTotal: currentMonthTotal,
      currencyCode: _settings.baseCurrencyCode,
      languageCode: _settings.languageCode,
      customCategories: _settings.customCategories,
    );
  }

  Future<void> _syncLocalPushNotifications() async {
    await NotificationService.instance.syncAllWarranties(
      warranties: _warranties,
      enabled: _settings.warrantyRemindersEnabled,
      languageCode: _settings.languageCode,
    );
  }

  Future<bool> requestNotificationPermissionsAndSync() async {
    final granted = await NotificationService.instance.requestPermissions();
    if (granted && _settings.warrantyRemindersEnabled) {
      await _syncLocalPushNotifications();
    }
    return granted;
  }

  Future<void> sendTestWarrantyNotification() async {
    await NotificationService.instance.sendTestNotification(
      _settings.languageCode,
    );
  }

  Future<void> reloadFromDatabase() async {
    _expenses = await DatabaseService.instance.getAllExpenses();
    _warranties = await DatabaseService.instance.getAllWarranties();
    _alerts = await DatabaseService.instance.getAllAlerts();
    notifyListeners();
  }

  Future<void> _persistSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsSettingsKey, jsonEncode(_settings.toJson()));
    if (_settings.pinCode != null) {
      await prefs.setString(_prefsPinKey, _settings.pinCode!);
    } else {
      await prefs.remove(_prefsPinKey);
    }
  }

  Future<void> completeOnboarding() async {
    _settings = _settings.copyWith(hasCompletedOnboarding: true);
    await _persistSettings();
    await requestNotificationPermissionsAndSync();
    await _syncHomeWidgets();
    notifyListeners();
  }

  bool verifyPin(String entered) {
    if (_settings.pinCode == null || entered == _settings.pinCode) {
      _isUnlocked = true;
      notifyListeners();
      return true;
    }
    return false;
  }

  void unlockWithBiometrics() {
    _isUnlocked = true;
    notifyListeners();
  }

  Future<void> setAppLock({
    required bool enabled,
    String? pin,
    bool? biometricEnabled,
  }) async {
    _settings = _settings.copyWith(
      appLockEnabled: enabled,
      biometricEnabled:
          enabled ? (biometricEnabled ?? _settings.biometricEnabled) : false,
      pinCode: enabled ? (pin ?? _settings.pinCode) : null,
      clearPin: !enabled,
    );
    if (!enabled) _isUnlocked = true;
    await _persistSettings();
    notifyListeners();
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    _settings = _settings.copyWith(biometricEnabled: enabled);
    await _persistSettings();
    notifyListeners();
  }

  Future<void> setLanguage(String languageCode) async {
    _settings = _settings.copyWith(languageCode: languageCode);
    await _persistSettings();
    await _syncLocalPushNotifications();
    await _syncHomeWidgets();
    notifyListeners();
  }

  Future<void> addCustomCategory(ExpenseCategoryItem item) async {
    final exists = allCategories.any(
      (c) => c.name.toLowerCase() == item.name.trim().toLowerCase(),
    );
    if (exists) return;

    final updated = [
      ..._settings.customCategories,
      ExpenseCategoryItem(
        name: item.name.trim(),
        icon: item.icon,
        color: item.color,
        isCustom: true,
      ),
    ];
    _settings = _settings.copyWith(customCategories: updated);
    await _persistSettings();
    await _syncHomeWidgets();
    notifyListeners();
  }

  Future<void> deleteCustomCategory(String name) async {
    final updated = _settings.customCategories
        .where((c) => c.name.toLowerCase() != name.toLowerCase())
        .toList();
    _settings = _settings.copyWith(customCategories: updated);
    await _persistSettings();
    await _syncHomeWidgets();
    notifyListeners();
  }

  Future<void> updateSettings({
    String? userName,
    String? languageCode,
    String? baseCurrencyCode,
    double? monthlyBudget,
    bool? warrantyRemindersEnabled,
    List<int>? defaultReminderDays,
  }) async {
    _settings = _settings.copyWith(
      userName: userName,
      languageCode: languageCode,
      baseCurrencyCode: baseCurrencyCode,
      monthlyBudget: monthlyBudget,
      warrantyRemindersEnabled: warrantyRemindersEnabled,
      defaultReminderDays: defaultReminderDays,
    );
    await _persistSettings();
    await _syncSmartAlerts();

    if (warrantyRemindersEnabled == true) {
      await NotificationService.instance.requestPermissions();
    }
    if (warrantyRemindersEnabled != null || languageCode != null) {
      await _syncLocalPushNotifications();
    }
    await _syncHomeWidgets();
    notifyListeners();
  }

  Future<ExpenseModel> saveExpense({
    String? existingId,
    required String title,
    required double amount,
    required String category,
    required String paymentMethod,
    required DateTime date,
    String? notes,
    String? receiptPath,
    String? linkedWarrantyId,
  }) async {
    final model = ExpenseModel(
      id: existingId ?? _uuid.v4(),
      title: title.trim(),
      amount: amount,
      currencyCode: _settings.baseCurrencyCode,
      category: category,
      paymentMethod: paymentMethod,
      date: date,
      notes: notes?.trim().isEmpty == true ? null : notes?.trim(),
      receiptPath: receiptPath,
      linkedWarrantyId: linkedWarrantyId,
      createdAt: DateTime.now(),
    );
    await DatabaseService.instance.upsertExpense(model);
    await reloadFromDatabase();
    await _syncSmartAlerts();
    await _syncHomeWidgets();
    return model;
  }

  Future<void> deleteExpense(String id) async {
    await DatabaseService.instance.deleteExpense(id);
    await reloadFromDatabase();
    await _syncSmartAlerts();
    await _syncHomeWidgets();
  }

  Future<WarrantyModel> saveWarranty({
    String? existingId,
    required String productName,
    required String brandOrStore,
    required double purchasePrice,
    required String currencyCode,
    required String coverageType,
    required int durationMonths,
    required DateTime purchaseDate,
    required DateTime expiryDate,
    String? serialNumber,
    String? notes,
    String? receiptPath,
    String? linkedExpenseId,
    required List<int> reminderDays,
  }) async {
    final model = WarrantyModel(
      id: existingId ?? _uuid.v4(),
      productName: productName.trim(),
      brandOrStore: brandOrStore.trim(),
      purchasePrice: purchasePrice,
      currencyCode: currencyCode,
      coverageType: coverageType,
      durationMonths: durationMonths,
      purchaseDate: purchaseDate,
      expiryDate: expiryDate,
      serialNumber:
          serialNumber?.trim().isEmpty == true ? null : serialNumber?.trim(),
      notes: notes?.trim().isEmpty == true ? null : notes?.trim(),
      receiptPath: receiptPath,
      linkedExpenseId: linkedExpenseId,
      reminderDays: reminderDays.isEmpty ? const [30, 7, 1] : reminderDays,
      createdAt: DateTime.now(),
    );
    await DatabaseService.instance.upsertWarranty(model);
    await reloadFromDatabase();
    await _syncSmartAlerts();

    if (_settings.warrantyRemindersEnabled) {
      await NotificationService.instance.requestPermissions();
      await NotificationService.instance.scheduleWarrantyNotifications(
        warranty: model,
        languageCode: _settings.languageCode,
      );
    }
    return model;
  }

  Future<void> deleteWarranty(String id) async {
    await NotificationService.instance.cancelWarrantyNotifications(id);
    await DatabaseService.instance.deleteWarranty(id);
    await reloadFromDatabase();
  }

  Future<void> markAllAlertsRead() async {
    await DatabaseService.instance.markAllAlertsRead();
    await reloadFromDatabase();
  }

  Future<void> markAlertRead(String id) async {
    await DatabaseService.instance.markAlertRead(id);
    await reloadFromDatabase();
  }

  Future<void> _syncSmartAlerts() async {
    final existingIds = _alerts.map((a) => a.id).toSet();

    if (_settings.warrantyRemindersEnabled) {
      for (final w in _warranties) {
        final left = w.daysRemaining;
        if (left >= 0 && left <= 30) {
          final alertId =
              'warranty_exp_${w.id}_${w.expiryDate.toIso8601String().substring(0, 10)}';
          if (!existingIds.contains(alertId)) {
            await DatabaseService.instance.upsertAlert(
              AlertModel(
                id: alertId,
                title: '${w.productName} ($left d)',
                subtitle:
                    '${w.coverageType} • ${w.brandOrStore.isEmpty ? "MintVault" : w.brandOrStore}',
                type: AlertType.warranty,
                referenceId: w.id,
                createdAt: DateTime.now(),
              ),
            );
          }
        }
      }
    }

    if (_settings.monthlyBudget > 0) {
      final now = DateTime.now();
      final ratio = currentMonthTotal / _settings.monthlyBudget;
      if (ratio >= 0.8) {
        final threshold = ratio >= 1.0 ? '100' : '80';
        final alertId = 'budget_${now.year}_${now.month}_$threshold';
        if (!existingIds.contains(alertId)) {
          await DatabaseService.instance.upsertAlert(
            AlertModel(
              id: alertId,
              title: ratio >= 1.0
                  ? 'Monthly budget exceeded (100%+)'
                  : 'Monthly budget ${(ratio * 100).round()}% used',
              subtitle: 'Check category breakdown in Analytics.',
              type: AlertType.budget,
              createdAt: DateTime.now(),
            ),
          );
        }
      }
    }

    _alerts = await DatabaseService.instance.getAllAlerts();
    notifyListeners();
  }

  Future<void> refreshLocalBackups() async {
    _localBackups = await BackupService.instance.listLocalBackups();
    notifyListeners();
  }

  Future<File> createAndSaveLocalBackup({bool shareAfterSave = false}) async {
    final file = await BackupService.instance.createLocalBackup(
      expenses: _expenses,
      warranties: _warranties,
      alerts: _alerts,
      settings: _settings,
    );
    _settings = _settings.copyWith(lastBackupAt: DateTime.now());
    await _persistSettings();

    await DatabaseService.instance.upsertAlert(
      AlertModel(
        id: 'backup_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Local backup created',
        subtitle:
            '${_expenses.length} expenses • ${_warranties.length} warranties',
        type: AlertType.system,
        isRead: true,
        createdAt: DateTime.now(),
      ),
    );

    await reloadFromDatabase();
    await refreshLocalBackups();

    if (shareAfterSave) {
      await BackupService.instance.shareBackupFile(file);
    }
    return file;
  }

  Future<BackupRestoreResult> restoreFromFile(
    File file, {
    required bool replaceExisting,
  }) async {
    final result = await BackupService.instance.parseBackupFile(
      file,
      preservePin: _settings.pinCode,
    );

    await DatabaseService.instance.importBulk(
      expenses: result.expenses,
      warranties: result.warranties,
      alerts: result.alerts,
      replaceExisting: replaceExisting,
    );

    if (result.settings != null && replaceExisting) {
      _settings = result.settings!.copyWith(hasCompletedOnboarding: true);
      await _persistSettings();
    }

    await reloadFromDatabase();
    await _syncSmartAlerts();
    await _syncLocalPushNotifications();
    await _syncHomeWidgets();
    return result;
  }

  Future<void> resetAllLocalData() async {
    await NotificationService.instance.cancelAll();
    await DatabaseService.instance.clearAllData();
    await ReceiptStorageService.instance.clearAllReceipts();
    final keepLang = _settings.languageCode;
    final keepCur = _settings.baseCurrencyCode;
    _settings = AppSettingsModel.defaults().copyWith(
      hasCompletedOnboarding: true,
      languageCode: keepLang,
      baseCurrencyCode: keepCur,
    );
    _isUnlocked = true;
    await _persistSettings();
    await reloadFromDatabase();
    await _syncHomeWidgets();
  }
}