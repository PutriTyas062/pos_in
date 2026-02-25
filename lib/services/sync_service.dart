import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'database_service.dart';
import '../config/supabase_config.dart';

class SyncService {
  static final SyncService _instance = SyncService._internal();
  factory SyncService() => _instance;
  SyncService._internal();

  final DatabaseService _db = DatabaseService();
  final Connectivity _connectivity = Connectivity();

  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  Timer? _syncTimer;
  bool _isSyncing = false;

  bool get isSyncing => _isSyncing;

  Future<bool> isOnline() async {
    final result = await _connectivity.checkConnectivity();
    return !result.contains(ConnectivityResult.none);
  }

  void startAutoSync({Duration interval = const Duration(minutes: 5)}) {
    _syncTimer?.cancel();
    _syncTimer = Timer.periodic(interval, (_) => syncAll());

    _connectivitySubscription?.cancel();
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen((
      result,
    ) {
      if (!result.contains(ConnectivityResult.none)) {
        syncAll();
      }
    });
  }

  void stopAutoSync() {
    _syncTimer?.cancel();
    _connectivitySubscription?.cancel();
  }

  Future<void> syncAll() async {
    if (_isSyncing) return;
    if (!await isOnline()) return;

    _isSyncing = true;
    try {
      await _uploadPendingData();
      await _downloadUpdates();
    } catch (e) {
      print('Sync error: $e');
    } finally {
      _isSyncing = false;
    }
  }

  // Sync data for specific user (alias for syncAll)
  Future<void> syncData(String userId) async {
    await syncAll();
  }

  Future<void> _uploadPendingData() async {
    final supabase = Supabase.instance.client;
    final logs = await _db.getUnsyncedLogs();

    for (final log in logs) {
      try {
        final tableName = log['table_name'];
        final recordId = log['record_id'];
        final action = log['action'];

        switch (action) {
          case 'insert':
          case 'update':
            final records = await _db.query(
              tableName,
              where: 'id = ?',
              whereArgs: [recordId],
            );
            if (records.isNotEmpty) {
              final data = Map<String, dynamic>.from(records.first);
              data.remove('synced');

              await supabase.from(tableName).upsert(data);
              await _db.update(
                tableName,
                {'synced': 1},
                where: 'id = ?',
                whereArgs: [recordId],
              );
            }
            break;
          case 'delete':
            await supabase.from(tableName).delete().eq('id', recordId);
            break;
        }

        await _db.markLogAsSynced(log['id']);
      } catch (e) {
        print('Error syncing ${log['table_name']}: $e');
      }
    }
  }

  Future<void> _downloadUpdates() async {
    // Download latest data from Supabase
    // This would be implemented based on your sync strategy
  }

  // Sync specific table
  Future<void> syncTable(String tableName, String storeId) async {
    if (!await isOnline()) return;

    final supabase = Supabase.instance.client;

    try {
      final response = await supabase
          .from(tableName)
          .select()
          .eq('store_id', storeId);

      for (final record in response) {
        final Map<String, dynamic> data = Map<String, dynamic>.from(record);
        data['synced'] = 1;
        await _db.insert(tableName, data);
      }
    } catch (e) {
      print('Error downloading $tableName: $e');
    }
  }

  // Download all data for a store
  Future<void> downloadStoreData(String storeId) async {
    if (!await isOnline()) return;

    await syncTable(SupabaseConfig.categoriesTable, storeId);
    await syncTable(SupabaseConfig.itemsTable, storeId);
    await syncTable(SupabaseConfig.customersTable, storeId);
    await syncTable(SupabaseConfig.employeesTable, storeId);
    await syncTable(SupabaseConfig.transactionsTable, storeId);
  }

  // Upload single record
  Future<bool> uploadRecord(String tableName, Map<String, dynamic> data) async {
    if (!await isOnline()) {
      await _db.addSyncLog(tableName, data['id'], 'insert');
      return false;
    }

    try {
      final supabase = Supabase.instance.client;
      final uploadData = Map<String, dynamic>.from(data);
      uploadData.remove('synced');

      await supabase.from(tableName).upsert(uploadData);
      await _db.update(
        tableName,
        {'synced': 1},
        where: 'id = ?',
        whereArgs: [data['id']],
      );
      return true;
    } catch (e) {
      print('Error uploading to $tableName: $e');
      await _db.addSyncLog(tableName, data['id'], 'insert');
      return false;
    }
  }
}
