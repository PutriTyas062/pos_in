import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../providers/app_provider.dart';
import '../../services/report_service.dart';
import '../../utils/helpers.dart';
import '../../widgets/common_widgets.dart';

/// Screen untuk menampilkan laporan penjualan
/// Terdiri dari 3 tab: Laporan Harian, Laporan Bulanan, dan Item Terlaris
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen>
    with SingleTickerProviderStateMixin {
  // Constants
  static const int _tabCount = 3;
  static const int _topItemsLimit = 5;
  static const double _chartHeight = 200.0;
  static const List<String> _monthNames = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  // Controllers & Services
  late TabController _tabController;
  final ReportService _reportService = ReportService();

  // State variables
  DateTime _selectedDate = DateTime.now();
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;

  Map<String, dynamic> _dailyReport = {};
  Map<String, dynamic> _monthlyReport = {};
  List<Map<String, dynamic>> _bestSellers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeController();
    _loadReports();
  }

  /// Inisialisasi tab controller
  void _initializeController() {
    _tabController = TabController(length: _tabCount, vsync: this);
  }

  /// Memuat semua data laporan sesuai dengan filter yang dipilih
  Future<void> _loadReports() async {
    if (!mounted) return;

    setState(() => _isLoading = true);

    try {
      final appProvider = Provider.of<AppProvider>(context, listen: false);
      final store = appProvider.currentStore;

      if (store == null) {
        setState(() => _isLoading = false);
        return;
      }

      // Load all reports in parallel for better performance
      final results = await Future.wait([
        _reportService.getDailyReport(store.id, _selectedDate),
        _reportService.getMonthlyReport(
          store.id,
          _selectedMonth,
          _selectedYear,
        ),
        _reportService.getBestSellingItems(
          store.id,
          startDate: DateTime(_selectedYear, _selectedMonth, 1),
          endDate: DateTime(_selectedYear, _selectedMonth + 1, 0),
        ),
      ]);

      if (!mounted) return;

      setState(() {
        _dailyReport = results[0] as Map<String, dynamic>;
        _monthlyReport = results[1] as Map<String, dynamic>;
        _bestSellers = results[2] as List<Map<String, dynamic>>;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showErrorSnackBar('Gagal memuat laporan: $e');
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // ============================================================================
  // Helper Methods
  // ============================================================================

  /// Mendapatkan nama bulan dalam Bahasa Indonesia
  String _getMonthName(int month) {
    if (month < 1 || month > 12) return '';
    return _monthNames[month - 1];
  }

  /// Mendapatkan warna untuk ranking item terlaris
  Color _getRankColor(int index) {
    switch (index) {
      case 0:
        return Colors.amber; // Gold
      case 1:
        return Colors.grey; // Silver
      case 2:
        return Colors.brown; // Bronze
      default:
        return AppTheme.primaryColor;
    }
  }

  /// Mendapatkan icon untuk metode pembayaran
  IconData _getPaymentIcon(String method) {
    switch (method) {
      case 'cash':
        return Icons.payments;
      case 'qr':
        return Icons.qr_code;
      case 'transfer':
        return Icons.account_balance;
      case 'debit':
        return Icons.credit_card;
      default:
        return Icons.payment;
    }
  }

  /// Mendapatkan label untuk metode pembayaran
  String _getPaymentLabel(String method) {
    switch (method) {
      case 'cash':
        return 'Tunai';
      case 'qr':
        return 'QRIS';
      case 'transfer':
        return 'Transfer Bank';
      case 'debit':
        return 'Kartu Debit';
      default:
        return method;
    }
  }

  /// Menampilkan snackbar error
  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  /// Menampilkan snackbar info
  void _showInfoSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  // ============================================================================
  // Main Build Method
  // ============================================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Harian'),
            Tab(text: 'Bulanan'),
            Tab(text: 'Item Terlaris'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _exportReport,
            tooltip: 'Export',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildDailyReport(),
                _buildMonthlyReport(),
                _buildBestSellers(),
              ],
            ),
    );
  }

  Widget _buildDailyReport() {
    return RefreshIndicator(
      onRefresh: _loadReports,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Date Selector
          Card(
            child: ListTile(
              leading: const Icon(Icons.calendar_today),
              title: Text(DateHelper.formatFullDate(_selectedDate)),
              trailing: const Icon(Icons.arrow_drop_down),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (date != null) {
                  setState(() => _selectedDate = date);
                  _loadReports();
                }
              },
            ),
          ),
          const SizedBox(height: 16),
          // Summary Cards
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: [
              StatCard(
                title: 'Pendapatan',
                value: CurrencyHelper.formatCompact(
                  (_dailyReport['revenue'] as num?)?.toDouble() ?? 0,
                ),
                icon: Icons.attach_money,
                color: AppTheme.successColor,
              ),
              StatCard(
                title: 'Transaksi',
                value: '${_dailyReport['transaction_count'] ?? 0}',
                icon: Icons.receipt,
                color: AppTheme.infoColor,
                subtitle: 'transaksi',
              ),
              StatCard(
                title: 'Item Terjual',
                value: '${_dailyReport['items_sold'] ?? 0}',
                icon: Icons.shopping_bag,
                color: AppTheme.accentColor,
                subtitle: 'item',
              ),
              StatCard(
                title: 'Rata-rata',
                value: CurrencyHelper.formatCompact(
                  (_dailyReport['average_transaction'] as num?)?.toDouble() ??
                      0,
                ),
                icon: Icons.analytics,
                color: AppTheme.primaryColor,
                subtitle: '/ transaksi',
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Payment Methods
          const Text(
            'Metode Pembayaran',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          _buildPaymentMethodChart(_dailyReport['by_payment_method']),
          const SizedBox(height: 24),
          // Transactions List
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Transaksi Terbaru',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: () {
                  // View all transactions
                },
                child: const Text('Lihat Semua'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildTransactionsList(_dailyReport['transactions']),
        ],
      ),
    );
  }

  Widget _buildMonthlyReport() {
    return RefreshIndicator(
      onRefresh: _loadReports,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Month Selector
          Card(
            child: ListTile(
              leading: const Icon(Icons.calendar_month),
              title: Text('${_getMonthName(_selectedMonth)} $_selectedYear'),
              trailing: const Icon(Icons.arrow_drop_down),
              onTap: _showMonthPicker,
            ),
          ),
          const SizedBox(height: 16),
          // Summary Cards
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: [
              StatCard(
                title: 'Total Pendapatan',
                value: CurrencyHelper.formatCompact(
                  (_monthlyReport['total_revenue'] as num?)?.toDouble() ?? 0,
                ),
                icon: Icons.attach_money,
                color: AppTheme.successColor,
              ),
              StatCard(
                title: 'Total Transaksi',
                value: '${_monthlyReport['total_transactions'] ?? 0}',
                icon: Icons.receipt,
                color: AppTheme.infoColor,
                subtitle: 'transaksi',
              ),
              StatCard(
                title: 'Laba Kotor',
                value: CurrencyHelper.formatCompact(
                  (_monthlyReport['gross_profit'] as num?)?.toDouble() ?? 0,
                ),
                icon: Icons.trending_up,
                color: AppTheme.accentColor,
              ),
              StatCard(
                title: 'Rata-rata/Hari',
                value: CurrencyHelper.formatCompact(
                  (_monthlyReport['daily_average'] as num?)?.toDouble() ?? 0,
                ),
                icon: Icons.analytics,
                color: AppTheme.primaryColor,
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Daily Revenue Chart
          const Text(
            'Pendapatan Harian',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          _buildDailyRevenueChart(_monthlyReport['daily_data']),
          const SizedBox(height: 24),
          // Category Breakdown
          const Text(
            'Penjualan per Kategori',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          _buildCategoryBreakdown(_monthlyReport['by_category']),
        ],
      ),
    );
  }

  Widget _buildBestSellers() {
    if (_bestSellers.isEmpty) {
      return const EmptyState(
        icon: Icons.trending_up,
        title: 'Belum Ada Data',
        subtitle: 'Data item terlaris akan muncul setelah ada transaksi',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadReports,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _bestSellers.length,
        itemBuilder: (context, index) {
          final item = _bestSellers[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: _getRankColor(index),
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              title: Text(
                item['item_name'] ?? 'Unknown',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${item['total_quantity']} terjual'),
                  if (item['category_name'] != null)
                    Text(
                      item['category_name'],
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                ],
              ),
              trailing: Text(
                CurrencyHelper.format(
                  (item['total_revenue'] as num?)?.toDouble() ?? 0,
                ),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPaymentMethodChart(List? data) {
    if (data == null || data.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(
            child: Text('Tidak ada data', style: TextStyle(color: Colors.grey)),
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: data.map((item) {
            final method = item['payment_method'] ?? 'Unknown';
            final amount = (item['total'] as num?)?.toDouble() ?? 0;
            final icon = _getPaymentIcon(method);

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Icon(icon, size: 24, color: AppTheme.primaryColor),
                  const SizedBox(width: 12),
                  Expanded(child: Text(_getPaymentLabel(method))),
                  Text(
                    CurrencyHelper.format(amount),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildTransactionsList(List? transactions) {
    if (transactions == null || transactions.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(
            child: Text(
              'Tidak ada transaksi',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ),
      );
    }

    return Column(
      children: transactions
          .take(5)
          .map(
            (tx) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                  child: const Icon(
                    Icons.receipt,
                    color: AppTheme.primaryColor,
                  ),
                ),
                title: Text(tx['transaction_number'] ?? 'Unknown'),
                subtitle: Text(
                  DateHelper.formatTime(
                    DateTime.tryParse(tx['created_at'] ?? '') ?? DateTime.now(),
                  ),
                ),
                trailing: Text(
                  CurrencyHelper.format((tx['total'] as num?)?.toDouble() ?? 0),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildDailyRevenueChart(List? data) {
    if (data == null || data.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(
            child: Text('Tidak ada data', style: TextStyle(color: Colors.grey)),
          ),
        ),
      );
    }

    final maxRevenue = data.fold<double>(
      0,
      (max, item) => ((item['revenue'] as num?)?.toDouble() ?? 0) > max
          ? (item['revenue'] as num?)?.toDouble() ?? 0
          : max,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          height: 200,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: data.map((item) {
              final revenue = (item['revenue'] as num?)?.toDouble() ?? 0;
              final height = maxRevenue > 0
                  ? (revenue / maxRevenue) * 150
                  : 0.0;

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        height: height,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${item['day']}',
                        style: const TextStyle(fontSize: 10),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryBreakdown(List? data) {
    if (data == null || data.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(
            child: Text('Tidak ada data', style: TextStyle(color: Colors.grey)),
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: data.map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  const Icon(Icons.folder, color: AppTheme.primaryColor),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(item['category_name'] ?? 'Tanpa Kategori'),
                  ),
                  Text(
                    CurrencyHelper.format(
                      (item['total'] as num?)?.toDouble() ?? 0,
                    ),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  /// Menampilkan dialog pemilihan bulan
  Future<void> _showMonthPicker() async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pilih Bulan'),
        content: SizedBox(width: 300, height: 300, child: _buildMonthGrid()),
      ),
    );
  }

  /// Membuat grid pemilihan bulan
  Widget _buildMonthGrid() {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 1.5,
      ),
      itemCount: 12,
      itemBuilder: (context, index) {
        final month = index + 1;
        return _buildMonthItem(month);
      },
    );
  }

  /// Membuat item bulan dalam grid
  Widget _buildMonthItem(int month) {
    final isSelected = month == _selectedMonth;

    return InkWell(
      onTap: () => _onMonthSelected(month),
      child: Container(
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor : null,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppTheme.primaryColor : Colors.grey[300]!,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          _getMonthName(month).substring(0, 3),
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black87,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  /// Handler ketika bulan dipilih
  void _onMonthSelected(int month) {
    setState(() => _selectedMonth = month);
    Navigator.pop(context);
    _loadReports();
  }

  /// Export laporan (placeholder untuk fitur masa depan)
  void _exportReport() {
    _showInfoSnackBar('Fitur export segera hadir');
  }
}
