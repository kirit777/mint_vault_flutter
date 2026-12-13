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

  static const Map<String, Map<String, String>> _extraTranslations = {
    'en': {
      'search_currency': 'Search currency or country...',
      'select_currency': 'Select Currency',
      'custom_category': 'Custom',
      'add_custom_category': 'Add Custom Category',
      'category_name': 'Category Name',
      'category_name_hint': 'e.g., Gym, Coffee, Pets',
      'choose_icon': 'Icon',
      'choose_color': 'Color',
      'delete_category': 'Delete Category',
      'biometric_unlock': 'Fingerprint / Face ID',
      'biometric_sub': 'Unlock vault faster with device biometrics',
      'biometric_reason': 'Authenticate to unlock MintVault',
      'biometric_unavailable': 'Biometrics not available on this device',
      'enable_biometric_prompt': 'Enable Fingerprint / Face ID for faster unlock?',
    },
    'zh': {
      'search_currency': '搜索货币或国家...',
      'select_currency': '选择货币',
      'custom_category': '自定义',
      'add_custom_category': '添加自定义分类',
      'category_name': '分类名称',
      'category_name_hint': '例如：健身、咖啡、宠物',
      'choose_icon': '图标',
      'choose_color': '颜色',
      'delete_category': '删除分类',
      'biometric_unlock': '指纹 / 面容 ID',
      'biometric_sub': '使用设备生物识别快速解锁',
      'biometric_reason': '验证身份以解锁 MintVault',
      'biometric_unavailable': '此设备不支持生物识别',
      'enable_biometric_prompt': '是否启用指纹 / 面容 ID 快速解锁？',
    },
    'hi': {
      'search_currency': 'मुद्रा या देश खोजें...',
      'select_currency': 'मुद्रा चुनें',
      'custom_category': 'कस्टम',
      'add_custom_category': 'कस्टम श्रेणी जोड़ें',
      'category_name': 'श्रेणी का नाम',
      'category_name_hint': 'जैसे, जिम, कॉफी, पालतू',
      'choose_icon': 'आइकन',
      'choose_color': 'रंग',
      'delete_category': 'श्रेणी हटाएं',
      'biometric_unlock': 'फिंगरप्रिंट / फेस आईडी',
      'biometric_sub': 'बायोमेट्रिक्स से वॉल्ट तुरंत अनलॉक करें',
      'biometric_reason': 'MintVault अनलॉक करने के लिए सत्यापित करें',
      'biometric_unavailable': 'इस डिवाइस पर बायोमेट्रिक्स उपलब्ध नहीं हैं',
      'enable_biometric_prompt': 'तेज़ अनलॉक के लिए फिंगरप्रिंट / फेस आईडी चालू करें?',
    },
    'es': {
      'search_currency': 'Buscar moneda o país...',
      'select_currency': 'Seleccionar moneda',
      'custom_category': 'Personalizar',
      'add_custom_category': 'Nueva categoría',
      'category_name': 'Nombre de categoría',
      'category_name_hint': 'ej. Gimnasio, Café, Mascotas',
      'choose_icon': 'Icono',
      'choose_color': 'Color',
      'delete_category': 'Eliminar categoría',
      'biometric_unlock': 'Huella / Face ID',
      'biometric_sub': 'Desbloquea más rápido con biometría',
      'biometric_reason': 'Autentícate para desbloquear MintVault',
      'biometric_unavailable': 'Biometría no disponible en este dispositivo',
      'enable_biometric_prompt': '¿Activar Huella / Face ID para desbloquear?',
    },
    'ar': {
      'search_currency': 'ابحث عن العملة أو الدولة...',
      'select_currency': 'اختر العملة',
      'custom_category': 'مخصص',
      'add_custom_category': 'إضافة فئة مخصصة',
      'category_name': 'اسم الفئة',
      'category_name_hint': 'مثال: رياضة، قهوة، حيوانات',
      'choose_icon': 'الأيقونة',
      'choose_color': 'اللون',
      'delete_category': 'حذف الفئة',
      'biometric_unlock': 'البصمة / Face ID',
      'biometric_sub': 'افتح الخزنة بسرعة باستخدام البصمة أو الوجه',
      'biometric_reason': 'تحقق من هويتك لفتح MintVault',
      'biometric_unavailable': 'المصادقة الحيوية غير متوفرة على هذا الجهاز',
      'enable_biometric_prompt': 'تفعيل البصمة / Face ID للفتح السريع؟',
    },
    'fr': {
      'search_currency': 'Rechercher devise ou pays...',
      'select_currency': 'Choisir la devise',
      'custom_category': 'Personnalisé',
      'add_custom_category': 'Nouvelle catégorie',
      'category_name': 'Nom de la catégorie',
      'category_name_hint': 'ex. Sport, Café, Animaux',
      'choose_icon': 'Icône',
      'choose_color': 'Couleur',
      'delete_category': 'Supprimer la catégorie',
      'biometric_unlock': 'Empreinte / Face ID',
      'biometric_sub': 'Déverrouiller avec la biométrie',
      'biometric_reason': 'Authentifiez-vous pour ouvrir MintVault',
      'biometric_unavailable': 'Biométrie indisponible sur cet appareil',
      'enable_biometric_prompt': 'Activer Empreinte / Face ID ?',
    },
    'bn': {
      'search_currency': 'মুদ্রা বা দেশ খুঁজুন...',
      'select_currency': 'মুদ্রা নির্বাচন করুন',
      'custom_category': 'কাস্টম',
      'add_custom_category': 'নতুন ক্যাটাগরি যোগ করুন',
      'category_name': 'ক্যাটাগরির নাম',
      'category_name_hint': 'যেমন, জিম, কফি, পোষা প্রাণী',
      'choose_icon': 'আইকন',
      'choose_color': 'রঙ',
      'delete_category': 'ক্যাটাগরি মুছুন',
      'biometric_unlock': 'ফিঙ্গারপ্রিন্ট / ফেস আইডি',
      'biometric_sub': 'বায়োমেট্রিক্স দিয়ে দ্রুত আনলক করুন',
      'biometric_reason': 'MintVault আনলক করতে যাচাই করুন',
      'biometric_unavailable': 'এই ডিভাইসে বায়োমেট্রিক্স উপলব্ধ নয়',
      'enable_biometric_prompt': 'দ্রুত আনলকের জন্য ফিঙ্গারপ্রিন্ট / ফেস আইডি চালু করবেন?',
    },
    'pt': {
      'search_currency': 'Pesquisar moeda ou país...',
      'select_currency': 'Selecionar moeda',
      'custom_category': 'Personalizar',
      'add_custom_category': 'Nova categoria',
      'category_name': 'Nome da categoria',
      'category_name_hint': 'ex. Ginásio, Café, Animais',
      'choose_icon': 'Ícone',
      'choose_color': 'Cor',
      'delete_category': 'Eliminar categoria',
      'biometric_unlock': 'Impressão Digital / Face ID',
      'biometric_sub': 'Desbloquear mais rápido com biometria',
      'biometric_reason': 'Autentique para abrir o MintVault',
      'biometric_unavailable': 'Biometria indisponível neste dispositivo',
      'enable_biometric_prompt': 'Ativar Impressão Digital / Face ID?',
    },
    'ru': {
      'search_currency': 'Поиск валюты или страны...',
      'select_currency': 'Выбрать валюту',
      'custom_category': 'Своя',
      'add_custom_category': 'Новая категория',
      'category_name': 'Название категории',
      'category_name_hint': 'напр., Спорт, Кофе, Питомцы',
      'choose_icon': 'Иконка',
      'choose_color': 'Цвет',
      'delete_category': 'Удалить категорию',
      'biometric_unlock': 'Отпечаток / Face ID',
      'biometric_sub': 'Быстрая разблокировка по биометрии',
      'biometric_reason': 'Подтвердите личность для входа в MintVault',
      'biometric_unavailable': 'Биометрия недоступна на этом устройстве',
      'enable_biometric_prompt': 'Включить отпечаток / Face ID?',
    },
    'ur': {
      'search_currency': 'کرنسی یا ملک تلاش کریں...',
      'select_currency': 'کرنسی منتخب کریں',
      'custom_category': 'کسٹم',
      'add_custom_category': 'نئی کیٹیگری شامل کریں',
      'category_name': 'کیٹیگری کا نام',
      'category_name_hint': 'مثلاً جم، کافی، پالتو جانور',
      'choose_icon': 'آئیکن',
      'choose_color': 'رنگ',
      'delete_category': 'کیٹیگری حذف کریں',
      'biometric_unlock': 'فنگر پرنٹ / فیس آئی ڈی',
      'biometric_sub': 'بائیو میٹرکس سے تیزی سے ان لاک کریں',
      'biometric_reason': 'MintVault کھولنے کے لیے تصدیق کریں',
      'biometric_unavailable': 'اس ڈیوائس پر بائیو میٹرکس دستیاب نہیں',
      'enable_biometric_prompt': 'تیز ان لاک کے لیے فنگر پرنٹ / فیس آئی ڈی فعال کریں؟',
    },
    'id': {
      'search_currency': 'Cari mata uang atau negara...',
      'select_currency': 'Pilih Mata Uang',
      'custom_category': 'Kustom',
      'add_custom_category': 'Tambah Kategori Kustom',
      'category_name': 'Nama Kategori',
      'category_name_hint': 'mis. Gym, Kopi, Hewan',
      'choose_icon': 'Ikon',
      'choose_color': 'Warna',
      'delete_category': 'Hapus Kategori',
      'biometric_unlock': 'Sidik Jari / Face ID',
      'biometric_sub': 'Buka brankas lebih cepat dengan biometrik',
      'biometric_reason': 'Autentikasi untuk membuka MintVault',
      'biometric_unavailable': 'Biometrik tidak tersedia di perangkat ini',
      'enable_biometric_prompt': 'Aktifkan Sidik Jari / Face ID?',
    },
    'de': {
      'search_currency': 'Währung oder Land suchen...',
      'select_currency': 'Währung wählen',
      'custom_category': 'Eigene',
      'add_custom_category': 'Eigene Kategorie',
      'category_name': 'Kategoriename',
      'category_name_hint': 'z. B. Fitness, Kaffee, Haustiere',
      'choose_icon': 'Symbol',
      'choose_color': 'Farbe',
      'delete_category': 'Kategorie löschen',
      'biometric_unlock': 'Fingerabdruck / Face ID',
      'biometric_sub': 'Tresor schneller per Biometrie entsperren',
      'biometric_reason': 'Authentifizieren, um MintVault zu entsperren',
      'biometric_unavailable': 'Biometrie auf diesem Gerät nicht verfügbar',
      'enable_biometric_prompt': 'Fingerabdruck / Face ID aktivieren?',
    },
    'ja': {
      'search_currency': '通貨または国を検索...',
      'select_currency': '通貨を選択',
      'custom_category': 'カスタム',
      'add_custom_category': 'カスタムカテゴリを追加',
      'category_name': 'カテゴリ名',
      'category_name_hint': '例：ジム、カフェ、ペット',
      'choose_icon': 'アイコン',
      'choose_color': 'カラー',
      'delete_category': 'カテゴリを削除',
      'biometric_unlock': '指紋 / Face ID',
      'biometric_sub': '生体認証で素早くロック解除',
      'biometric_reason': 'MintVault のロックを解除するため認証してください',
      'biometric_unavailable': 'この端末では生体認証を利用できません',
      'enable_biometric_prompt': '指紋 / Face ID を有効にしますか？',
    },
  };

  String t(String key, {Map<String, String>? params}) {
    final code = locale.languageCode;
    String value = _allTranslations[code]?[key] ??
        _extraTranslations[code]?[key] ??
        translationsPart1['en']![key] ??
        _extraTranslations['en']![key] ??
        key;
    if (params != null) {
      params.forEach((k, v) {
        value = value.replaceAll('{$k}', v);
      });
    }
    return value;
  }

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
      case 'Other':
        return t('cat_other');
      default:
        return canonical; // Custom user-created category name
    }
  }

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