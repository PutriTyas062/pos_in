import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../providers/app_provider.dart';
import '../../providers/item_provider.dart';
import '../../models/item_model.dart';
import '../../models/category_model.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/item_widgets.dart';

class ItemsScreen extends StatefulWidget {
  const ItemsScreen({super.key});

  @override
  State<ItemsScreen> createState() => _ItemsScreenState();
}

class _ItemsScreenState extends State<ItemsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();
  bool _isGridView = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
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
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final itemProvider = Provider.of<ItemProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Item'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Semua Item'),
            Tab(text: 'Kategori'),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(_isGridView ? Icons.list : Icons.grid_view),
            onPressed: () => setState(() => _isGridView = !_isGridView),
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildItemsList(itemProvider),
          _buildCategoriesList(itemProvider),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (_tabController.index == 0) {
            _showAddItemDialog();
          } else {
            _showAddCategoryDialog();
          }
        },
        icon: const Icon(Icons.add),
        label: Text(
          _tabController.index == 0 ? 'Tambah Item' : 'Tambah Kategori',
        ),
      ),
    );
  }

  Widget _buildItemsList(ItemProvider itemProvider) {
    return Column(
      children: [
        // Search and Filter
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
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
                  onChanged: itemProvider.setSearchQuery,
                ),
              ),
            ],
          ),
        ),
        // Categories Filter
        SizedBox(
          height: 40,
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
                    isSelected: itemProvider.selectedCategoryId == category.id,
                    onTap: () => itemProvider.setCategory(category.id),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        // Items
        Expanded(
          child: itemProvider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : itemProvider.filteredItems.isEmpty
              ? EmptyState(
                  icon: Icons.inventory_2_outlined,
                  title: 'Belum Ada Item',
                  subtitle: 'Tambahkan item pertama Anda',
                  buttonText: 'Tambah Item',
                  onButtonPressed: _showAddItemDialog,
                )
              : RefreshIndicator(
                  onRefresh: _loadItems,
                  child: _isGridView
                      ? GridView.builder(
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
                              onTap: () => _showItemDetails(item),
                              onLongPress: () => _showItemOptions(item),
                            );
                          },
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: itemProvider.filteredItems.length,
                          itemBuilder: (context, index) {
                            final item = itemProvider.filteredItems[index];
                            return ItemCard(
                              item: item,
                              isGridView: false,
                              onTap: () => _showItemDetails(item),
                              onLongPress: () => _showItemOptions(item),
                            );
                          },
                        ),
                ),
        ),
      ],
    );
  }

  Widget _buildCategoriesList(ItemProvider itemProvider) {
    if (itemProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (itemProvider.categories.isEmpty) {
      return EmptyState(
        icon: Icons.category_outlined,
        title: 'Belum Ada Kategori',
        subtitle: 'Tambahkan kategori untuk mengorganisir item',
        buttonText: 'Tambah Kategori',
        onButtonPressed: _showAddCategoryDialog,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: itemProvider.categories.length,
      itemBuilder: (context, index) {
        final category = itemProvider.categories[index];
        final itemCount = itemProvider.items
            .where((i) => i.categoryId == category.id)
            .length;

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
              child: const Icon(Icons.folder, color: AppTheme.primaryColor),
            ),
            title: Text(category.name),
            subtitle: Text('$itemCount item'),
            trailing: PopupMenuButton(
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit),
                      SizedBox(width: 8),
                      Text('Edit'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Hapus', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
              onSelected: (value) {
                if (value == 'edit') {
                  _showEditCategoryDialog(category);
                } else if (value == 'delete') {
                  _confirmDeleteCategory(category);
                }
              },
            ),
            onTap: () {
              itemProvider.setCategory(category.id);
              _tabController.animateTo(0);
            },
          ),
        );
      },
    );
  }

  void _showAddItemDialog() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddEditItemScreen()),
    );
  }

  void _showItemDetails(ItemModel item) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddEditItemScreen(item: item)),
    );
  }

  void _showItemOptions(ItemModel item) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit'),
              onTap: () {
                Navigator.pop(context);
                _showItemDetails(item);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Hapus', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                _confirmDeleteItem(item);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteItem(ItemModel item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Item'),
        content: Text('Yakin ingin menghapus "${item.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final itemProvider = Provider.of<ItemProvider>(
                context,
                listen: false,
              );
              itemProvider.deleteItem(item.id);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _showAddCategoryDialog() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah Kategori'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Nama Kategori'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.trim().isNotEmpty) {
                final appProvider = Provider.of<AppProvider>(
                  context,
                  listen: false,
                );
                final itemProvider = Provider.of<ItemProvider>(
                  context,
                  listen: false,
                );

                await itemProvider.createCategory(
                  storeId: appProvider.currentStore!.id,
                  name: controller.text.trim(),
                );

                if (context.mounted) Navigator.pop(context);
              }
            },
            child: const Text('Tambah'),
          ),
        ],
      ),
    );
  }

  void _showEditCategoryDialog(CategoryModel category) {
    final controller = TextEditingController(text: category.name);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Kategori'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Nama Kategori'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.trim().isNotEmpty) {
                final itemProvider = Provider.of<ItemProvider>(
                  context,
                  listen: false,
                );
                await itemProvider.updateCategory(
                  category.copyWith(name: controller.text.trim()),
                );
                if (context.mounted) Navigator.pop(context);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteCategory(CategoryModel category) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Kategori'),
        content: Text('Yakin ingin menghapus kategori "${category.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final itemProvider = Provider.of<ItemProvider>(
                context,
                listen: false,
              );
              itemProvider.deleteCategory(category.id);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}

class AddEditItemScreen extends StatefulWidget {
  final ItemModel? item;

  const AddEditItemScreen({super.key, this.item});

  @override
  State<AddEditItemScreen> createState() => _AddEditItemScreenState();
}

class _AddEditItemScreenState extends State<AddEditItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _costPriceController = TextEditingController();
  final _stockController = TextEditingController();
  final _minStockController = TextEditingController();
  final _barcodeController = TextEditingController();
  final _skuController = TextEditingController();
  final _descriptionController = TextEditingController();

  String? _selectedCategoryId;
  bool _trackStock = false;
  bool _isLoading = false;

  bool get isEditing => widget.item != null;

  @override
  void initState() {
    super.initState();
    if (widget.item != null) {
      _nameController.text = widget.item!.name;
      _priceController.text = widget.item!.price.toStringAsFixed(0);
      _costPriceController.text =
          widget.item!.costPrice?.toStringAsFixed(0) ?? '';
      _stockController.text = widget.item!.stock?.toString() ?? '';
      _minStockController.text = widget.item!.minStock?.toString() ?? '';
      _barcodeController.text = widget.item!.barcode ?? '';
      _skuController.text = widget.item!.sku ?? '';
      _descriptionController.text = widget.item!.description ?? '';
      _selectedCategoryId = widget.item!.categoryId;
      _trackStock = widget.item!.trackStock;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _costPriceController.dispose();
    _stockController.dispose();
    _minStockController.dispose();
    _barcodeController.dispose();
    _skuController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final appProvider = Provider.of<AppProvider>(context, listen: false);
      final itemProvider = Provider.of<ItemProvider>(context, listen: false);

      if (isEditing) {
        await itemProvider.updateItem(
          widget.item!.copyWith(
            name: _nameController.text.trim(),
            price: double.parse(_priceController.text),
            costPrice: _costPriceController.text.isNotEmpty
                ? double.parse(_costPriceController.text)
                : null,
            categoryId: _selectedCategoryId,
            stock: _stockController.text.isNotEmpty
                ? int.parse(_stockController.text)
                : null,
            minStock: _minStockController.text.isNotEmpty
                ? int.parse(_minStockController.text)
                : null,
            barcode: _barcodeController.text.trim(),
            sku: _skuController.text.trim(),
            description: _descriptionController.text.trim(),
            trackStock: _trackStock,
          ),
        );
      } else {
        await itemProvider.createItem(
          storeId: appProvider.currentStore!.id,
          name: _nameController.text.trim(),
          price: double.parse(_priceController.text),
          costPrice: _costPriceController.text.isNotEmpty
              ? double.parse(_costPriceController.text)
              : null,
          categoryId: _selectedCategoryId,
          stock: _stockController.text.isNotEmpty
              ? int.parse(_stockController.text)
              : null,
          minStock: _minStockController.text.isNotEmpty
              ? int.parse(_minStockController.text)
              : null,
          barcode: _barcodeController.text.trim(),
          sku: _skuController.text.trim(),
          description: _descriptionController.text.trim(),
          trackStock: _trackStock,
        );
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEditing
                  ? 'Item berhasil diperbarui'
                  : 'Item berhasil ditambahkan',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final itemProvider = Provider.of<ItemProvider>(context);

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Item' : 'Tambah Item')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            CustomTextField(
              controller: _nameController,
              label: 'Nama Item',
              hint: 'Masukkan nama item',
              validator: (v) => v?.isEmpty ?? true ? 'Nama wajib diisi' : null,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: _priceController,
                    label: 'Harga Jual',
                    hint: '0',
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if (v?.isEmpty ?? true) return 'Harga wajib diisi';
                      if (double.tryParse(v!) == null)
                        return 'Harga tidak valid';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomTextField(
                    controller: _costPriceController,
                    label: 'Harga Modal (Opsional)',
                    hint: '0',
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedCategoryId,
              decoration: const InputDecoration(labelText: 'Kategori'),
              items: [
                const DropdownMenuItem(
                  value: null,
                  child: Text('Tanpa Kategori'),
                ),
                ...itemProvider.categories.map(
                  (c) => DropdownMenuItem(value: c.id, child: Text(c.name)),
                ),
              ],
              onChanged: (value) => setState(() => _selectedCategoryId = value),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: _barcodeController,
                    label: 'Barcode (Opsional)',
                    hint: 'Scan atau ketik barcode',
                  ),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: IconButton(
                    icon: const Icon(Icons.qr_code_scanner),
                    onPressed: () {
                      // TODO: Open barcode scanner
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: _skuController,
              label: 'SKU (Opsional)',
              hint: 'Kode produk',
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Lacak Stok'),
              subtitle: const Text('Aktifkan untuk mengelola stok item ini'),
              value: _trackStock,
              onChanged: (value) => setState(() => _trackStock = value),
              contentPadding: EdgeInsets.zero,
            ),
            if (_trackStock) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _stockController,
                      label: 'Stok Saat Ini',
                      hint: '0',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomTextField(
                      controller: _minStockController,
                      label: 'Stok Minimum',
                      hint: '0',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            CustomTextField(
              controller: _descriptionController,
              label: 'Deskripsi (Opsional)',
              hint: 'Deskripsi item',
              maxLines: 3,
            ),
            const SizedBox(height: 32),
            CustomButton(
              text: isEditing ? 'Simpan Perubahan' : 'Tambah Item',
              onPressed: _save,
              isLoading: _isLoading,
            ),
          ],
        ),
      ),
    );
  }
}
