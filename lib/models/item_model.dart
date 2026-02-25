class ItemModel {
  final String id;
  final String storeId;
  final String? categoryId;
  final String name;
  final String? description;
  final double price;
  final double? costPrice;
  final int? stock;
  final int? minStock;
  final String? barcode;
  final String? sku;
  final String? imageUrl;
  final bool isActive;
  final bool trackStock;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool synced;

  // For display purposes
  final String? categoryName;

  ItemModel({
    required this.id,
    required this.storeId,
    this.categoryId,
    required this.name,
    this.description,
    required this.price,
    this.costPrice,
    this.stock,
    this.minStock,
    this.barcode,
    this.sku,
    this.imageUrl,
    this.isActive = true,
    this.trackStock = false,
    required this.createdAt,
    required this.updatedAt,
    this.synced = false,
    this.categoryName,
  });

  factory ItemModel.fromJson(Map<String, dynamic> json) {
    return ItemModel(
      id: json['id'],
      storeId: json['store_id'],
      categoryId: json['category_id'],
      name: json['name'],
      description: json['description'],
      price: (json['price'] is int)
          ? (json['price'] as int).toDouble()
          : json['price'],
      costPrice: json['cost_price'] != null
          ? (json['cost_price'] is int)
                ? (json['cost_price'] as int).toDouble()
                : json['cost_price']
          : null,
      stock: json['stock'],
      minStock: json['min_stock'],
      barcode: json['barcode'],
      sku: json['sku'],
      imageUrl: json['image_url'],
      isActive: json['is_active'] ?? true,
      trackStock: json['track_stock'] ?? false,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      synced: json['synced'] ?? false,
      categoryName: json['category_name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'store_id': storeId,
      'category_id': categoryId,
      'name': name,
      'description': description,
      'price': price,
      'cost_price': costPrice,
      'stock': stock,
      'min_stock': minStock,
      'barcode': barcode,
      'sku': sku,
      'image_url': imageUrl,
      'is_active': isActive,
      'track_stock': trackStock,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'synced': synced,
    };
  }

  ItemModel copyWith({
    String? id,
    String? storeId,
    String? categoryId,
    String? name,
    String? description,
    double? price,
    double? costPrice,
    int? stock,
    int? minStock,
    String? barcode,
    String? sku,
    String? imageUrl,
    bool? isActive,
    bool? trackStock,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? synced,
    String? categoryName,
  }) {
    return ItemModel(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      costPrice: costPrice ?? this.costPrice,
      stock: stock ?? this.stock,
      minStock: minStock ?? this.minStock,
      barcode: barcode ?? this.barcode,
      sku: sku ?? this.sku,
      imageUrl: imageUrl ?? this.imageUrl,
      isActive: isActive ?? this.isActive,
      trackStock: trackStock ?? this.trackStock,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      synced: synced ?? this.synced,
      categoryName: categoryName ?? this.categoryName,
    );
  }

  bool get isLowStock =>
      trackStock && stock != null && minStock != null && stock! <= minStock!;
}
