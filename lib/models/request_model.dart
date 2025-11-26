class RequestItemModel {
  final String productId;
  final String productName;
  final int quantity; // Quantité demandée originale
  final String? unit;
  final bool isAvailable;
  final int? approvedQuantity; // Quantité validée par l'admin (null si pas encore traité)
  final bool isApproved; // true = validé, false = refusé

  RequestItemModel({
    required this.productId,
    required this.productName,
    required this.quantity,
    this.unit,
    this.isAvailable = true,
    this.approvedQuantity,
    this.isApproved = true,
  });

  // Quantité effectivement validée (0 si refusé)
  int get finalQuantity => isApproved ? (approvedQuantity ?? quantity) : 0;

  // Vérifie si la quantité a été modifiée
  bool get wasModified => approvedQuantity != null && approvedQuantity != quantity;

  // Vérifie si l'article a été refusé
  bool get wasRejected => !isApproved;

  factory RequestItemModel.fromJson(Map<String, dynamic> json) {
    return RequestItemModel(
      productId: json['product_id'] as String,
      productName: json['product_name'] as String,
      quantity: json['quantity'] as int,
      unit: json['unit'] as String?,
      isAvailable: json['is_available'] as bool? ?? true,
      approvedQuantity: json['approved_quantity'] as int?,
      isApproved: json['is_approved'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'product_name': productName,
      'quantity': quantity,
      'unit': unit,
      'is_available': isAvailable,
      'approved_quantity': approvedQuantity,
      'is_approved': isApproved,
    };
  }

  RequestItemModel copyWith({
    String? productId,
    String? productName,
    int? quantity,
    String? unit,
    bool? isAvailable,
    int? approvedQuantity,
    bool? isApproved,
  }) {
    return RequestItemModel(
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      isAvailable: isAvailable ?? this.isAvailable,
      approvedQuantity: approvedQuantity ?? this.approvedQuantity,
      isApproved: isApproved ?? this.isApproved,
    );
  }
}

class RequestModel {
  final String id;
  final String userId;
  final String userName;
  final String? department;
  final List<RequestItemModel> items;
  final String status; // 'pending', 'approved', 'rejected', 'partial'
  final String? note;
  final String? adminNote;
  final DateTime createdAt;
  final DateTime? processedAt;

  RequestModel({
    required this.id,
    required this.userId,
    required this.userName,
    this.department,
    required this.items,
    required this.status,
    this.note,
    this.adminNote,
    required this.createdAt,
    this.processedAt,
  });

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';
  bool get isPartial => status == 'partial';

  bool get hasUnavailableItems => items.any((item) => !item.isAvailable);

  // Total demandé
  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);

  // Total validé
  int get totalApprovedItems => items.fold(0, (sum, item) => sum + item.finalQuantity);

  // Nombre d'articles validés
  int get approvedItemsCount => items.where((item) => item.isApproved).length;

  // Nombre d'articles refusés
  int get rejectedItemsCount => items.where((item) => !item.isApproved).length;

  // Vérifie si des modifications ont été faites
  bool get hasModifications => items.any((item) => item.wasModified || item.wasRejected);

  factory RequestModel.fromJson(Map<String, dynamic> json) {
    return RequestModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      userName: json['user_name'] as String,
      department: json['department'] as String?,
      items: (json['items'] as List)
          .map((item) => RequestItemModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      status: json['status'] as String,
      note: json['note'] as String?,
      adminNote: json['admin_note'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      processedAt: json['processed_at'] != null
          ? DateTime.parse(json['processed_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'user_name': userName,
      'department': department,
      'items': items.map((item) => item.toJson()).toList(),
      'status': status,
      'note': note,
      'admin_note': adminNote,
      'created_at': createdAt.toIso8601String(),
      'processed_at': processedAt?.toIso8601String(),
    };
  }

  RequestModel copyWith({
    String? id,
    String? userId,
    String? userName,
    String? department,
    List<RequestItemModel>? items,
    String? status,
    String? note,
    String? adminNote,
    DateTime? createdAt,
    DateTime? processedAt,
  }) {
    return RequestModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      department: department ?? this.department,
      items: items ?? this.items,
      status: status ?? this.status,
      note: note ?? this.note,
      adminNote: adminNote ?? this.adminNote,
      createdAt: createdAt ?? this.createdAt,
      processedAt: processedAt ?? this.processedAt,
    );
  }
}