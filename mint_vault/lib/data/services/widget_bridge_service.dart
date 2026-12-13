import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_constants.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/utils/formatters.dart';
import '../models/expense_model.dart';

class WidgetBridgeService {
  WidgetBridgeService._();
  static final WidgetBridgeService instance = WidgetBridgeService._();

  static const MethodChannel _channel = MethodChannel('com.mintvault/widgets');

  final StreamController<String> _actionController =
      StreamController<String>.broadcast();
  bool _initialized = false;

  Stream<String> get actions => _actionController.stream;

  void initialize() {
    if (_initialized || kIsWeb) return;
    _initialized = true;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onWidgetAction' && call.arguments is String) {
        _actionController.add(call.arguments as String);
      }
    });
  }

  Future<String?> consumeInitialAction() async {
    if (kIsWeb) return null;
    initialize();
    try {
      final result =
          await _channel.invokeMethod<String>('getInitialWidgetAction');
      return result;
    } catch (_) {
      return null;
    }
  }

  Future<void> syncWidgets({
    required List<ExpenseModel> expenses,
    required double monthlyTotal,
    required String currencyCode,
    required String languageCode,
    required List<ExpenseCategoryItem> customCategories,
  }) async {
    if (kIsWeb) return;
    initialize();

    final l10n = AppLocalizations(Locale(languageCode));
    final latestFive = expenses.take(5).map((e) {
      final cat = AppConstants.categoryFor(e.category, custom: customCategories);
      final hex =
          '#${(cat.color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
      return {
        'title': e.title,
        'meta':
            '${l10n.categoryLabel(e.category)} • ${AppFormatters.dayMonth(e.date)}',
        'amount': AppFormatters.money(e.amount, currencyCode),
        'color': hex,
      };
    }).toList();

    final payload = {
      'addLabel': l10n.t('nav_add'),
      'recentTitle': l10n.t('recent_expenses'),
      'monthlyTotal':
          '${l10n.t('monthly_spending')}: ${AppFormatters.money(monthlyTotal, currencyCode)}',
      'emptyTitle': l10n.t('no_expenses_yet'),
      'emptySub': l10n.t('add_first_expense'),
      'expenses': latestFive,
    };

    try {
      await _channel.invokeMethod('updateWidgets', jsonEncode(payload));
    } catch (_) {
      // Safe no-op on non-Android platforms or tests
    }
  }
}