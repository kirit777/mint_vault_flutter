enum AlertType { warranty, budget, system }

class AlertModel {
  final String id;
  final String title;
  final String subtitle;
  final AlertType type;
  final String? referenceId;
  final bool isRead;
  final DateTime createdAt;

  const AlertModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.type,
    this.referenceId,
    this.isRead = false,
    required this.createdAt,
  });

  AlertModel copyWith({
    String? id,
    String? title,
    String? subtitle,
    AlertType? type,
    String? referenceId,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return AlertModel(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      type: type ?? this.type,
      referenceId: referenceId ?? this.referenceId,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'type': type.name,
      'reference_id': referenceId,
      'is_read': isRead ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory AlertModel.fromMap(Map<String, dynamic> map) {
    final typeStr = (map['type'] as String?) ?? 'system';
    final parsedType = AlertType.values.firstWhere(
      (e) => e.name == typeStr,
      orElse: () => AlertType.system,
    );
    return AlertModel(
      id: map['id'] as String,
      title: map['title'] as String,
      subtitle: map['subtitle'] as String,
      type: parsedType,
      referenceId: map['reference_id'] as String?,
      isRead: (map['is_read'] == 1 || map['is_read'] == true),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}