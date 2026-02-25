import 'package:uuid/uuid.dart';
import '../models/employee_model.dart';
import 'database_service.dart';
import 'sync_service.dart';

class EmployeeService {
  static final EmployeeService _instance = EmployeeService._internal();
  factory EmployeeService() => _instance;
  EmployeeService._internal();

  final DatabaseService _db = DatabaseService();
  final SyncService _sync = SyncService();
  final _uuid = const Uuid();

  Future<List<EmployeeModel>> getEmployees(String storeId) async {
    final results = await _db.query(
      'employees',
      where: 'store_id = ? AND is_active = 1',
      whereArgs: [storeId],
      orderBy: 'name ASC',
    );
    return results.map((e) => EmployeeModel.fromJson(e)).toList();
  }

  Future<EmployeeModel?> getEmployee(String id) async {
    final results = await _db.query(
      'employees',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (results.isEmpty) return null;
    return EmployeeModel.fromJson(results.first);
  }

  Future<EmployeeModel?> verifyPin(String storeId, String pin) async {
    final results = await _db.query(
      'employees',
      where: 'store_id = ? AND pin = ? AND is_active = 1',
      whereArgs: [storeId, pin],
    );
    if (results.isEmpty) return null;
    return EmployeeModel.fromJson(results.first);
  }

  Future<EmployeeModel> createEmployee({
    required String storeId,
    String? userId,
    required String name,
    String? email,
    String? phone,
    required String role,
    String? pin,
  }) async {
    final now = DateTime.now();
    final employee = EmployeeModel(
      id: _uuid.v4(),
      storeId: storeId,
      userId: userId,
      name: name,
      email: email,
      phone: phone,
      role: role,
      pin: pin,
      createdAt: now,
      updatedAt: now,
    );

    await _db.insert('employees', {...employee.toJson(), 'synced': 0});
    await _db.addSyncLog('employees', employee.id, 'insert');
    _sync.uploadRecord('employees', employee.toJson());

    return employee;
  }

  Future<void> updateEmployee(EmployeeModel employee) async {
    final updated = employee.copyWith(updatedAt: DateTime.now());
    await _db.update(
      'employees',
      {...updated.toJson(), 'synced': 0},
      where: 'id = ?',
      whereArgs: [employee.id],
    );
    await _db.addSyncLog('employees', employee.id, 'update');
    _sync.uploadRecord('employees', updated.toJson());
  }

  Future<void> deleteEmployee(String id) async {
    await _db.update(
      'employees',
      {'is_active': 0, 'synced': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
    await _db.addSyncLog('employees', id, 'update');
  }

  Future<void> updatePin(String id, String newPin) async {
    await _db.update(
      'employees',
      {
        'pin': newPin,
        'updated_at': DateTime.now().toIso8601String(),
        'synced': 0,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
    await _db.addSyncLog('employees', id, 'update');
  }
}
