class CurrencyInfo {
  final String code;
  final String symbol;
  final String name;
  final String flag;

  const CurrencyInfo({
    required this.code,
    required this.symbol,
    required this.name,
    required this.flag,
  });
}

class CurrencyData {
  CurrencyData._();

  static const List<CurrencyInfo> supported = [
    CurrencyInfo(code: 'USD', symbol: '\$', name: 'US Dollar', flag: '🇺🇸'),
    CurrencyInfo(code: 'INR', symbol: '₹', name: 'Indian Rupee', flag: '🇮🇳'),
    CurrencyInfo(code: 'EUR', symbol: '€', name: 'Euro', flag: '🇪🇺'),
    CurrencyInfo(code: 'GBP', symbol: '£', name: 'British Pound', flag: '🇬🇧'),
    CurrencyInfo(code: 'AED', symbol: 'د.إ', name: 'UAE Dirham', flag: '🇦🇪'),
    CurrencyInfo(code: 'SAR', symbol: '﷼', name: 'Saudi Riyal', flag: '🇸🇦'),
    CurrencyInfo(code: 'CAD', symbol: 'C\$', name: 'Canadian Dollar', flag: '🇨🇦'),
    CurrencyInfo(code: 'AUD', symbol: 'A\$', name: 'Australian Dollar', flag: '🇦🇺'),
    CurrencyInfo(code: 'JPY', symbol: '¥', name: 'Japanese Yen', flag: '🇯🇵'),
    CurrencyInfo(code: 'CNY', symbol: '¥', name: 'Chinese Yuan', flag: '🇨🇳'),
    CurrencyInfo(code: 'SGD', symbol: 'S\$', name: 'Singapore Dollar', flag: '🇸🇬'),
    CurrencyInfo(code: 'CHF', symbol: 'CHF', name: 'Swiss Franc', flag: '🇨🇭'),
    CurrencyInfo(code: 'KRW', symbol: '₩', name: 'South Korean Won', flag: '🇰🇷'),
    CurrencyInfo(code: 'BRL', symbol: 'R\$', name: 'Brazilian Real', flag: '🇧🇷'),
    CurrencyInfo(code: 'MXN', symbol: 'MX\$', name: 'Mexican Peso', flag: '🇲🇽'),
    CurrencyInfo(code: 'RUB', symbol: '₽', name: 'Russian Ruble', flag: '🇷🇺'),
    CurrencyInfo(code: 'PKR', symbol: '₨', name: 'Pakistani Rupee', flag: '🇵🇰'),
    CurrencyInfo(code: 'BDT', symbol: '৳', name: 'Bangladeshi Taka', flag: '🇧🇩'),
    CurrencyInfo(code: 'IDR', symbol: 'Rp', name: 'Indonesian Rupiah', flag: '🇮🇩'),
    CurrencyInfo(code: 'MYR', symbol: 'RM', name: 'Malaysian Ringgit', flag: '🇲🇾'),
    CurrencyInfo(code: 'THB', symbol: '฿', name: 'Thai Baht', flag: '🇹🇭'),
    CurrencyInfo(code: 'PHP', symbol: '₱', name: 'Philippine Peso', flag: '🇵🇭'),
    CurrencyInfo(code: 'VND', symbol: '₫', name: 'Vietnamese Dong', flag: '🇻🇳'),
    CurrencyInfo(code: 'TRY', symbol: '₺', name: 'Turkish Lira', flag: '🇹🇷'),
    CurrencyInfo(code: 'ZAR', symbol: 'R', name: 'South African Rand', flag: '🇿🇦'),
    CurrencyInfo(code: 'NGN', symbol: '₦', name: 'Nigerian Naira', flag: '🇳🇬'),
    CurrencyInfo(code: 'EGP', symbol: 'E£', name: 'Egyptian Pound', flag: '🇪🇬'),
    CurrencyInfo(code: 'NZD', symbol: 'NZ\$', name: 'New Zealand Dollar', flag: '🇳🇿'),
    CurrencyInfo(code: 'HKD', symbol: 'HK\$', name: 'Hong Kong Dollar', flag: '🇭🇰'),
    CurrencyInfo(code: 'TWD', symbol: 'NT\$', name: 'Taiwan Dollar', flag: '🇹🇼'),
    CurrencyInfo(code: 'SEK', symbol: 'kr', name: 'Swedish Krona', flag: '🇸🇪'),
    CurrencyInfo(code: 'NOK', symbol: 'kr', name: 'Norwegian Krone', flag: '🇳🇴'),
    CurrencyInfo(code: 'PLN', symbol: 'zł', name: 'Polish Zloty', flag: '🇵🇱'),
    CurrencyInfo(code: 'QAR', symbol: 'QR', name: 'Qatari Riyal', flag: '🇶🇦'),
    CurrencyInfo(code: 'KWD', symbol: 'KD', name: 'Kuwaiti Dinar', flag: '🇰🇼'),
    CurrencyInfo(code: 'LKR', symbol: 'Rs', name: 'Sri Lankan Rupee', flag: '🇱🇰'),
    CurrencyInfo(code: 'NPR', symbol: 'Rs', name: 'Nepalese Rupee', flag: '🇳🇵'),
  ];

  static CurrencyInfo byCode(String code) {
    return supported.firstWhere(
      (c) => c.code == code,
      orElse: () => supported.first,
    );
  }
}