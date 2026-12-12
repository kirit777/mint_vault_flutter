class CurrencyInfo {
  final String code;
  final String symbol;
  final String name;
  final double defaultRateToUsd; // Units per 1 USD

  const CurrencyInfo({
    required this.code,
    required this.symbol,
    required this.name,
    required this.defaultRateToUsd,
  });
}

class CurrencyData {
  CurrencyData._();

  static const List<CurrencyInfo> supported = [
    CurrencyInfo(code: 'USD', symbol: '\$', name: 'US Dollar', defaultRateToUsd: 1.0),
    CurrencyInfo(code: 'INR', symbol: '₹', name: 'Indian Rupee', defaultRateToUsd: 84.5),
    CurrencyInfo(code: 'EUR', symbol: '€', name: 'Euro', defaultRateToUsd: 0.92),
    CurrencyInfo(code: 'GBP', symbol: '£', name: 'British Pound', defaultRateToUsd: 0.79),
    CurrencyInfo(code: 'AED', symbol: 'د.إ', name: 'UAE Dirham', defaultRateToUsd: 3.67),
    CurrencyInfo(code: 'CAD', symbol: 'C\$', name: 'Canadian Dollar', defaultRateToUsd: 1.40),
    CurrencyInfo(code: 'AUD', symbol: 'A\$', name: 'Australian Dollar', defaultRateToUsd: 1.54),
    CurrencyInfo(code: 'JPY', symbol: '¥', name: 'Japanese Yen', defaultRateToUsd: 152.0),
  ];

  static CurrencyInfo byCode(String code) {
    return supported.firstWhere(
      (c) => c.code == code,
      orElse: () => supported.first,
    );
  }

  static Map<String, double> defaultRatesMap() {
    return {for (final c in supported) c.code: c.defaultRateToUsd};
  }

  /// Offline cross-currency conversion using USD as pivot.
  static double convert({
    required double amount,
    required String fromCode,
    required String toCode,
    required Map<String, double> ratesToUsd,
  }) {
    if (fromCode == toCode) return amount;
    final fromRate = ratesToUsd[fromCode] ?? byCode(fromCode).defaultRateToUsd;
    final toRate = ratesToUsd[toCode] ?? byCode(toCode).defaultRateToUsd;
    if (fromRate <= 0) return amount;
    final inUsd = amount / fromRate;
    return inUsd * toRate;
  }
}