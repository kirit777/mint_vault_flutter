import 'dart:io';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/expense_model.dart';
import '../models/warranty_model.dart';

class ExportService {
  ExportService._();
  static final ExportService instance = ExportService._();

  String _escape(String? value) {
    final v = (value ?? '').replaceAll('"', '""');
    return '"$v"';
  }

  /// Generates an offline CSV report of expenses and shares/saves it locally.
  Future<File> exportExpensesCsv({
    required List<ExpenseModel> expenses,
    required String rangeLabel,
  }) async {
    final buffer = StringBuffer();
    buffer.writeln('Date,Title,Category,Payment Method,Amount,Currency,Notes');

    for (final e in expenses) {
      buffer.writeln([
        _escape(DateFormat('yyyy-MM-dd').format(e.date)),
        _escape(e.title),
        _escape(e.category),
        _escape(e.paymentMethod),
        e.amount.toStringAsFixed(2),
        _escape(e.currencyCode),
        _escape(e.notes),
      ].join(','));
    }

    final dir = await getApplicationDocumentsDirectory();
    final safeRange = rangeLabel.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
    final stamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    final file = File(p.join(dir.path, 'mintvault_${safeRange}_$stamp.csv'));
    await file.writeAsString(buffer.toString(), flush: true);

    await Share.shareXFiles(
      [XFile(file.path)],
      subject: 'MintVault Expense Report ($rangeLabel)',
    );
    return file;
  }

  /// Generates an offline CSV export of all warranties.
  Future<File> exportWarrantiesCsv(List<WarrantyModel> warranties) async {
    final buffer = StringBuffer();
    buffer.writeln(
      'Product,Brand/Store,Price,Currency,Coverage,Purchase Date,Expiry Date,Days Left,Serial Number,Notes',
    );

    for (final w in warranties) {
      buffer.writeln([
        _escape(w.productName),
        _escape(w.brandOrStore),
        w.purchasePrice.toStringAsFixed(2),
        _escape(w.currencyCode),
        _escape(w.coverageType),
        _escape(DateFormat('yyyy-MM-dd').format(w.purchaseDate)),
        _escape(DateFormat('yyyy-MM-dd').format(w.expiryDate)),
        w.daysRemaining.toString(),
        _escape(w.serialNumber),
        _escape(w.notes),
      ].join(','));
    }

    final dir = await getApplicationDocumentsDirectory();
    final stamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    final file = File(p.join(dir.path, 'mintvault_warranties_$stamp.csv'));
    await file.writeAsString(buffer.toString(), flush: true);

    await Share.shareXFiles(
      [XFile(file.path)],
      subject: 'MintVault Warranty Vault Export',
    );
    return file;
  }
}