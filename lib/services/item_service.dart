import 'package:uuid/uuid.dart';
import '../models/item_model.dart';
import '../models/category_model.dart';
import 'database_service.dart';
import 'sync_service.dart';

class ItemService {
  static final ItemService _instance = ItemService._internal();
  factory ItemService() => _instance;
  ItemService._internal();

  final DatabaseService _db = DatabaseService();
  final SyncService _sync = SyncService();
  final _uuid = const Uuid();

  // Categories
  Future<List<CategoryModel>> getCategories(String storeId) async {
    final results = await _db.query(
      'categories',
      where: 'store_id = ? AND is_active = 1',
      whereArgs: [storeId],
      orderBy: 'sort_order ASC, name ASC',
    );
    return results.map((e) => CategoryModel.fromJson(e)).toList();
  }

  Future<CategoryModel> createCategory({
    required String storeId,
    required String name,
    String? icon,
    String? color,
    int sortOrder = 0,
  }) async {
    final now = DateTime.now();
    final category = CategoryModel(
      id: _uuid.v4(),
      storeId: storeId,
      name: name,
      icon: icon,
      color: color,
      sortOrder: sortOrder,
      createdAt: now,
      updatedAt: now,
    );

    await _db.insert('categories', {...category.toJson(), 'synced': 0});
    await _db.addSyncLog('categories', category.id, 'insert');
    _sync.uploadRecord('categories', category.toJson());

    return category;
  }

  Future<void> updateCategory(CategoryModel category) async {
    final updated = category.copyWith(updatedAt: DateTime.now());
    await _db.update(
      'categories',
      {...updated.toJson(), 'synced': 0},
      where: 'id = ?',
      whereArgs: [category.id],
    );
    await _db.addSyncLog('categories', category.id, 'update');
    _sync.uploadRecord('categories', updated.toJson());
  }

  Future<void> deleteCategory(String id) async {
    await _db.update(
      'categories',
      {'is_active': 0, 'synced': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
    await _db.addSyncLog('categories', id, 'update');
  }

  // Items
  Future<List<ItemModel>> getItems(
    String storeId, {
    String? categoryId,
    String? searchQuery,
  }) async {
    String where = 'store_id = ? AND is_active = 1';
    List<dynamic> whereArgs = [storeId];

    if (categoryId != null) {
      where += ' AND category_id = ?';
      whereArgs.add(categoryId);
    }

    if (searchQuery != null && searchQuery.isNotEmpty) {
      where += ' AND (name LIKE ? OR barcode LIKE ? OR sku LIKE ?)';
      whereArgs.add('%$searchQuery%');
      whereArgs.add('%$searchQuery%');
      whereArgs.add('%$searchQuery%');
    }

    final results = await _db.query(
      'items',
      where: where,
      whereArgs: whereArgs,
      orderBy: 'name ASC',
    );

    // Get category names
    final items = <ItemModel>[];
    for (final item in results) {
      String? categoryName;
      if (item['category_id'] != null) {
        final categoryResults = await _db.query(
          'categories',
          where: 'id = ?',
          whereArgs: [item['category_id']],
        );
        if (categoryResults.isNotEmpty) {
          categoryName = categoryResults.first['name'];
        }
      }
      items.add(ItemModel.fromJson({...item, 'category_name': categoryName}));
    }

    return items;
  }

  Future<ItemModel?> getItemByBarcode(String storeId, String barcode) async {
    final results = await _db.query(
      'items',
      where: 'store_id = ? AND barcode = ? AND is_active = 1',
      whereArgs: [storeId, barcode],
    );
    if (results.isEmpty) return null;
    return ItemModel.fromJson(results.first);
  }

  Future<ItemModel> createItem({
    required String storeId,
    String? categoryId,
    required String name,
    String? description,
    required double price,
    double? costPrice,
    int? stock,
    int? minStock,
    String? barcode,
    String? sku,
    String? imageUrl,
    bool trackStock = false,
  }) async {
    final now = DateTime.now();
    final item = ItemModel(
      id: _uuid.v4(),
      storeId: storeId,
      categoryId: categoryId,
      name: name,
      description: description,
      price: price,
      costPrice: costPrice,
      stock: stock,
      minStock: minStock,
      barcode: barcode,
      sku: sku,
      imageUrl: imageUrl,
      trackStock: trackStock,
      createdAt: now,
      updatedAt: now,
    );

    await _db.insert('items', {...item.toJson(), 'synced': 0});
    await _db.addSyncLog('items', item.id, 'insert');
    _sync.uploadRecord('items', item.toJson());

    return item;
  }

  Future<void> updateItem(ItemModel item) async {
    final updated = item.copyWith(updatedAt: DateTime.now());
    await _db.update(
      'items',
      {...updated.toJson(), 'synced': 0},
      where: 'id = ?',
      whereArgs: [item.id],
    );
    await _db.addSyncLog('items', item.id, 'update');
    _sync.uploadRecord('items', updated.toJson());
  }

  Future<void> deleteItem(String id) async {
    await _db.update(
      'items',
      {'is_active': 0, 'synced': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
    await _db.addSyncLog('items', id, 'update');
  }

  Future<void> updateStock(String itemId, int quantityChange) async {
    final results = await _db.query(
      'items',
      where: 'id = ?',
      whereArgs: [itemId],
    );

    if (results.isNotEmpty) {
      final currentStock = results.first['stock'] as int? ?? 0;
      final newStock = currentStock + quantityChange;

      await _db.update(
        'items',
        {
          'stock': newStock,
          'updated_at': DateTime.now().toIso8601String(),
          'synced': 0,
        },
        where: 'id = ?',
        whereArgs: [itemId],
      );
      await _db.addSyncLog('items', itemId, 'update');
    }
  }

  Future<List<ItemModel>> getLowStockItems(String storeId) async {
    final results = await _db.rawQuery(
      '''
      SELECT * FROM items 
      WHERE store_id = ? 
        AND is_active = 1 
        AND track_stock = 1 
        AND stock <= min_stock
      ORDER BY stock ASC
    ''',
      [storeId],
    );

    return results.map((e) => ItemModel.fromJson(e)).toList();
  }

  // Create default categories for business type
  Future<void> createDefaultCategories(
    String storeId,
    String businessType,
  ) async {
    final Map<String, List<String>> defaultCategories = {
      'toko': [
        'Makanan',
        'Minuman',
        'Snack',
        'Kebutuhan Rumah',
        'ATK',
        'Lainnya',
      ],
      'cafe': ['Kopi', 'Non-Kopi', 'Makanan', 'Snack', 'Dessert', 'Lainnya'],
      'jasa': ['Potong Rambut', 'Creambath', 'Manicure', 'Pedicure', 'Lainnya'],
      'laundry': [
        'Cuci Kiloan',
        'Cuci Satuan',
        'Dry Clean',
        'Setrika',
        'Express',
        'Lainnya',
      ],
      'lainnya': ['Kategori 1', 'Kategori 2', 'Kategori 3', 'Lainnya'],
    };

    final categories =
        defaultCategories[businessType] ?? defaultCategories['lainnya']!;

    for (int i = 0; i < categories.length; i++) {
      await createCategory(storeId: storeId, name: categories[i], sortOrder: i);
    }
  }

  Future<CategoryModel> createCategory2({
    required String storeId,
    required String name,
    String? icon,
    String? color,
    int sortOrder = 0,
  }) async {
    final now = DateTime.now();
    final category = CategoryModel(
      id: _uuid.v4(),
      storeId: storeId,
      name: name,
      icon: icon,
      color: color,
      sortOrder: sortOrder,
      createdAt: now,
      updatedAt: now,
    );

    await _db.insert('categories', {...category.toJson(), 'synced': 0});
    await _db.addSyncLog('categories', category.id, 'insert');
    _sync.uploadRecord('categories', category.toJson());

    return category;
  }
}
