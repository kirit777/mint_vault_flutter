import 'package:flutter/material.dart';

class AppLanguage {
  final String code;
  final String flag;
  final String englishName;
  final String nativeName;
  final bool isRtl;

  const AppLanguage({
    required this.code,
    required this.flag,
    required this.englishName,
    required this.nativeName,
    this.isRtl = false,
  });

  Locale get locale => Locale(code);
}

class SupportedLanguages {
  SupportedLanguages._();

  static const List<AppLanguage> all = [
    AppLanguage(code: 'en', flag: '🇬🇧', englishName: 'English', nativeName: 'English'),
    AppLanguage(code: 'zh', flag: '🇨🇳', englishName: 'Mandarin Chinese', nativeName: '中文 (简体)'),
    AppLanguage(code: 'hi', flag: '🇮🇳', englishName: 'Hindi', nativeName: 'हिन्दी'),
    AppLanguage(code: 'es', flag: '🇪🇸', englishName: 'Spanish', nativeName: 'Español'),
    AppLanguage(code: 'ar', flag: '🇸🇦', englishName: 'Arabic', nativeName: 'العربية', isRtl: true),
    AppLanguage(code: 'fr', flag: '🇫🇷', englishName: 'French', nativeName: 'Français'),
    AppLanguage(code: 'bn', flag: '🇧🇩', englishName: 'Bengali', nativeName: 'বাংলা'),
    AppLanguage(code: 'pt', flag: '🇵🇹', englishName: 'Portuguese', nativeName: 'Português'),
    AppLanguage(code: 'ru', flag: '🇷🇺', englishName: 'Russian', nativeName: 'Русский'),
    AppLanguage(code: 'ur', flag: '🇵🇰', englishName: 'Urdu', nativeName: 'اردو', isRtl: true),
    AppLanguage(code: 'id', flag: '🇮🇩', englishName: 'Indonesian', nativeName: 'Bahasa Indonesia'),
    AppLanguage(code: 'de', flag: '🇩🇪', englishName: 'German', nativeName: 'Deutsch'),
    AppLanguage(code: 'ja', flag: '🇯🇵', englishName: 'Japanese', nativeName: '日本語'),
  ];

  static List<Locale> get locales => all.map((l) => l.locale).toList();

  static AppLanguage byCode(String code) {
    return all.firstWhere(
      (l) => l.code == code,
      orElse: () => all.first,
    );
  }
}