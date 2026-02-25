class BusinessModel {
  final String id;
  final String userId;
  final String name;
  final String type; // 'toko', 'cafe', 'jasa', 'laundry', 'lainnya'
  final String? logoUrl;
  final String? address;
  final String? phone;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool synced;

  BusinessModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.type,
    this.logoUrl,
    this.address,
    this.phone,
    required this.createdAt,
    required this.updatedAt,
    this.synced = false,
  });

  factory BusinessModel.fromJson(Map<String, dynamic> json) {
    return BusinessModel(
      id: json['id'],
      userId: json['user_id'],
      name: json['name'],
      type: json['type'],
      logoUrl: json['logo_url'],
      address: json['address'],
      phone: json['phone'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      synced: json['synced'] == 1 || json['synced'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'type': type,
      'logo_url': logoUrl,
      'address': address,
      'phone': phone,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'synced': synced ? 1 : 0,
    };
  }

  BusinessModel copyWith({
    String? id,
    String? userId,
    String? name,
    String? type,
    String? logoUrl,
    String? address,
    String? phone,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BusinessModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      type: type ?? this.type,
      logoUrl: logoUrl ?? this.logoUrl,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
