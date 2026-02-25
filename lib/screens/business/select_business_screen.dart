import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../config/app_constants.dart';
import '../../providers/app_provider.dart';
import '../../widgets/common_widgets.dart';
import 'create_business_screen.dart';
import '../main/main_screen.dart';

class SelectBusinessScreen extends StatefulWidget {
  const SelectBusinessScreen({super.key});

  @override
  State<SelectBusinessScreen> createState() => _SelectBusinessScreenState();
}

class _SelectBusinessScreenState extends State<SelectBusinessScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    await appProvider.loadUserData();

    // If user has only one business with one store, go directly to main
    if (appProvider.businesses.length == 1 && appProvider.stores.length == 1) {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MainScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilih Usaha'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CreateBusinessScreen()),
              );
            },
            tooltip: 'Tambah Usaha Baru',
          ),
        ],
      ),
      body: Consumer<AppProvider>(
        builder: (context, appProvider, _) {
          if (appProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (appProvider.businesses.isEmpty) {
            return EmptyState(
              icon: Icons.store_outlined,
              title: 'Belum Ada Usaha',
              subtitle:
                  'Buat usaha pertama Anda untuk mulai menggunakan aplikasi',
              buttonText: 'Buat Usaha',
              onButtonPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CreateBusinessScreen(),
                  ),
                );
              },
            );
          }

          return RefreshIndicator(
            onRefresh: _loadData,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: appProvider.businesses.length,
              itemBuilder: (context, index) {
                final business = appProvider.businesses[index];
                final businessType = AppConstants.businessTypes.firstWhere(
                  (t) => t['id'] == business.type,
                  orElse: () => AppConstants.businessTypes.last,
                );
                final color =
                    AppTheme.businessColors[business.type] ??
                    AppTheme.primaryColor;
                final icon =
                    AppTheme.businessIcons[business.type] ?? Icons.store;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    onTap: () async {
                      await appProvider.selectBusiness(business);
                      if (context.mounted) {
                        if (appProvider.stores.isEmpty) {
                          // Show create store dialog
                          _showCreateStoreDialog(context);
                        } else if (appProvider.stores.length == 1) {
                          appProvider.selectStore(appProvider.stores.first);
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const MainScreen(),
                            ),
                          );
                        } else {
                          // Show store selection
                          _showStoreSelection(context);
                        }
                      }
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(icon, color: color, size: 32),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  business.name,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  businessType['name'] as String,
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 14,
                                  ),
                                ),
                                if (business.address != null) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    business.address!,
                                    style: TextStyle(
                                      color: Colors.grey[500],
                                      fontSize: 12,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  void _showStoreSelection(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context, listen: false);

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Pilih Toko/Cabang',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TextButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _showCreateStoreDialog(context);
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Tambah'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...appProvider.stores.map(
              (store) => ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                  child: const Icon(
                    Icons.storefront,
                    color: AppTheme.primaryColor,
                  ),
                ),
                title: Text(store.name),
                subtitle: store.address != null ? Text(store.address!) : null,
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  appProvider.selectStore(store);
                  Navigator.pop(context);
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const MainScreen()),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateStoreDialog(BuildContext context) {
    final nameController = TextEditingController();
    final addressController = TextEditingController();
    final phoneController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Buat Toko/Cabang'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextField(
                controller: nameController,
                label: 'Nama Toko',
                hint: 'Contoh: Cabang Pusat',
                validator: (v) =>
                    v?.isEmpty ?? true ? 'Nama wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: addressController,
                label: 'Alamat (Opsional)',
                hint: 'Masukkan alamat toko',
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: phoneController,
                label: 'Telepon (Opsional)',
                hint: 'Contoh: 08123456789',
                keyboardType: TextInputType.phone,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final appProvider = Provider.of<AppProvider>(
                  context,
                  listen: false,
                );
                final store = await appProvider.createStore(
                  name: nameController.text.trim(),
                  address: addressController.text.trim(),
                  phone: phoneController.text.trim(),
                );
                appProvider.selectStore(store);
                if (context.mounted) {
                  Navigator.pop(context);
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const MainScreen()),
                  );
                }
              }
            },
            child: const Text('Buat'),
          ),
        ],
      ),
    );
  }
}
