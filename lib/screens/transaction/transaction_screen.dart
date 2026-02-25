import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../config/app_theme.dart';
import '../../providers/app_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/item_provider.dart';
import '../../models/item_model.dart';
import '../../utils/helpers.dart';
import '../../widgets/item_widgets.dart';
import '../../widgets/cart_widgets.dart';

class TransactionScreen extends StatefulWidget {
  const TransactionScreen({super.key});

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  final _searchController = TextEditingController();
  bool _showCart = false;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    final itemProvider = Provider.of<ItemProvider>(context, listen: false);

    if (appProvider.currentStore != null) {
      await itemProvider.loadData(appProvider.currentStore!.id);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    final itemProvider = Provider.of<ItemProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaksi'),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: _openBarcodeScanner,
            tooltip: 'Scan Barcode',
          ),
          if (cartProvider.itemCount > 0)
            Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.shopping_cart),
                  onPressed: () => setState(() => _showCart = !_showCart),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      cartProvider.itemCount.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
      body: Row(
        children: [
          // Items List
          Expanded(
            flex: _showCart ? 2 : 1,
            child: Column(
              children: [
                // Search Bar
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Cari item...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                itemProvider.setSearchQuery('');
                              },
                            )
                          : null,
                    ),
                    onChanged: (value) {
                      itemProvider.setSearchQuery(value);
                    },
                  ),
                ),
                // Categories
                SizedBox(
                  height: 50,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: [
                      CategoryChip(
                        label: 'Semua',
                        isSelected: itemProvider.selectedCategoryId == null,
                        onTap: () => itemProvider.setCategory(null),
                      ),
                      const SizedBox(width: 8),
                      ...itemProvider.categories.map(
                        (category) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: CategoryChip(
                            label: category.name,
                            isSelected:
                                itemProvider.selectedCategoryId == category.id,
                            onTap: () => itemProvider.setCategory(category.id),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                // Items Grid
                Expanded(
                  child: itemProvider.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : itemProvider.filteredItems.isEmpty
                      ? const Center(
                          child: Text(
                            'Tidak ada item ditemukan',
                            style: TextStyle(color: Colors.grey),
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.all(12),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 0.8,
                              ),
                          itemCount: itemProvider.filteredItems.length,
                          itemBuilder: (context, index) {
                            final item = itemProvider.filteredItems[index];
                            return ItemCard(
                              item: item,
                              onTap: () => _addToCart(item),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
          // Cart Panel
          if (_showCart && cartProvider.itemCount > 0)
            Container(
              width: 350,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(left: BorderSide(color: Colors.grey[300]!)),
              ),
              child: Column(
                children: [
                  // Cart Header
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Colors.grey[300]!),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Text(
                          'Keranjang',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () {
                            cartProvider.clear();
                          },
                          child: const Text(
                            'Hapus Semua',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Cart Items
                  Expanded(
                    child: ListView.separated(
                      itemCount: cartProvider.items.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final cartItem = cartProvider.items[index];
                        return CartItemTile(
                          cartItem: cartItem,
                          onIncrement: () =>
                              cartProvider.incrementQuantity(cartItem.item.id),
                          onDecrement: () =>
                              cartProvider.decrementQuantity(cartItem.item.id),
                          onRemove: () =>
                              cartProvider.removeItem(cartItem.item.id),
                        );
                      },
                    ),
                  ),
                  // Cart Summary
                  CartSummary(
                    subtotal: cartProvider.subtotal,
                    discountPercent: cartProvider.discountPercent,
                    discountAmount: cartProvider.discountAmount,
                    taxPercent: cartProvider.taxPercent,
                    taxAmount: cartProvider.taxAmount,
                    total: cartProvider.total,
                    onDiscountTap: () => _showDiscountDialog(),
                  ),
                ],
              ),
            ),
        ],
      ),
      // Bottom Cart Summary (Mobile)
      bottomNavigationBar: !_showCart && cartProvider.itemCount > 0
          ? Container(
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
                child: Row(
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${cartProvider.itemCount} item',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          CurrencyHelper.format(cartProvider.total),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => setState(() => _showCart = true),
                        child: const Text('Lihat Keranjang'),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }

  void _addToCart(ItemModel item) {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);

    // Check stock
    if (item.trackStock && (item.stock ?? 0) <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Stok habis'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    cartProvider.addItem(item);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${item.name} ditambahkan'),
        duration: const Duration(seconds: 1),
        action: SnackBarAction(
          label: 'Lihat',
          onPressed: () => setState(() => _showCart = true),
        ),
      ),
    );
  }

  void _openBarcodeScanner() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: Column(
          children: [
            AppBar(
              title: const Text('Scan Barcode'),
              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            Expanded(
              child: MobileScanner(
                onDetect: (capture) async {
                  final barcodes = capture.barcodes;
                  for (final barcode in barcodes) {
                    if (barcode.rawValue != null) {
                      Navigator.pop(context);
                      await _handleBarcodeScan(barcode.rawValue!);
                      break;
                    }
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleBarcodeScan(String barcode) async {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    final itemProvider = Provider.of<ItemProvider>(context, listen: false);

    final item = await itemProvider.getItemByBarcode(
      appProvider.currentStore!.id,
      barcode,
    );

    if (item != null) {
      _addToCart(item);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Item dengan barcode "$barcode" tidak ditemukan'),
            backgroundColor: Colors.orange,
            action: SnackBarAction(
              label: 'Tambah',
              onPressed: () {
                // Navigate to add item with barcode prefilled
              },
            ),
          ),
        );
      }
    }
  }

  void _showDiscountDialog() {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final controller = TextEditingController(
      text: cartProvider.discountPercent.toStringAsFixed(0),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Diskon'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Persentase Diskon',
            suffixText: '%',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final discount = double.tryParse(controller.text) ?? 0;
              cartProvider.setDiscountPercent(discount);
              Navigator.pop(context);
            },
            child: const Text('Terapkan'),
          ),
        ],
      ),
    );
  }
}
