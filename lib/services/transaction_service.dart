import 'package:uuid/uuid.dart';
import '../models/transaction_model.dart';
import '../models/transaction_item_model.dart';
import '../models/cart_item_model.dart';
import 'database_service.dart';
import 'sync_service.dart';
import 'item_service.dart';

class TransactionService {
  static final TransactionService _instance = TransactionService._internal();
  factory TransactionService() => _instance;
  TransactionService._internal();

  final DatabaseService _db = DatabaseService();
  final SyncService _sync = SyncService();
  final ItemService _itemService = ItemService();
  final _uuid = const Uuid();

  Future<String> generateTransactionNumber(String storeId) async {
    final now = DateTime.now();
    final dateStr =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';

    // Count today's transactions
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final results = await _db.rawQuery(
      '''
      SELECT COUNT(*) as count FROM transactions 
      WHERE store_id = ? 
        AND created_at >= ? 
        AND created_at < ?
    ''',
      [storeId, startOfDay.toIso8601String(), endOfDay.toIso8601String()],
    );

    final count = (results.first['count'] as int) + 1;
    return 'TRX$dateStr${count.toString().padLeft(4, '0')}';
  }

  Future<TransactionModel> createTransaction({
    required String storeId,
    String? employeeId,
    String? customerId,
    required List<CartItemModel> cartItems,
    required double subtotal,
    double discountPercent = 0,
    double discountAmount = 0,
    double taxPercent = 0,
    double taxAmount = 0,
    required double total,
    required String paymentMethod,
    required double paymentAmount,
    double changeAmount = 0,
    String? notes,
  }) async {
    final now = DateTime.now();
    final transactionNumber = await generateTransactionNumber(storeId);

    final transaction = TransactionModel(
      id: _uuid.v4(),
      storeId: storeId,
      employeeId: employeeId,
      customerId: customerId,
      transactionNumber: transactionNumber,
      subtotal: subtotal,
      discountPercent: discountPercent,
      discountAmount: discountAmount,
      taxPercent: taxPercent,
      taxAmount: taxAmount,
      total: total,
      paymentMethod: paymentMethod,
      paymentAmount: paymentAmount,
      changeAmount: changeAmount,
      notes: notes,
      status: 'completed',
      createdAt: now,
      updatedAt: now,
    );

    // Insert transaction
    await _db.insert('transactions', {...transaction.toJson(), 'synced': 0});
    await _db.addSyncLog('transactions', transaction.id, 'insert');

    // Insert transaction items and update stock
    final transactionItems = <TransactionItemModel>[];
    for (final cartItem in cartItems) {
      final transactionItem = TransactionItemModel(
        id: _uuid.v4(),
        transactionId: transaction.id,
        itemId: cartItem.item.id,
        itemName: cartItem.item.name,
        quantity: cartItem.quantity,
        price: cartItem.item.price,
        subtotal: cartItem.subtotal,
        notes: cartItem.notes,
        createdAt: now,
      );

      await _db.insert('transaction_items', transactionItem.toJson());
      transactionItems.add(transactionItem);

      // Update stock if tracking is enabled
      if (cartItem.item.trackStock) {
        await _itemService.updateStock(cartItem.item.id, -cartItem.quantity);
      }
    }

    // Update customer stats if customer is selected
    if (customerId != null) {
      await _updateCustomerStats(customerId, total);
    }

    // Sync with server
    _sync.uploadRecord('transactions', transaction.toJson());

    return transaction.copyWith(items: transactionItems);
  }

  Future<void> _updateCustomerStats(String customerId, double amount) async {
    final results = await _db.query(
      'customers',
      where: 'id = ?',
      whereArgs: [customerId],
    );

    if (results.isNotEmpty) {
      final currentTransactions =
          results.first['total_transactions'] as int? ?? 0;
      final currentSpent = results.first['total_spent'] as double? ?? 0;

      await _db.update(
        'customers',
        {
          'total_transactions': currentTransactions + 1,
          'total_spent': currentSpent + amount,
          'updated_at': DateTime.now().toIso8601String(),
          'synced': 0,
        },
        where: 'id = ?',
        whereArgs: [customerId],
      );
      await _db.addSyncLog('customers', customerId, 'update');
    }
  }

  Future<List<TransactionModel>> getTransactions(
    String storeId, {
    DateTime? startDate,
    DateTime? endDate,
    String? status,
    int? limit,
  }) async {
    String where = 'store_id = ?';
    List<dynamic> whereArgs = [storeId];

    if (startDate != null) {
      where += ' AND created_at >= ?';
      whereArgs.add(startDate.toIso8601String());
    }

    if (endDate != null) {
      where += ' AND created_at < ?';
      whereArgs.add(endDate.toIso8601String());
    }

    if (status != null) {
      where += ' AND status = ?';
      whereArgs.add(status);
    }

    final results = await _db.query(
      'transactions',
      where: where,
      whereArgs: whereArgs,
      orderBy: 'created_at DESC',
      limit: limit,
    );

    final transactions = <TransactionModel>[];
    for (final result in results) {
      // Get transaction items
      final itemResults = await _db.query(
        'transaction_items',
        where: 'transaction_id = ?',
        whereArgs: [result['id']],
      );

      // Get customer name if available
      String? customerName;
      if (result['customer_id'] != null) {
        final customerResults = await _db.query(
          'customers',
          where: 'id = ?',
          whereArgs: [result['customer_id']],
        );
        if (customerResults.isNotEmpty) {
          customerName = customerResults.first['name'];
        }
      }

      // Get employee name if available
      String? employeeName;
      if (result['employee_id'] != null) {
        final employeeResults = await _db.query(
          'employees',
          where: 'id = ?',
          whereArgs: [result['employee_id']],
        );
        if (employeeResults.isNotEmpty) {
          employeeName = employeeResults.first['name'];
        }
      }

      transactions.add(
        TransactionModel.fromJson({
          ...result,
          'items': itemResults,
          'customer_name': customerName,
          'employee_name': employeeName,
        }),
      );
    }

    return transactions;
  }

  Future<TransactionModel?> getTransaction(String id) async {
    final results = await _db.query(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (results.isEmpty) return null;

    final itemResults = await _db.query(
      'transaction_items',
      where: 'transaction_id = ?',
      whereArgs: [id],
    );

    return TransactionModel.fromJson({...results.first, 'items': itemResults});
  }

  Future<void> cancelTransaction(String id) async {
    final transaction = await getTransaction(id);
    if (transaction == null) return;

    // Restore stock
    if (transaction.items != null) {
      for (final item in transaction.items!) {
        if (item.itemId != null) {
          await _itemService.updateStock(item.itemId!, item.quantity);
        }
      }
    }

    // Update transaction status
    await _db.update(
      'transactions',
      {
        'status': 'cancelled',
        'updated_at': DateTime.now().toIso8601String(),
        'synced': 0,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
    await _db.addSyncLog('transactions', id, 'update');
  }

  Future<List<TransactionModel>> getTodayTransactions(String storeId) async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return getTransactions(
      storeId,
      startDate: startOfDay,
      endDate: endOfDay,
      status: 'completed',
    );
  }
}
