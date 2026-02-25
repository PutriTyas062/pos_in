class EmployeeModel {
  final String id;
  final String storeId;
  final String? userId;
  final String name;
  final String? email;
  final String? phone;
  final String role; // 'owner', 'admin', 'kasir'
  final String? pin;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool synced;

  EmployeeModel({
    required this.id,
    required this.storeId,
    this.userId,
    required this.name,
    this.email,
    this.phone,
    required this.role,
    this.pin,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
    this.synced = false,
  });

  factory EmployeeModel.fromJson(Map<String, dynamic> json) {
    return EmployeeModel(
      id: json['id'],
      storeId: json['store_id'],
      userId: json['user_id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      role: json['role'] ?? 'kasir',
      pin: json['pin'],
      isActive: json['is_active'] ?? true,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      synced: json['synced'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'store_id': storeId,
      'user_id': userId,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'pin': pin,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'synced': synced,
    };
  }

  EmployeeModel copyWith({
    String? id,
    String? storeId,
    String? userId,
    String? name,
    String? email,
    String? phone,
    String? role,
    String? pin,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? synced,
  }) {
    return EmployeeModel(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      pin: pin ?? this.pin,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      synced: synced ?? this.synced,
    );
  }

  bool get isOwner => role == 'owner';
  bool get isAdmin => role == 'admin' || role == 'owner';
  bool get isKasir => role == 'kasir';

  bool hasPermission(String permission) {
    switch (role) {
      case 'owner':
        return true;
      case 'admin':
        return [
          'manage_items',
          'manage_employees',
          'view_reports',
          'transactions',
        ].contains(permission);
      case 'kasir':
        return ['transactions', 'view_items'].contains(permission);
      default:
        return false;
    }
  }
}
