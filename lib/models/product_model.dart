class ProductModel {
  final String id;
  final String name;
  final String? description;
  final int currentQuantity;
  final int alertThreshold;
  final String? unit; // 'pièce', 'boîte', 'paquet'
  final DateTime createdAt;
  final DateTime updatedAt;

  ProductModel({
    required this.id,
    required this.name,
    this.description,
    required this.currentQuantity,
    required this.alertThreshold,
    this.unit,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isLowStock => currentQuantity <= alertThreshold;
  bool get isOutOfStock => currentQuantity == 0;

  double get stockPercentage {
    if (alertThreshold == 0) return 100.0;
    return (currentQuantity / (alertThreshold * 2)) * 100;
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      currentQuantity: json['current_quantity'] as int,
      alertThreshold: json['alert_threshold'] as int,
      unit: json['unit'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'current_quantity': currentQuantity,
      'alert_threshold': alertThreshold,
      'unit': unit,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  ProductModel copyWith({
    String? id,
    String? name,
    String? description,
    int? currentQuantity,
    int? alertThreshold,
    String? unit,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      currentQuantity: currentQuantity ?? this.currentQuantity,
      alertThreshold: alertThreshold ?? this.alertThreshold,
      unit: unit ?? this.unit,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
