import 'dart:convert';

enum WarrantyStatus { active, expiringSoon, expired }

class WarrantyModel {
  final String id;
  final String productName;
  final String brandOrStore;
  final double purchasePrice;
  final String currencyCode;
  final String coverageType;
  final int durationMonths;
  final DateTime purchaseDate;
  final DateTime expiryDate;
  final String? serialNumber;
  final String? notes;
  final String? receiptPath;
  final String? linkedExpenseId;
  final List<int> reminderDays;
  final DateTime createdAt;

  const WarrantyModel({
    required this.id,
    required this.productName,
    required this.brandOrStore,
    required this.purchasePrice,
    required this.currencyCode,
    required this.coverageType,
    required this.durationMonths,
    required this.purchaseDate,
    required this.expiryDate,
    this.serialNumber,
    this.notes,
    this.receiptPath,
    this.linkedExpenseId,
    this.reminderDays = const [30, 7, 1],
    required this.createdAt,
  });

  int get daysRemaining {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final exp = DateTime(expiryDate.year, expiryDate.month, expiryDate.day);
    return exp.difference(today).inDays;
  }

  WarrantyStatus get status {
    final left = daysRemaining;
    if (left < 0) return WarrantyStatus.expired;
    if (left <= 30) return WarrantyStatus.expiringSoon;
    return WarrantyStatus.active;
  }

  /// Returns 0.0 (expired) -> 1.0 (brand new) remaining coverage ratio.
  double get remainingRatio {
    final totalDays = expiryDate.difference(purchaseDate).inDays;
    if (totalDays <= 0) return 0.0;
    final left = daysRemaining;
    if (left <= 0) return 0.0;
    return (left / totalDays).clamp(0.0, 1.0);
  }

  String get statusLabel {
    final left = daysRemaining;
    if (left < 0) return 'Expired';
    if (left == 0) return 'Expires today';
    if (left <= 30) return '$left days left';
    if (left >= 365) {
      final yrs = (left / 365).toStringAsFixed(1);
      return '${yrs}y left';
    }
    return 'Active';
  }

  WarrantyModel copyWith({
    String? id,
    String? productName,
    String? brandOrStore,
    double? purchasePrice,
    String? currencyCode,
    String? coverageType,
    int? durationMonths,
    DateTime? purchaseDate,
    DateTime? expiryDate,
    String? serialNumber,
    String? notes,
    String? receiptPath,
    String? linkedExpenseId,
    List<int>? reminderDays,
    DateTime? createdAt,
  }) {
    return WarrantyModel(
      id: id ?? this.id,
      productName: productName ?? this.productName,
      brandOrStore: brandOrStore ?? this.brandOrStore,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      currencyCode: currencyCode ?? this.currencyCode,
      coverageType: coverageType ?? this.coverageType,
      durationMonths: durationMonths ?? this.durationMonths,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      expiryDate: expiryDate ?? this.expiryDate,
      serialNumber: serialNumber ?? this.serialNumber,
      notes: notes ?? this.notes,
      receiptPath: receiptPath ?? this.receiptPath,
      linkedExpenseId: linkedExpenseId ?? this.linkedExpenseId,
      reminderDays: reminderDays ?? this.reminderDays,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'product_name': productName,
      'brand_or_store': brandOrStore,
      'purchase_price': purchasePrice,
      'currency_code': currencyCode,
      'coverage_type': coverageType,
      'duration_months': durationMonths,
      'purchase_date': purchaseDate.toIso8601String(),
      'expiry_date': expiryDate.toIso8601String(),
      'serial_number': serialNumber,
      'notes': notes,
      'receipt_path': receiptPath,
      'linked_expense_id': linkedExpenseId,
      'reminder_days': jsonEncode(reminderDays),
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory WarrantyModel.fromMap(Map<String, dynamic> map) {
    final rawReminders = map['reminder_days'];
    List<int> parsedReminders = [30, 7, 1];
    if (rawReminders is String && rawReminders.isNotEmpty) {
      final decoded = jsonDecode(rawReminders);
      if (decoded is List) {
        parsedReminders = decoded.map((e) => (e as num).toInt()).toList();
      }
    } else if (rawReminders is List) {
      parsedReminders = rawReminders.map((e) => (e as num).toInt()).toList();
    }

    return WarrantyModel(
      id: map['id'] as String,
      productName: map['product_name'] as String,
      brandOrStore: (map['brand_or_store'] as String?) ?? '',
      purchasePrice: (map['purchase_price'] as num).toDouble(),
      currencyCode: (map['currency_code'] as String?) ?? 'USD',
      coverageType: (map['coverage_type'] as String?) ?? 'Manufacturer',
      durationMonths: (map['duration_months'] as num?)?.toInt() ?? 12,
      purchaseDate: DateTime.parse(map['purchase_date'] as String),
      expiryDate: DateTime.parse(map['expiry_date'] as String),
      serialNumber: map['serial_number'] as String?,
      notes: map['notes'] as String?,
      receiptPath: map['receipt_path'] as String?,
      linkedExpenseId: map['linked_expense_id'] as String?,
      reminderDays: parsedReminders,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}