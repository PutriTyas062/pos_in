import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../config/app_constants.dart';
import '../../providers/app_provider.dart';
import '../../widgets/common_widgets.dart';
import 'select_business_screen.dart';

class CreateBusinessScreen extends StatefulWidget {
  const CreateBusinessScreen({super.key});

  @override
  State<CreateBusinessScreen> createState() => _CreateBusinessScreenState();
}

class _CreateBusinessScreenState extends State<CreateBusinessScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();

  String? _selectedType;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _createBusiness() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih jenis usaha'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final appProvider = Provider.of<AppProvider>(context, listen: false);
      await appProvider.createBusiness(
        name: _nameController.text.trim(),
        type: _selectedType!,
        address: _addressController.text.trim(),
        phone: _phoneController.text.trim(),
      );

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const SelectBusinessScreen()),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal membuat usaha: ${e.toString()}'),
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
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Usaha Baru')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Business Type Selection
            const Text(
              'Pilih Jenis Usaha',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.5,
              ),
              itemCount: AppConstants.businessTypes.length,
              itemBuilder: (context, index) {
                final type = AppConstants.businessTypes[index];
                final isSelected = _selectedType == type['id'];
                final color =
                    AppTheme.businessColors[type['id']] ??
                    AppTheme.primaryColor;
                final icon = AppTheme.businessIcons[type['id']] ?? Icons.store;

                return InkWell(
                  onTap: () {
                    setState(() => _selectedType = type['id'] as String);
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? color.withValues(alpha: 0.1)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? color : Colors.grey[300]!,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          icon,
                          size: 32,
                          color: isSelected ? color : Colors.grey[600],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          type['name'] as String,
                          style: TextStyle(
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.normal,
                            color: isSelected ? color : Colors.grey[700],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 32),
            // Business Name
            CustomTextField(
              controller: _nameController,
              label: 'Nama Usaha',
              hint: 'Contoh: Toko Makmur, Cafe Sejahtera',
              prefixIcon: Icons.store_outlined,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Nama usaha wajib diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            // Address
            CustomTextField(
              controller: _addressController,
              label: 'Alamat (Opsional)',
              hint: 'Masukkan alamat usaha',
              prefixIcon: Icons.location_on_outlined,
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            // Phone
            CustomTextField(
              controller: _phoneController,
              label: 'Nomor Telepon (Opsional)',
              hint: 'Contoh: 08123456789',
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 32),
            // Create Button
            CustomButton(
              text: 'Buat Usaha',
              onPressed: _createBusiness,
              isLoading: _isLoading,
            ),
          ],
        ),
      ),
    );
  }
}
