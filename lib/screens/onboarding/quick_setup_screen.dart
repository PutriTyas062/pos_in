import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../config/app_theme.dart';
import '../../config/app_constants.dart';
import '../../providers/app_provider.dart';
import '../../services/database_service.dart';
import '../../models/business_model.dart';
import '../../models/store_model.dart';
import '../main/main_screen.dart';

class QuickSetupScreen extends StatefulWidget {
  const QuickSetupScreen({super.key});

  @override
  State<QuickSetupScreen> createState() => _QuickSetupScreenState();
}

class _QuickSetupScreenState extends State<QuickSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _businessNameController = TextEditingController();
  String _selectedBusinessType = 'lainnya';
  bool _isLoading = false;

  @override
  void dispose() {
    _businessNameController.dispose();
    super.dispose();
  }

  Future<void> _completeSetup() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final uuid = const Uuid();
      final db = DatabaseService();
      final appProvider = Provider.of<AppProvider>(context, listen: false);

      // Generate local UUIDs
      final businessId = uuid.v4();
      final storeId = uuid.v4();
      final userId = uuid.v4();

      // Create guest user (local only)
      await db.database.then(
        (db) => db.insert('users', {
          'id': userId,
          'email': 'guest@local',
          'name': 'Guest User',
          'phone': '',
          'created_at': DateTime.now().toIso8601String(),
          'updated_at': DateTime.now().toIso8601String(),
          'synced': 0,
        }),
      );

      // Create business (local only)
      final business = BusinessModel(
        id: businessId,
        userId: userId,
        name: _businessNameController.text.trim(),
        type: _selectedBusinessType,
        address: '',
        phone: '',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        synced: false,
      );

      await db.database.then(
        (db) => db.insert('businesses', business.toJson()),
      );

      // Create default store
      final store = StoreModel(
        id: storeId,
        businessId: businessId,
        name: 'Toko Utama',
        address: '',
        phone: '',
        isActive: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        synced: false,
      );

      await db.database.then((db) => db.insert('stores', store.toJson()));

      // Create default categories based on business type
      await _createDefaultCategories(storeId, _selectedBusinessType);

      // Set as current business
      await appProvider.setCurrentBusinessAndStore(business, store);

      // Mark as guest mode
      await appProvider.setGuestMode(true);

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MainScreen()),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyiapkan aplikasi: $e'),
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

  Future<void> _createDefaultCategories(
    String storeId,
    String businessType,
  ) async {
    final db = DatabaseService();
    final uuid = const Uuid();
    final categories = AppConstants.defaultCategories[businessType] ?? ['Umum'];

    for (int i = 0; i < categories.length; i++) {
      await db.database.then(
        (db) => db.insert('categories', {
          'id': uuid.v4(),
          'store_id': storeId,
          'name': categories[i],
          'sort_order': i,
          'created_at': DateTime.now().toIso8601String(),
          'updated_at': DateTime.now().toIso8601String(),
          'synced': 0,
        }),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 32),
                // Icon
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.store,
                      size: 64,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                // Title
                const Text(
                  'Atur Nama Usaha',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Mulai kelola bisnis Anda dalam hitungan detik',
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                ),
                const SizedBox(height: 32),
                // Business Name
                TextFormField(
                  controller: _businessNameController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Usaha',
                    hintText: 'Contoh: Warung Makan Barokah',
                    prefixIcon: Icon(Icons.business),
                  ),
                  validator: (v) =>
                      v?.isEmpty ?? true ? 'Nama usaha wajib diisi' : null,
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: 24),
                // Business Type (Optional)
                const Text(
                  'Jenis Usaha (Opsional)',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildBusinessTypeChip('toko', 'Toko', Icons.store),
                    _buildBusinessTypeChip('cafe', 'Cafe', Icons.restaurant),
                    _buildBusinessTypeChip('jasa', 'Jasa', Icons.build),
                    _buildBusinessTypeChip(
                      'laundry',
                      'Laundry',
                      Icons.local_laundry_service,
                    ),
                    _buildBusinessTypeChip(
                      'lainnya',
                      'Lainnya',
                      Icons.more_horiz,
                    ),
                  ],
                ),
                const SizedBox(height: 48),
                // Continue Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _completeSetup,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Selesai & Masuk',
                            style: TextStyle(fontSize: 16),
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                // Info
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue[700]),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Data tersimpan di perangkat Anda. Hubungkan akun nanti untuk backup cloud.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blue[900],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBusinessTypeChip(String id, String label, IconData icon) {
    final isSelected = _selectedBusinessType == id;
    return FilterChip(
      selected: isSelected,
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [Icon(icon, size: 18), const SizedBox(width: 6), Text(label)],
      ),
      onSelected: (_) => setState(() => _selectedBusinessType = id),
      backgroundColor: Colors.grey[100],
      selectedColor: AppTheme.primaryColor.withValues(alpha: 0.2),
    );
  }
}
