import 'package:flutter/material.dart';
import 'supported_languages.dart';
import 'translations_part1.dart';
import 'translations_part2.dart';

class AppLocalizations {
  final Locale locale;

  const AppLocalizations(this.locale);

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        const AppLocalizations(Locale('en'));
  }

  static final Map<String, Map<String, String>> _allTranslations = {
    ...translationsPart1,
    ...translationsPart2,
  };

  /// Looks up a translation key with automatic English fallback.
  String t(String key, {Map<String, String>? params}) {
    final langMap = _allTranslations[locale.languageCode] ?? translationsPart1['en']!;
    String value = langMap[key] ?? translationsPart1['en']![key] ?? key;
    if (params != null) {
      params.forEach((k, v) {
        value = value.replaceAll('{$k}', v);
      });
    }
    return value;
  }

  /// Translates stored canonical category names while keeping DB keys stable.
  String categoryLabel(String canonical) {
    switch (canonical) {
      case 'Food & Dining':
        return t('cat_food');
      case 'Tech & Gear':
        return t('cat_tech');
      case 'Transport':
        return t('cat_transport');
      case 'Shopping':
        return t('cat_shopping');
      case 'Bills & Home':
        return t('cat_bills');
      case 'Health':
        return t('cat_health');
      case 'Travel':
        return t('cat_travel');
      default:
        return t('cat_other');
    }
  }

  /// Translates stored canonical payment method names.
  String paymentLabel(String canonical) {
    switch (canonical) {
      case 'Card':
        return t('pay_card');
      case 'UPI / Bank':
        return t('pay_upi');
      case 'Cash':
        return t('pay_cash');
      case 'Wallet':
        return t('pay_wallet');
      default:
        return canonical;
    }
  }

  /// Translates stored canonical warranty coverage types.
  String coverageLabel(String canonical) {
    switch (canonical) {
      case 'Manufacturer':
        return t('cov_manufacturer');
      case 'Extended':
        return t('cov_extended');
      case 'Store':
        return t('cov_store');
      default:
        return canonical;
    }
  }
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return SupportedLanguages.all.any((l) => l.code == locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

extension LocalizationContextExt on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  String tr(String key, {Map<String, String>? params}) =>
      AppLocalizations.of(this).t(key, params: params);
}