import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../providers/app_provider.dart';
import '../../services/report_service.dart';
import '../../utils/helpers.dart';
import '../../widgets/common_widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ReportService _reportService = ReportService();
  Map<String, dynamic> _summary = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() => _isLoading = true);

    final appProvider = Provider.of<AppProvider>(context, listen: false);
    if (appProvider.currentStore != null) {
      _summary = await _reportService.getDashboardSummary(
        appProvider.currentStore!.id,
      );
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              appProvider.currentBusiness?.name ?? 'POS Universal',
              style: const TextStyle(fontSize: 18),
            ),
            if (appProvider.currentStore != null)
              Text(
                appProvider.currentStore!.name,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.normal,
                ),
              ),
          ],
        ),
        actions: [
          IconButton(
            icon: Stack(
              children: [
                const Icon(Icons.sync),
                if (!appProvider.isOnline)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: () {
              // TODO: Manual sync
            },
            tooltip: appProvider.isOnline ? 'Online' : 'Offline',
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              // TODO: Notifications
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadDashboard,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Welcome Card
                  Card(
                    color: AppTheme.primaryColor,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _getGreeting(),
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.9),
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  appProvider.currentUser?.name ?? 'User',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  DateHelper.formatFullDate(DateTime.now()),
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.8),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              AppTheme.businessIcons[appProvider
                                      .currentBusiness
                                      ?.type] ??
                                  Icons.store,
                              color: Colors.white,
                              size: 40,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Stats Grid
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.2,
                    children: [
                      StatCard(
                        title: 'Pendapatan Hari Ini',
                        value: CurrencyHelper.formatCompact(
                          (_summary['daily_revenue'] as num?)?.toDouble() ?? 0,
                        ),
                        icon: Icons.trending_up,
                        color: AppTheme.successColor,
                        growth: (_summary['daily_growth'] as num?)?.toDouble(),
                      ),
                      StatCard(
                        title: 'Transaksi Hari Ini',
                        value: '${_summary['daily_transactions'] ?? 0}',
                        icon: Icons.receipt_long,
                        color: AppTheme.infoColor,
                        subtitle: 'transaksi',
                      ),
                      StatCard(
                        title: 'Pendapatan Bulan Ini',
                        value: CurrencyHelper.formatCompact(
                          (_summary['monthly_revenue'] as num?)?.toDouble() ??
                              0,
                        ),
                        icon: Icons.calendar_month,
                        color: AppTheme.accentColor,
                        growth: (_summary['monthly_growth'] as num?)
                            ?.toDouble(),
                      ),
                      StatCard(
                        title: 'Total Transaksi',
                        value: '${_summary['monthly_transactions'] ?? 0}',
                        icon: Icons.shopping_cart,
                        color: AppTheme.primaryColor,
                        subtitle: 'bulan ini',
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Quick Actions
                  const Text(
                    'Aksi Cepat',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildQuickAction(
                          icon: Icons.add_shopping_cart,
                          label: 'Transaksi Baru',
                          color: AppTheme.primaryColor,
                          onTap: () {
                            // Navigate to transaction
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildQuickAction(
                          icon: Icons.inventory,
                          label: 'Tambah Item',
                          color: AppTheme.secondaryColor,
                          onTap: () {
                            // Navigate to add item
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildQuickAction(
                          icon: Icons.qr_code_scanner,
                          label: 'Scan Barcode',
                          color: AppTheme.accentColor,
                          onTap: () {
                            // Open barcode scanner
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Best Sellers
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Item Terlaris',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          // View all
                        },
                        child: const Text('Lihat Semua'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if ((_summary['best_sellers'] as List?)?.isEmpty ?? true)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(
                          child: Text(
                            'Belum ada data penjualan',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      ),
                    )
                  else
                    ...(_summary['best_sellers'] as List).take(5).map((item) {
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppTheme.primaryColor.withValues(
                              alpha: 0.1,
                            ),
                            child: Text(
                              '${(_summary['best_sellers'] as List).indexOf(item) + 1}',
                              style: const TextStyle(
                                color: AppTheme.primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(item['item_name'] ?? 'Unknown'),
                          subtitle: Text('${item['total_quantity']} terjual'),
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
                    }),
                ],
              ),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Selamat Pagi,';
    } else if (hour < 15) {
      return 'Selamat Siang,';
    } else if (hour < 18) {
      return 'Selamat Sore,';
    } else {
      return 'Selamat Malam,';
    }
  }

  Widget _buildQuickAction({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
