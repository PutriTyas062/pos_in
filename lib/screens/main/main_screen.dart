import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../providers/app_provider.dart';
import '../../providers/cart_provider.dart';
import '../home/home_screen.dart';
import '../transaction/transaction_screen.dart';
import '../items/items_screen.dart';
import '../reports/reports_screen.dart';
import '../settings/settings_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const TransactionScreen(),
    const ItemsScreen(),
    const ReportsScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    final cartProvider = Provider.of<CartProvider>(context);

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: cartProvider.itemCount > 0,
              label: Text(cartProvider.itemCount.toString()),
              child: const Icon(Icons.point_of_sale_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: cartProvider.itemCount > 0,
              label: Text(cartProvider.itemCount.toString()),
              child: const Icon(Icons.point_of_sale),
            ),
            label: 'Transaksi',
          ),
          const NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Item',
          ),
          const NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Laporan',
          ),
          const NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Pengaturan',
          ),
        ],
      ),
      floatingActionButton: _currentIndex == 1 && cartProvider.itemCount > 0
          ? FloatingActionButton.extended(
              onPressed: () {
                _showCheckoutSheet(context);
              },
              icon: const Icon(Icons.shopping_cart_checkout),
              label: Text('Bayar (${cartProvider.itemCount})'),
              backgroundColor: AppTheme.primaryColor,
            )
          : null,
    );
  }

  void _showCheckoutSheet(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CheckoutScreen()),
    );
  }
}

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _paymentController = TextEditingController();
  bool _isProcessing = false;

  @override
  void dispose() {
    _paymentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    final appProvider = Provider.of<AppProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Order Summary
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Ringkasan Pesanan',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Divider(height: 24),
                        ...cartProvider.items.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${item.item.name} x${item.quantity}',
                                  ),
                                ),
                                Text('Rp ${item.subtotal.toStringAsFixed(0)}'),
                              ],
                            ),
                          ),
                        ),
                        const Divider(height: 24),
                        _buildSummaryRow('Subtotal', cartProvider.subtotal),
                        if (cartProvider.discountAmount > 0)
                          _buildSummaryRow(
                            'Diskon (${cartProvider.discountPercent}%)',
                            -cartProvider.discountAmount,
                          ),
                        if (cartProvider.taxAmount > 0)
                          _buildSummaryRow(
                            'Pajak (${cartProvider.taxPercent}%)',
                            cartProvider.taxAmount,
                          ),
                        const Divider(height: 16),
                        _buildSummaryRow(
                          'Total',
                          cartProvider.total,
                          isBold: true,
                          fontSize: 18,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Payment Method
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Metode Pembayaran',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _buildPaymentMethodChip(
                              'cash',
                              'Tunai',
                              Icons.payments,
                              cartProvider,
                            ),
                            _buildPaymentMethodChip(
                              'qr',
                              'QRIS',
                              Icons.qr_code,
                              cartProvider,
                            ),
                            _buildPaymentMethodChip(
                              'transfer',
                              'Transfer',
                              Icons.account_balance,
                              cartProvider,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Payment Amount
                if (cartProvider.paymentMethod == 'cash')
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Jumlah Bayar',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _paymentController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              prefixText: 'Rp ',
                              hintText: 'Masukkan jumlah',
                            ),
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _generateQuickAmounts(cartProvider.total)
                                .map(
                                  (amount) => OutlinedButton(
                                    onPressed: () {
                                      _paymentController.text = amount
                                          .toStringAsFixed(0);
                                      setState(() {});
                                    },
                                    child: Text(
                                      'Rp ${amount.toStringAsFixed(0)}',
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Bottom Bar
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SafeArea(
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isProcessing
                      ? null
                      : () => _processPayment(context),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isProcessing
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Proses Pembayaran',
                          style: TextStyle(fontSize: 16),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    double amount, {
    bool isBold = false,
    double fontSize = 14,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: fontSize,
            ),
          ),
          Text(
            'Rp ${amount.toStringAsFixed(0)}',
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              fontSize: fontSize,
              color: isBold ? AppTheme.primaryColor : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodChip(
    String id,
    String name,
    IconData icon,
    CartProvider cartProvider,
  ) {
    final isSelected = cartProvider.paymentMethod == id;
    return ChoiceChip(
      selected: isSelected,
      onSelected: (_) => cartProvider.setPaymentMethod(id),
      avatar: Icon(icon, size: 18),
      label: Text(name),
    );
  }

  List<double> _generateQuickAmounts(double total) {
    final amounts = <double>[];
    amounts.add(total);

    final roundedUp = [1000, 5000, 10000, 50000, 100000];
    for (final round in roundedUp) {
      final rounded = (total / round).ceil() * round.toDouble();
      if (rounded > total && !amounts.contains(rounded)) {
        amounts.add(rounded);
      }
    }

    amounts.sort();
    return amounts.take(5).toList();
  }

  Future<void> _processPayment(BuildContext context) async {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final appProvider = Provider.of<AppProvider>(context, listen: false);

    double paymentAmount = cartProvider.total;
    if (cartProvider.paymentMethod == 'cash') {
      paymentAmount = double.tryParse(_paymentController.text) ?? 0;
      if (paymentAmount < cartProvider.total) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Jumlah pembayaran kurang'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    }

    setState(() => _isProcessing = true);

    try {
      final transaction = await cartProvider.checkout(
        storeId: appProvider.currentStore!.id,
        employeeId: null,
        paymentAmount: paymentAmount,
      );

      if (context.mounted) {
        // Show success dialog
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green, size: 32),
                SizedBox(width: 12),
                Text('Pembayaran Berhasil'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('No: ${transaction.transactionNumber}'),
                const SizedBox(height: 8),
                Text(
                  'Total: Rp ${transaction.total.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (transaction.changeAmount > 0) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Kembalian: Rp ${transaction.changeAmount.toStringAsFixed(0)}',
                    style: const TextStyle(fontSize: 16, color: Colors.green),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context); // Close dialog
                  Navigator.pop(context); // Back to transaction
                },
                child: const Text('Selesai'),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  // TODO: Print receipt
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.print),
                label: const Text('Cetak Struk'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memproses pembayaran: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }
}
