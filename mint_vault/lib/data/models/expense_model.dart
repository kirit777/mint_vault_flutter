class ExpenseModel {
  final String id;
  final String title;
  final double amount;
  final String currencyCode;
  final String category;
  final String paymentMethod;
  final DateTime date;
  final String? notes;
  final String? receiptPath;
  final String? linkedWarrantyId;
  final DateTime createdAt;

  const ExpenseModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.currencyCode,
    required this.category,
    required this.paymentMethod,
    required this.date,
    this.notes,
    this.receiptPath,
    this.linkedWarrantyId,
    required this.createdAt,
  });

  ExpenseModel copyWith({
    String? id,
    String? title,
    double? amount,
    String? currencyCode,
    String? category,
    String? paymentMethod,
    DateTime? date,
    String? notes,
    String? receiptPath,
    String? linkedWarrantyId,
    DateTime? createdAt,
  }) {
    return ExpenseModel(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      currencyCode: currencyCode ?? this.currencyCode,
      category: category ?? this.category,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      date: date ?? this.date,
      notes: notes ?? this.notes,
      receiptPath: receiptPath ?? this.receiptPath,
      linkedWarrantyId: linkedWarrantyId ?? this.linkedWarrantyId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'currency_code': currencyCode,
      'category': category,
      'payment_method': paymentMethod,
      'date': date.toIso8601String(),
      'notes': notes,
      'receipt_path': receiptPath,
      'linked_warranty_id': linkedWarrantyId,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory ExpenseModel.fromMap(Map<String, dynamic> map) {
    return ExpenseModel(
      id: map['id'] as String,
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      currencyCode: (map['currency_code'] as String?) ?? 'USD',
      category: (map['category'] as String?) ?? 'Other',
      paymentMethod: (map['payment_method'] as String?) ?? 'Card',
      date: DateTime.parse(map['date'] as String),
      notes: map['notes'] as String?,
      receiptPath: map['receipt_path'] as String?,
      linkedWarrantyId: map['linked_warranty_id'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}