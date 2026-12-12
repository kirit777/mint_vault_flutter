class NotificationCopy {
  final String title;
  final String body;

  const NotificationCopy({required this.title, required this.body});
}

class NotificationTranslations {
  NotificationTranslations._();

  static const Map<String, Map<String, String>> _strings = {
    'en': {
      'm_title': '1 Month Left • {product}',
      'm_body': 'Your {product} warranty expires on {date}. Check your receipt and serial number in MintVault.',
      'w_title': '1 Week Left • {product}',
      'w_body': 'Only 7 days left! Your {product} warranty expires on {date}. Inspect your item now if you need a claim.',
      'd_title': 'Expires Tomorrow • {product}',
      'd_body': 'Final reminder! Your {product} warranty ends tomorrow ({date}). Open MintVault to access your invoice.',
      'c_title': '{days} Days Left • {product}',
      'c_body': 'Your {product} warranty expires on {date}. Open MintVault to review coverage details.',
      'test_title': 'MintVault Alerts Active',
      'test_body': 'You will receive reminders 1 month, 1 week, and 1 day before each warranty expires.',
    },
    'zh': {
      'm_title': '剩余 1 个月 • {product}',
      'm_body': '您的 {product} 保修将于 {date} 到期。请在 MintVault 中核对发票与序列号。',
      'w_title': '剩余 1 周 • {product}',
      'w_body': '仅剩 7 天！{product} 保修将于 {date} 到期，如需售后请尽快检查设备。',
      'd_title': '明天到期 • {product}',
      'd_body': '最后提醒！您的 {product} 保修将于明天（{date}）到期，请打开 MintVault 查看凭证。',
      'c_title': '剩余 {days} 天 • {product}',
      'c_body': '您的 {product} 保修将于 {date} 到期，点击查看详情。',
      'test_title': 'MintVault 提醒已开启',
      'test_body': '系统将在每项保修到期前 1 个月、1 周和 1 天向您发送通知。',
    },
    'hi': {
      'm_title': '1 महीना शेष • {product}',
      'm_body': 'आपकी {product} वारंटी {date} को समाप्त होगी। MintVault में रसीद और सीरियल नंबर जांचें।',
      'w_title': '1 सप्ताह शेष • {product}',
      'w_body': 'केवल 7 दिन बचे हैं! {product} वारंटी {date} को समाप्त हो रही है। क्लेम के लिए अभी जांच करें।',
      'd_title': 'कल समाप्त हो रही है • {product}',
      'd_body': 'अंतिम रिमाइंडर! आपकी {product} वारंटी कल ({date}) समाप्त होगी। बिल देखने के लिए MintVault खोलें।',
      'c_title': '{days} दिन शेष • {product}',
      'c_body': 'आपकी {product} वारंटी {date} को समाप्त होगी। विवरण देखने के लिए MintVault खोलें।',
      'test_title': 'MintVault अलर्ट सक्रिय हैं',
      'test_body': 'आपको हर वारंटी समाप्त होने से 1 महीने, 1 सप्ताह और 1 दिन पहले सूचना मिलेगी।',
    },
    'es': {
      'm_title': 'Falta 1 mes • {product}',
      'm_body': 'La garantía de {product} vence el {date}. Revisa tu recibo y número de serie en MintVault.',
      'w_title': 'Falta 1 semana • {product}',
      'w_body': '¡Solo quedan 7 días! Tu garantía de {product} vence el {date}. Revisa el producto si necesitas reclamar.',
      'd_title': 'Vence mañana • {product}',
      'd_body': '¡Último aviso! La garantía de {product} termina mañana ({date}). Abre MintVault para ver tu factura.',
      'c_title': 'Faltan {days} días • {product}',
      'c_body': 'La garantía de {product} vence el {date}. Abre MintVault para consultar tu cobertura.',
      'test_title': 'Alertas de MintVault activas',
      'test_body': 'Recibirás avisos 1 mes, 1 semana y 1 día antes de que venza cada garantía.',
    },
    'ar': {
      'm_title': 'متبقي شهر واحد • {product}',
      'm_body': 'ينتهي ضمان {product} في {date}. راجع الفاتورة والرقم التسلسلي في MintVault.',
      'w_title': 'متبقي أسبوع واحد • {product}',
      'w_body': 'تبقى 7 أيام فقط! ينتهي ضمان {product} في {date}. افحص جهازك الآن إذا كنت تحتاج للمطالبة.',
      'd_title': 'ينتهي غداً • {product}',
      'd_body': 'تذكير أخير! ينتهي ضمان {product} غداً ({date}). افتح MintVault للوصول إلى فاتورتك.',
      'c_title': 'متبقي {days} يوم • {product}',
      'c_body': 'ينتهي ضمان {product} في {date}. افتح MintVault لمراجعة تفاصيل التغطية.',
      'test_title': 'تنبيهات MintVault مفعّلة',
      'test_body': 'ستتلقى تذكيرات قبل انتهاء كل ضمان بشهر واحد، وأسبوع واحد، ويوم واحد.',
    },
    'fr': {
      'm_title': 'Plus qu’1 mois • {product}',
      'm_body': 'La garantie de {product} expire le {date}. Vérifiez votre reçu et numéro de série dans MintVault.',
      'w_title': 'Plus qu’1 semaine • {product}',
      'w_body': 'Plus que 7 jours ! La garantie de {product} expire le {date}. Contrôlez votre appareil dès maintenant.',
      'd_title': 'Expire demain • {product}',
      'd_body': 'Dernier rappel ! La garantie de {product} se termine demain ({date}). Ouvrez MintVault pour votre facture.',
      'c_title': 'Plus que {days} jours • {product}',
      'c_body': 'La garantie de {product} expire le {date}. Ouvrez MintVault pour voir les détails.',
      'test_title': 'Alertes MintVault activées',
      'test_body': 'Vous recevrez des rappels 1 mois, 1 semaine et 1 jour avant chaque expiration.',
    },
    'bn': {
      'm_title': '১ মাস বাকি • {product}',
      'm_body': 'আপনার {product} ওয়ারেন্টি {date} তারিখে শেষ হবে। MintVault-এ রসিদ ও সিরিয়াল নম্বর দেখুন।',
      'w_title': '১ সপ্তাহ বাকি • {product}',
      'w_body': 'মাত্র ৭ দিন বাকি! {product} ওয়ারেন্টি {date} তারিখে শেষ হবে। ক্লেইমের প্রয়োজন হলে এখনই পরীক্ষা করুন।',
      'd_title': 'আগামীকাল শেষ হচ্ছে • {product}',
      'd_body': 'শেষ রিমাইন্ডার! আপনার {product} ওয়ারেন্টি আগামীকাল ({date}) শেষ হবে। রসিদ দেখতে MintVault খুলুন।',
      'c_title': '{days} দিন বাকি • {product}',
      'c_body': 'আপনার {product} ওয়ারেন্টি {date} তারিখে শেষ হবে। বিস্তারিত দেখতে MintVault খুলুন।',
      'test_title': 'MintVault অ্যালার্ট সক্রিয়',
      'test_body': 'প্রতিটি ওয়ারেন্টি শেষ হওয়ার ১ মাস, ১ সপ্তাহ ও ১ দিন আগে আপনি নোটিফিকেশন পাবেন।',
    },
    'pt': {
      'm_title': 'Falta 1 mês • {product}',
      'm_body': 'A garantia de {product} expira em {date}. Verifique a fatura e o número de série no MintVault.',
      'w_title': 'Falta 1 semana • {product}',
      'w_body': 'Faltam apenas 7 dias! A garantia de {product} expira em {date}. Verifique o equipamento agora.',
      'd_title': 'Expira amanhã • {product}',
      'd_body': 'Último aviso! A garantia de {product} termina amanhã ({date}). Abra o MintVault para ver a fatura.',
      'c_title': 'Faltam {days} dias • {product}',
      'c_body': 'A garantia de {product} expira em {date}. Abra o MintVault para rever os detalhes.',
      'test_title': 'Alertas MintVault ativos',
      'test_body': 'Receberá lembretes 1 mês, 1 semana e 1 dia antes do fim de cada garantia.',
    },
    'ru': {
      'm_title': 'Остался 1 месяц • {product}',
      'm_body': 'Гарантия на {product} истекает {date}. Проверьте чек и серийный номер в MintVault.',
      'w_title': 'Осталась 1 неделя • {product}',
      'w_body': 'Осталось всего 7 дней! Гарантия на {product} истекает {date}. Проверьте устройство заранее.',
      'd_title': 'Истекает завтра • {product}',
      'd_body': 'Последнее напоминание! Гарантия на {product} заканчивается завтра ({date}). Откройте чек в MintVault.',
      'c_title': 'Осталось {days} дн. • {product}',
      'c_body': 'Гарантия на {product} истекает {date}. Откройте MintVault для просмотра деталей.',
      'test_title': 'Уведомления MintVault включены',
      'test_body': 'Вы будете получать напоминания за 1 месяц, 1 неделю и 1 день до конца гарантии.',
    },
    'ur': {
      'm_title': '1 ماہ باقی • {product}',
      'm_body': 'آپ کی {product} وارنٹی {date} کو ختم ہو جائے گی۔ MintVault میں رسید اور سیریل نمبر چیک کریں۔',
      'w_title': '1 ہفتہ باقی • {product}',
      'w_body': 'صرف 7 دن باقی ہیں! {product} کی وارنٹی {date} کو ختم ہو رہی ہے۔ کلیم کے لیے ابھی چیک کریں۔',
      'd_title': 'کل ختم ہو رہی ہے • {product}',
      'd_body': 'آخری یاد دہانی! آپ کی {product} وارنٹی کل ({date}) ختم ہو جائے گی۔ رسید کے لیے MintVault کھولیں۔',
      'c_title': '{days} دن باقی • {product}',
      'c_body': 'آپ کی {product} وارنٹی {date} کو ختم ہو گی۔ تفصیلات کے لیے MintVault کھولیں۔',
      'test_title': 'MintVault الرٹس فعال ہیں',
      'test_body': 'آپ کو ہر وارنٹی ختم ہونے سے 1 ماہ، 1 ہفتہ اور 1 دن پہلے نوٹیفکیشن ملے گا۔',
    },
    'id': {
      'm_title': 'Sisa 1 Bulan • {product}',
      'm_body': 'Garansi {product} berakhir pada {date}. Cek struk dan nomor seri Anda di MintVault.',
      'w_title': 'Sisa 1 Minggu • {product}',
      'w_body': 'Tinggal 7 hari lagi! Garansi {product} berakhir pada {date}. Periksa perangkat Anda sekarang.',
      'd_title': 'Berakhir Besok • {product}',
      'd_body': 'Pengingat terakhir! Garansi {product} berakhir besok ({date}). Buka MintVault untuk melihat struk.',
      'c_title': 'Sisa {days} Hari • {product}',
      'c_body': 'Garansi {product} berakhir pada {date}. Buka MintVault untuk melihat detail garansi.',
      'test_title': 'Notifikasi MintVault Aktif',
      'test_body': 'Anda akan menerima pengingat 1 bulan, 1 minggu, dan 1 hari sebelum garansi habis.',
    },
    'de': {
      'm_title': 'Noch 1 Monat • {product}',
      'm_body': 'Deine Garantie für {product} läuft am {date} ab. Prüfe Beleg und Seriennummer in MintVault.',
      'w_title': 'Noch 1 Woche • {product}',
      'w_body': 'Nur noch 7 Tage! Die Garantie für {product} endet am {date}. Prüfe dein Gerät rechtzeitig.',
      'd_title': 'Läuft morgen ab • {product}',
      'd_body': 'Letzte Erinnerung! Deine Garantie für {product} endet morgen ({date}). Öffne MintVault für den Beleg.',
      'c_title': 'Noch {days} Tage • {product}',
      'c_body': 'Deine Garantie für {product} läuft am {date} ab. Details findest du in MintVault.',
      'test_title': 'MintVault-Alarme aktiv',
      'test_body': 'Du erhältst Erinnerungen 1 Monat, 1 Woche und 1 Tag vor jedem Garantieablauf.',
    },
    'ja': {
      'm_title': '残り1ヶ月 • {product}',
      'm_body': '{product}の保証期限は{date}です。MintVaultでレシートとシリアル番号を確認しましょう。',
      'w_title': '残り1週間 • {product}',
      'w_body': 'あと7日！{product}の保証は{date}に終了します。修理や交換が必要か今のうちに確認してください。',
      'd_title': '明日期限切れ • {product}',
      'd_body': '最終リマインダー！{product}の保証は明日（{date}）で終了します。MintVaultで領収書を確認できます。',
      'c_title': '残り{days}日 • {product}',
      'c_body': '{product}の保証期限は{date}です。詳細はMintVaultでご確認ください。',
      'test_title': 'MintVault 通知が有効です',
      'test_body': '各保証期限の1ヶ月前・1週間前・1日前にリマインダーが届きます。',
    },
  };

  static NotificationCopy forWarranty({
    required String languageCode,
    required int daysBefore,
    required String productName,
    required String expiryDateFormatted,
  }) {
    final map = _strings[languageCode] ?? _strings['en']!;
    final prefix = switch (daysBefore) {
      30 => 'm',
      7 => 'w',
      1 => 'd',
      _ => 'c',
    };

    String fill(String template) {
      return template
          .replaceAll('{product}', productName)
          .replaceAll('{date}', expiryDateFormatted)
          .replaceAll('{days}', '$daysBefore');
    }

    return NotificationCopy(
      title: fill(map['${prefix}_title'] ?? _strings['en']!['${prefix}_title']!),
      body: fill(map['${prefix}_body'] ?? _strings['en']!['${prefix}_body']!),
    );
  }

  static NotificationCopy testAlert(String languageCode) {
    final map = _strings[languageCode] ?? _strings['en']!;
    return NotificationCopy(
      title: map['test_title'] ?? _strings['en']!['test_title']!,
      body: map['test_body'] ?? _strings['en']!['test_body']!,
    );
  }
}