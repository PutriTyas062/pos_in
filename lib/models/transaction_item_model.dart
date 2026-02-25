class TransactionItemModel {
  final String id;
  final String transactionId;
  final String? itemId;
  final String itemName;
  final int quantity;
  final double price;
  final double subtotal;
  final String? notes;
  final DateTime createdAt;

  TransactionItemModel({
    required this.id,
    required this.transactionId,
    this.itemId,
    required this.itemName,
    required this.quantity,
    required this.price,
    required this.subtotal,
    this.notes,
    required this.createdAt,
  });

  factory TransactionItemModel.fromJson(Map<String, dynamic> json) {
    return TransactionItemModel(
      id: json['id'],
      transactionId: json['transaction_id'],
      itemId: json['item_id'],
      itemName: json['item_name'],
      quantity: json['quantity'],
      price: _parseDouble(json['price']),
      subtotal: _parseDouble(json['subtotal']),
      notes: json['notes'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value.toDouble();
    if (value is double) return value;
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'transaction_id': transactionId,
      'item_id': itemId,
      'item_name': itemName,
      'quantity': quantity,
      'price': price,
      'subtotal': subtotal,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  TransactionItemModel copyWith({
    String? id,
    String? transactionId,
    String? itemId,
    String? itemName,
    int? quantity,
    double? price,
    double? subtotal,
    String? notes,
    DateTime? createdAt,
  }) {
    return TransactionItemModel(
      id: id ?? this.id,
      transactionId: transactionId ?? this.transactionId,
      itemId: itemId ?? this.itemId,
      itemName: itemName ?? this.itemName,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      subtotal: subtotal ?? this.subtotal,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
