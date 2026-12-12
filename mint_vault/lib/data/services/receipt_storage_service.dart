import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

typedef ReceiptMap = Map<String, String>;

class ReceiptStorageService {
  ReceiptStorageService._();
  static final ReceiptStorageService instance = ReceiptStorageService._();

  Future<Directory> _receiptsDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'mintvault_receipts'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<String> saveReceiptImage(String sourcePath) async {
    final dir = await _receiptsDir();
    final ext = p.extension(sourcePath).isEmpty ? '.jpg' : p.extension(sourcePath);
    final fileName = 'receipt_${const Uuid().v4()}$ext';
    final destPath = p.join(dir.path, fileName);
    await File(sourcePath).copy(destPath);
    return destPath;
  }

  Future<ReceiptMap> encodeReceiptsForBackup(Iterable<String?> paths) async {
    final ReceiptMap encoded = {};
    for (final path in paths) {
      if (path == null || path.isEmpty) continue;
      final file = File(path);
      if (await file.exists()) {
        final name = p.basename(path);
        final bytes = await file.readAsBytes();
        encoded[name] = base64Encode(bytes);
      }
    }
    return encoded;
  }

  Future<ReceiptMap> restoreReceiptsFromBackup(
    Map<String, dynamic>? encodedMap,
  ) async {
    final ReceiptMap restoredPaths = {};
    if (encodedMap == null) return restoredPaths;
    final dir = await _receiptsDir();
    for (final entry in encodedMap.entries) {
      if (entry.value is! String) continue;
      final bytes = base64Decode(entry.value as String);
      final dest = p.join(dir.path, entry.key);
      await File(dest).writeAsBytes(bytes, flush: true);
      restoredPaths[entry.key] = dest;
    }
    return restoredPaths;
  }

  Future<void> clearAllReceipts() async {
    final dir = await _receiptsDir();
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  }
}
