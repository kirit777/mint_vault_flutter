import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/alert_model.dart';
import '../models/app_settings_model.dart';
import '../models/expense_model.dart';
import '../models/warranty_model.dart';
import 'receipt_storage_service.dart';

class BackupRestoreResult {
  final List<ExpenseModel> expenses;
  final List<WarrantyModel> warranties;
  final List<AlertModel> alerts;
  final AppSettingsModel? settings;
  final String fileName;

  const BackupRestoreResult({
    required this.expenses,
    required this.warranties,
    required this.alerts,
    required this.settings,
    required this.fileName,
  });
}

class BackupService {
  BackupService._();
  static final BackupService instance = BackupService._();

  Future<Directory> getLocalBackupsDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'mintvault_backups'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Creates an offline JSON backup file (including receipt photos) locally.
  Future<File> createLocalBackup({
    required List<ExpenseModel> expenses,
    required List<WarrantyModel> warranties,
    required List<AlertModel> alerts,
    required AppSettingsModel settings,
  }) async {
    final allReceiptPaths = <String?>[
      ...expenses.map((e) => e.receiptPath),
      ...warranties.map((w) => w.receiptPath),
    ];
    final receiptsBase64 =
        await ReceiptStorageService.instance.encodeReceiptsForBackup(allReceiptPaths);

    final payload = {
      'app': 'MintVault',
      'schemaVersion': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'settings': settings.toJson(),
      'expenses': expenses.map((e) {
        final map = e.toMap();
        if (e.receiptPath != null) {
          map['receipt_filename'] = p.basename(e.receiptPath!);
        }
        return map;
      }).toList(),
      'warranties': warranties.map((w) {
        final map = w.toMap();
        if (w.receiptPath != null) {
          map['receipt_filename'] = p.basename(w.receiptPath!);
        }
        return map;
      }).toList(),
      'alerts': alerts.map((a) => a.toMap()).toList(),
      'receiptsBase64': receiptsBase64,
    };

    final dir = await getLocalBackupsDir();
    final stamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final file = File(p.join(dir.path, 'mintvault_backup_$stamp.json'));
    const encoder = JsonEncoder.withIndent('  ');
    await file.writeAsString(encoder.convert(payload), flush: true);
    return file;
  }

  /// Lists previously saved local backups inside app storage (newest first).
  Future<List<File>> listLocalBackups() async {
    final dir = await getLocalBackupsDir();
    final entities = await dir.list().toList();
    final files = entities
        .whereType<File>()
        .where((f) => f.path.endsWith('.json'))
        .toList();
    files.sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
    return files;
  }

  /// Shares/exports backup file to user's Files/Downloads via native sheet (offline).
  Future<void> shareBackupFile(File file) async {
    await Share.shareXFiles(
      [XFile(file.path)],
      subject: 'MintVault Local Backup',
      text: 'Offline backup archive from MintVault.',
    );
  }

  /// Opens local file picker for user to select any saved `.json` backup.
  Future<File?> pickBackupFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    final pickedPath = result?.files.single.path;
    if (pickedPath == null) return null;
    return File(pickedPath);
  }

  /// Parses a local backup `.json` file and restores embedded receipt images.
  Future<BackupRestoreResult> parseBackupFile(
    File file, {
    String? preservePin,
  }) async {
    final raw = await file.readAsString();
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic> || decoded['app'] != 'MintVault') {
      throw const FormatException('Invalid MintVault backup file.');
    }

    final restoredReceipts = await ReceiptStorageService.instance
        .restoreReceiptsFromBackup(decoded['receiptsBase64'] as Map<String, dynamic>?);

    final rawExpenses = (decoded['expenses'] as List?) ?? [];
    final expenses = rawExpenses.map((item) {
      final map = Map<String, dynamic>.from(item as Map);
      final fileName = map['receipt_filename'] as String?;
      if (fileName != null && restoredReceipts.containsKey(fileName)) {
        map['receipt_path'] = restoredReceipts[fileName];
      }
      return ExpenseModel.fromMap(map);
    }).toList();

    final rawWarranties = (decoded['warranties'] as List?) ?? [];
    final warranties = rawWarranties.map((item) {
      final map = Map<String, dynamic>.from(item as Map);
      final fileName = map['receipt_filename'] as String?;
      if (fileName != null && restoredReceipts.containsKey(fileName)) {
        map['receipt_path'] = restoredReceipts[fileName];
      }
      return WarrantyModel.fromMap(map);
    }).toList();

    final rawAlerts = (decoded['alerts'] as List?) ?? [];
    final alerts = rawAlerts
        .map((item) => AlertModel.fromMap(Map<String, dynamic>.from(item as Map)))
        .toList();

    AppSettingsModel? settings;
    if (decoded['settings'] is Map<String, dynamic>) {
      settings = AppSettingsModel.fromJson(
        decoded['settings'] as Map<String, dynamic>,
        existingPin: preservePin,
      );
    }

    return BackupRestoreResult(
      expenses: expenses,
      warranties: warranties,
      alerts: alerts,
      settings: settings,
      fileName: p.basename(file.path),
    );
  }
}