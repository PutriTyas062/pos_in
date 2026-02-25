import 'package:uuid/uuid.dart';
import '../models/store_model.dart';
import 'database_service.dart';
import 'sync_service.dart';
import 'item_service.dart';

class StoreService {
  static final StoreService _instance = StoreService._internal();
  factory StoreService() => _instance;
  StoreService._internal();

  final DatabaseService _db = DatabaseService();
  final SyncService _sync = SyncService();
  final ItemService _itemService = ItemService();
  final _uuid = const Uuid();

  Future<List<StoreModel>> getStores(String businessId) async {
    final results = await _db.query(
      'stores',
      where: 'business_id = ? AND is_active = 1',
      whereArgs: [businessId],
      orderBy: 'name ASC',
    );
    return results.map((e) => StoreModel.fromJson(e)).toList();
  }

  Future<StoreModel?> getStore(String id) async {
    final results = await _db.query('stores', where: 'id = ?', whereArgs: [id]);
    if (results.isEmpty) return null;
    return StoreModel.fromJson(results.first);
  }

  Future<StoreModel> createStore({
    required String businessId,
    required String name,
    String? address,
    String? phone,
    String? businessType,
  }) async {
    final now = DateTime.now();
    final store = StoreModel(
      id: _uuid.v4(),
      businessId: businessId,
      name: name,
      address: address,
      phone: phone,
      createdAt: now,
      updatedAt: now,
    );

    await _db.insert('stores', {...store.toJson(), 'synced': 0});
    await _db.addSyncLog('stores', store.id, 'insert');
    _sync.uploadRecord('stores', store.toJson());

    // Create default categories if business type is provided
    if (businessType != null) {
      await _itemService.createDefaultCategories(store.id, businessType);
    }

    return store;
  }

  Future<void> updateStore(StoreModel store) async {
    final updated = store.copyWith(updatedAt: DateTime.now());
    await _db.update(
      'stores',
      {...updated.toJson(), 'synced': 0},
      where: 'id = ?',
      whereArgs: [store.id],
    );
    await _db.addSyncLog('stores', store.id, 'update');
    _sync.uploadRecord('stores', updated.toJson());
  }

  Future<void> deleteStore(String id) async {
    await _db.update(
      'stores',
      {'is_active': 0, 'synced': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
    await _db.addSyncLog('stores', id, 'update');
  }
}
