import 'package:uuid/uuid.dart';
import '../models/customer_model.dart';
import 'database_service.dart';
import 'sync_service.dart';

class CustomerService {
  static final CustomerService _instance = CustomerService._internal();
  factory CustomerService() => _instance;
  CustomerService._internal();

  final DatabaseService _db = DatabaseService();
  final SyncService _sync = SyncService();
  final _uuid = const Uuid();

  Future<List<CustomerModel>> getCustomers(
    String storeId, {
    String? searchQuery,
  }) async {
    String where = 'store_id = ?';
    List<dynamic> whereArgs = [storeId];

    if (searchQuery != null && searchQuery.isNotEmpty) {
      where += ' AND (name LIKE ? OR phone LIKE ? OR email LIKE ?)';
      whereArgs.add('%$searchQuery%');
      whereArgs.add('%$searchQuery%');
      whereArgs.add('%$searchQuery%');
    }

    final results = await _db.query(
      'customers',
      where: where,
      whereArgs: whereArgs,
      orderBy: 'name ASC',
    );
    return results.map((e) => CustomerModel.fromJson(e)).toList();
  }

  Future<CustomerModel?> getCustomer(String id) async {
    final results = await _db.query(
      'customers',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (results.isEmpty) return null;
    return CustomerModel.fromJson(results.first);
  }

  Future<CustomerModel> createCustomer({
    required String storeId,
    required String name,
    String? phone,
    String? email,
    String? address,
    String? notes,
  }) async {
    final now = DateTime.now();
    final customer = CustomerModel(
      id: _uuid.v4(),
      storeId: storeId,
      name: name,
      phone: phone,
      email: email,
      address: address,
      notes: notes,
      createdAt: now,
      updatedAt: now,
    );

    await _db.insert('customers', {...customer.toJson(), 'synced': 0});
    await _db.addSyncLog('customers', customer.id, 'insert');
    _sync.uploadRecord('customers', customer.toJson());

    return customer;
  }

  Future<void> updateCustomer(CustomerModel customer) async {
    final updated = customer.copyWith(updatedAt: DateTime.now());
    await _db.update(
      'customers',
      {...updated.toJson(), 'synced': 0},
      where: 'id = ?',
      whereArgs: [customer.id],
    );
    await _db.addSyncLog('customers', customer.id, 'update');
    _sync.uploadRecord('customers', updated.toJson());
  }

  Future<void> deleteCustomer(String id) async {
    await _db.delete('customers', where: 'id = ?', whereArgs: [id]);
    await _db.addSyncLog('customers', id, 'delete');
  }

  Future<List<CustomerModel>> getTopCustomers(
    String storeId, {
    int limit = 10,
  }) async {
    final results = await _db.query(
      'customers',
      where: 'store_id = ?',
      whereArgs: [storeId],
      orderBy: 'total_spent DESC',
      limit: limit,
    );
    return results.map((e) => CustomerModel.fromJson(e)).toList();
  }
}
