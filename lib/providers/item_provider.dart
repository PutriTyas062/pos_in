import 'package:flutter/foundation.dart';
import '../models/item_model.dart';
import '../models/category_model.dart';
import '../services/item_service.dart';

class ItemProvider extends ChangeNotifier {
  final ItemService _itemService = ItemService();

  List<ItemModel> _items = [];
  List<CategoryModel> _categories = [];
  String? _selectedCategoryId;
  String _searchQuery = '';
  bool _isLoading = false;

  List<ItemModel> get items => _items;
  List<CategoryModel> get categories => _categories;
  String? get selectedCategoryId => _selectedCategoryId;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;

  List<ItemModel> get filteredItems {
    var filtered = _items;

    if (_selectedCategoryId != null) {
      filtered = filtered
          .where((i) => i.categoryId == _selectedCategoryId)
          .toList();
    }

    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered
          .where(
            (i) =>
                i.name.toLowerCase().contains(query) ||
                (i.barcode?.toLowerCase().contains(query) ?? false) ||
                (i.sku?.toLowerCase().contains(query) ?? false),
          )
          .toList();
    }

    return filtered;
  }

  Future<void> loadData(String storeId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _categories = await _itemService.getCategories(storeId);
      _items = await _itemService.getItems(storeId);
    } catch (e) {
      print('Error loading items: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  void setCategory(String? categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearFilters() {
    _selectedCategoryId = null;
    _searchQuery = '';
    notifyListeners();
  }

  Future<ItemModel?> getItemByBarcode(String storeId, String barcode) async {
    return await _itemService.getItemByBarcode(storeId, barcode);
  }

  Future<CategoryModel> createCategory({
    required String storeId,
    required String name,
    String? icon,
    String? color,
  }) async {
    final category = await _itemService.createCategory(
      storeId: storeId,
      name: name,
      icon: icon,
      color: color,
    );
    _categories.add(category);
    notifyListeners();
    return category;
  }

  Future<void> updateCategory(CategoryModel category) async {
    await _itemService.updateCategory(category);
    final index = _categories.indexWhere((c) => c.id == category.id);
    if (index >= 0) {
      _categories[index] = category;
      notifyListeners();
    }
  }

  Future<void> deleteCategory(String id) async {
    await _itemService.deleteCategory(id);
    _categories.removeWhere((c) => c.id == id);
    if (_selectedCategoryId == id) {
      _selectedCategoryId = null;
    }
    notifyListeners();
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
    final item = await _itemService.createItem(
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
    );
    _items.add(item);
    notifyListeners();
    return item;
  }

  Future<void> updateItem(ItemModel item) async {
    await _itemService.updateItem(item);
    final index = _items.indexWhere((i) => i.id == item.id);
    if (index >= 0) {
      _items[index] = item;
      notifyListeners();
    }
  }

  Future<void> deleteItem(String id) async {
    await _itemService.deleteItem(id);
    _items.removeWhere((i) => i.id == id);
    notifyListeners();
  }

  Future<List<ItemModel>> getLowStockItems(String storeId) async {
    return await _itemService.getLowStockItems(storeId);
  }
}
