class CustomerModel {
  final String id;
  final String storeId;
  final String name;
  final String? phone;
  final String? email;
  final String? address;
  final String? notes;
  final int totalTransactions;
  final double totalSpent;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool synced;

  CustomerModel({
    required this.id,
    required this.storeId,
    required this.name,
    this.phone,
    this.email,
    this.address,
    this.notes,
    this.totalTransactions = 0,
    this.totalSpent = 0,
    required this.createdAt,
    required this.updatedAt,
    this.synced = false,
  });

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    return CustomerModel(
      id: json['id'],
      storeId: json['store_id'],
      name: json['name'],
      phone: json['phone'],
      email: json['email'],
      address: json['address'],
      notes: json['notes'],
      totalTransactions: json['total_transactions'] ?? 0,
      totalSpent: json['total_spent'] != null
          ? (json['total_spent'] is int)
                ? (json['total_spent'] as int).toDouble()
                : json['total_spent']
          : 0,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      synced: json['synced'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'store_id': storeId,
      'name': name,
      'phone': phone,
      'email': email,
      'address': address,
      'notes': notes,
      'total_transactions': totalTransactions,
      'total_spent': totalSpent,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'synced': synced,
    };
  }

  CustomerModel copyWith({
    String? id,
    String? storeId,
    String? name,
    String? phone,
    String? email,
    String? address,
    String? notes,
    int? totalTransactions,
    double? totalSpent,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? synced,
  }) {
    return CustomerModel(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      notes: notes ?? this.notes,
      totalTransactions: totalTransactions ?? this.totalTransactions,
      totalSpent: totalSpent ?? this.totalSpent,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      synced: synced ?? this.synced,
    );
  }
}
