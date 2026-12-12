import 'package:intl/intl.dart';
import '../constants/currency_data.dart';

class AppFormatters {
  AppFormatters._();

  static String money(double amount, String currencyCode, {int? decimals}) {
    final info = CurrencyData.byCode(currencyCode);
    final digits = decimals ?? (currencyCode == 'JPY' ? 0 : 2);
    final formatter = NumberFormat.currency(
      symbol: info.symbol,
      decimalDigits: digits,
    );
    return formatter.format(amount);
  }

  static String compactMoney(double amount, String currencyCode) {
    final info = CurrencyData.byCode(currencyCode);
    if (amount >= 1000000) {
      return '${info.symbol}${(amount / 1000000).toStringAsFixed(1)}M';
    }
    if (amount >= 1000) {
      return '${info.symbol}${(amount / 1000).toStringAsFixed(1)}k';
    }
    return money(amount, currencyCode, decimals: amount == amount.roundToDouble() ? 0 : 2);
  }

  static String shortDate(DateTime date) => DateFormat('MMM d, yyyy').format(date);

  static String dayMonth(DateTime date) => DateFormat('MMM d').format(date);

  static String monthYear(DateTime date) => DateFormat('MMMM yyyy').format(date);

  static String relativeDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = today.difference(target).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    if (diff > 1 && diff < 7) return '$diff days ago';
    return shortDate(date);
  }
}