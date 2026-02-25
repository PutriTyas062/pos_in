import 'database_service.dart';

class ReportService {
  static final ReportService _instance = ReportService._internal();
  factory ReportService() => _instance;
  ReportService._internal();

  final DatabaseService _db = DatabaseService();

  // Daily Revenue
  Future<double> getDailyRevenue(String storeId, DateTime date) async {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final results = await _db.rawQuery(
      '''
      SELECT COALESCE(SUM(total), 0) as revenue FROM transactions 
      WHERE store_id = ? 
        AND status = 'completed'
        AND created_at >= ? 
        AND created_at < ?
    ''',
      [storeId, startOfDay.toIso8601String(), endOfDay.toIso8601String()],
    );

    return (results.first['revenue'] as num?)?.toDouble() ?? 0;
  }

  // Monthly Revenue
  Future<double> getMonthlyRevenue(String storeId, int year, int month) async {
    final startOfMonth = DateTime(year, month, 1);
    final endOfMonth = DateTime(year, month + 1, 1);

    final results = await _db.rawQuery(
      '''
      SELECT COALESCE(SUM(total), 0) as revenue FROM transactions 
      WHERE store_id = ? 
        AND status = 'completed'
        AND created_at >= ? 
        AND created_at < ?
    ''',
      [storeId, startOfMonth.toIso8601String(), endOfMonth.toIso8601String()],
    );

    return (results.first['revenue'] as num?)?.toDouble() ?? 0;
  }

  // Transaction Count
  Future<int> getDailyTransactionCount(String storeId, DateTime date) async {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final results = await _db.rawQuery(
      '''
      SELECT COUNT(*) as count FROM transactions 
      WHERE store_id = ? 
        AND status = 'completed'
        AND created_at >= ? 
        AND created_at < ?
    ''',
      [storeId, startOfDay.toIso8601String(), endOfDay.toIso8601String()],
    );

    return results.first['count'] as int? ?? 0;
  }

  Future<int> getMonthlyTransactionCount(
    String storeId,
    int year,
    int month,
  ) async {
    final startOfMonth = DateTime(year, month, 1);
    final endOfMonth = DateTime(year, month + 1, 1);

    final results = await _db.rawQuery(
      '''
      SELECT COUNT(*) as count FROM transactions 
      WHERE store_id = ? 
        AND status = 'completed'
        AND created_at >= ? 
        AND created_at < ?
    ''',
      [storeId, startOfMonth.toIso8601String(), endOfMonth.toIso8601String()],
    );

    return results.first['count'] as int? ?? 0;
  }

  // Best Selling Items
  Future<List<Map<String, dynamic>>> getBestSellingItems(
    String storeId, {
    DateTime? startDate,
    DateTime? endDate,
    int limit = 10,
  }) async {
    String query = '''
      SELECT 
        ti.item_id,
        ti.item_name,
        SUM(ti.quantity) as total_quantity,
        SUM(ti.subtotal) as total_revenue
      FROM transaction_items ti
      JOIN transactions t ON ti.transaction_id = t.id
      WHERE t.store_id = ? AND t.status = 'completed'
    ''';

    List<dynamic> args = [storeId];

    if (startDate != null) {
      query += ' AND t.created_at >= ?';
      args.add(startDate.toIso8601String());
    }

    if (endDate != null) {
      query += ' AND t.created_at < ?';
      args.add(endDate.toIso8601String());
    }

    query += '''
      GROUP BY ti.item_id, ti.item_name
      ORDER BY total_quantity DESC
      LIMIT ?
    ''';
    args.add(limit);

    return await _db.rawQuery(query, args);
  }

  // Revenue by Date Range
  Future<List<Map<String, dynamic>>> getRevenueByDateRange(
    String storeId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final results = await _db.rawQuery(
      '''
      SELECT 
        DATE(created_at) as date,
        COALESCE(SUM(total), 0) as revenue,
        COUNT(*) as transaction_count
      FROM transactions 
      WHERE store_id = ? 
        AND status = 'completed'
        AND created_at >= ? 
        AND created_at < ?
      GROUP BY DATE(created_at)
      ORDER BY date ASC
    ''',
      [storeId, startDate.toIso8601String(), endDate.toIso8601String()],
    );

    return results;
  }

  // Revenue by Payment Method
  Future<List<Map<String, dynamic>>> getRevenueByPaymentMethod(
    String storeId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    String query = '''
      SELECT 
        payment_method,
        COALESCE(SUM(total), 0) as revenue,
        COUNT(*) as transaction_count
      FROM transactions 
      WHERE store_id = ? AND status = 'completed'
    ''';

    List<dynamic> args = [storeId];

    if (startDate != null) {
      query += ' AND created_at >= ?';
      args.add(startDate.toIso8601String());
    }

    if (endDate != null) {
      query += ' AND created_at < ?';
      args.add(endDate.toIso8601String());
    }

    query += ' GROUP BY payment_method ORDER BY revenue DESC';

    return await _db.rawQuery(query, args);
  }

  // Revenue by Category
  Future<List<Map<String, dynamic>>> getRevenueByCategory(
    String storeId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    String query = '''
      SELECT 
        c.name as category_name,
        COALESCE(SUM(ti.subtotal), 0) as revenue,
        SUM(ti.quantity) as quantity
      FROM transaction_items ti
      JOIN transactions t ON ti.transaction_id = t.id
      LEFT JOIN items i ON ti.item_id = i.id
      LEFT JOIN categories c ON i.category_id = c.id
      WHERE t.store_id = ? AND t.status = 'completed'
    ''';

    List<dynamic> args = [storeId];

    if (startDate != null) {
      query += ' AND t.created_at >= ?';
      args.add(startDate.toIso8601String());
    }

    if (endDate != null) {
      query += ' AND t.created_at < ?';
      args.add(endDate.toIso8601String());
    }

    query += ' GROUP BY c.id, c.name ORDER BY revenue DESC';

    return await _db.rawQuery(query, args);
  }

  // Dashboard Summary
  Future<Map<String, dynamic>> getDashboardSummary(String storeId) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final thisMonth = DateTime(now.year, now.month, 1);

    final dailyRevenue = await getDailyRevenue(storeId, today);
    final monthlyRevenue = await getMonthlyRevenue(
      storeId,
      now.year,
      now.month,
    );
    final dailyTransactions = await getDailyTransactionCount(storeId, today);
    final monthlyTransactions = await getMonthlyTransactionCount(
      storeId,
      now.year,
      now.month,
    );
    final bestSellers = await getBestSellingItems(
      storeId,
      startDate: thisMonth,
      limit: 5,
    );

    // Get yesterday's revenue for comparison
    final yesterday = today.subtract(const Duration(days: 1));
    final yesterdayRevenue = await getDailyRevenue(storeId, yesterday);

    // Get last month's revenue for comparison
    final lastMonth = DateTime(now.year, now.month - 1, 1);
    final lastMonthRevenue = await getMonthlyRevenue(
      storeId,
      lastMonth.year,
      lastMonth.month,
    );

    return {
      'daily_revenue': dailyRevenue,
      'monthly_revenue': monthlyRevenue,
      'daily_transactions': dailyTransactions,
      'monthly_transactions': monthlyTransactions,
      'yesterday_revenue': yesterdayRevenue,
      'last_month_revenue': lastMonthRevenue,
      'daily_growth': yesterdayRevenue > 0
          ? ((dailyRevenue - yesterdayRevenue) / yesterdayRevenue * 100)
          : 0,
      'monthly_growth': lastMonthRevenue > 0
          ? ((monthlyRevenue - lastMonthRevenue) / lastMonthRevenue * 100)
          : 0,
      'best_sellers': bestSellers,
    };
  }

  // Average Transaction Value
  Future<double> getAverageTransactionValue(
    String storeId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    String query = '''
      SELECT COALESCE(AVG(total), 0) as avg_value FROM transactions 
      WHERE store_id = ? AND status = 'completed'
    ''';

    List<dynamic> args = [storeId];

    if (startDate != null) {
      query += ' AND created_at >= ?';
      args.add(startDate.toIso8601String());
    }

    if (endDate != null) {
      query += ' AND created_at < ?';
      args.add(endDate.toIso8601String());
    }

    final results = await _db.rawQuery(query, args);
    return (results.first['avg_value'] as num?)?.toDouble() ?? 0;
  }

  /// Mendapatkan laporan harian lengkap
  /// Mengembalikan data revenue, transaksi, item terjual, rata-rata transaksi,
  /// breakdown per metode pembayaran, dan daftar transaksi terbaru
  Future<Map<String, dynamic>> getDailyReport(
    String storeId,
    DateTime date,
  ) async {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    // Get basic metrics
    final revenue = await getDailyRevenue(storeId, date);
    final transactionCount = await getDailyTransactionCount(storeId, date);

    // Get items sold count
    final itemsSoldResult = await _db.rawQuery(
      '''
      SELECT COALESCE(SUM(ti.quantity), 0) as total_items
      FROM transaction_items ti
      JOIN transactions t ON ti.transaction_id = t.id
      WHERE t.store_id = ? 
        AND t.status = 'completed'
        AND t.created_at >= ? 
        AND t.created_at < ?
      ''',
      [storeId, startOfDay.toIso8601String(), endOfDay.toIso8601String()],
    );
    final itemsSold =
        (itemsSoldResult.first['total_items'] as num?)?.toInt() ?? 0;

    // Get payment method breakdown
    final paymentMethods = await getRevenueByPaymentMethod(
      storeId,
      startDate: startOfDay,
      endDate: endOfDay,
    );

    // Get recent transactions
    final transactions = await _db.rawQuery(
      '''
      SELECT 
        id,
        transaction_number,
        total,
        payment_method,
        created_at
      FROM transactions
      WHERE store_id = ? 
        AND status = 'completed'
        AND created_at >= ? 
        AND created_at < ?
      ORDER BY created_at DESC
      LIMIT 10
      ''',
      [storeId, startOfDay.toIso8601String(), endOfDay.toIso8601String()],
    );

    final averageTransaction = transactionCount > 0
        ? revenue / transactionCount
        : 0.0;

    return {
      'revenue': revenue,
      'transaction_count': transactionCount,
      'items_sold': itemsSold,
      'average_transaction': averageTransaction,
      'by_payment_method': paymentMethods
          .map(
            (pm) => {
              'payment_method': pm['payment_method'],
              'total': pm['revenue'],
            },
          )
          .toList(),
      'transactions': transactions,
    };
  }

  /// Mendapatkan laporan bulanan lengkap
  /// Mengembalikan total revenue, transaksi, laba kotor, rata-rata harian,
  /// data harian per tanggal, dan breakdown per kategori
  Future<Map<String, dynamic>> getMonthlyReport(
    String storeId,
    int month,
    int year,
  ) async {
    final startOfMonth = DateTime(year, month, 1);
    final endOfMonth = DateTime(year, month + 1, 1);
    final daysInMonth = endOfMonth.difference(startOfMonth).inDays;

    // Get basic metrics
    final totalRevenue = await getMonthlyRevenue(storeId, year, month);
    final totalTransactions = await getMonthlyTransactionCount(
      storeId,
      year,
      month,
    );

    // Get daily breakdown
    final dailyData = await getRevenueByDateRange(
      storeId,
      startOfMonth,
      endOfMonth,
    );

    // Convert daily data to simple format
    final List<Map<String, dynamic>> dailyDataFormatted = [];
    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(year, month, day);
      final dateStr = date.toIso8601String().split('T')[0];

      final existingData = dailyData.firstWhere(
        (d) => d['date']?.toString().startsWith(dateStr) ?? false,
        orElse: () => {'revenue': 0, 'transaction_count': 0},
      );

      dailyDataFormatted.add({
        'day': day,
        'revenue': (existingData['revenue'] as num?)?.toDouble() ?? 0,
        'transaction_count':
            (existingData['transaction_count'] as num?)?.toInt() ?? 0,
      });
    }

    // Get category breakdown
    final byCategory = await getRevenueByCategory(
      storeId,
      startDate: startOfMonth,
      endDate: endOfMonth,
    );

    // Calculate gross profit (simplified - assuming 40% margin)
    final grossProfit = totalRevenue * 0.4;
    final dailyAverage = daysInMonth > 0 ? totalRevenue / daysInMonth : 0.0;

    return {
      'total_revenue': totalRevenue,
      'total_transactions': totalTransactions,
      'gross_profit': grossProfit,
      'daily_average': dailyAverage,
      'daily_data': dailyDataFormatted,
      'by_category': byCategory
          .map(
            (cat) => {
              'category_name': cat['category_name'] ?? 'Tanpa Kategori',
              'total': cat['revenue'],
              'quantity': cat['quantity'],
            },
          )
          .toList(),
    };
  }
}
