import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../providers/app_provider.dart';
import '../../services/printer_service.dart';
import '../../services/sync_service.dart';
import '../business/select_business_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final PrinterService _printerService = PrinterService();
  final SyncService _syncService = SyncService();

  bool _isSyncing = false;
  DateTime? _lastSyncTime;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    // Load last sync time from preferences
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        children: [
          // Guest Mode Alert
          if (appProvider.isGuestMode)
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.cloud_off, color: Colors.orange[700]),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Mode Lokal',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.orange[900],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Data tersimpan di perangkat ini',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.orange[800],
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: _showConnectAccountDialog,
                    child: const Text('Hubungkan'),
                  ),
                ],
              ),
            ),
          // Profile Section
          if (!appProvider.isGuestMode)
            _buildSection('Akun', [
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppTheme.primaryColor,
                  child: Text(
                    appProvider.currentUser?.name
                            .substring(0, 1)
                            .toUpperCase() ??
                        'U',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                title: Text(appProvider.currentUser?.name ?? 'User'),
                subtitle: Text(appProvider.currentUser?.email ?? ''),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showProfileSettings(),
              ),
            ]),
          // Backup/Sync Section (for guest mode)
          if (appProvider.isGuestMode)
            _buildSection('Backup & Sinkronisasi', [
              ListTile(
                leading: const Icon(
                  Icons.cloud_upload,
                  color: AppTheme.primaryColor,
                ),
                title: const Text('Hubungkan Akun'),
                subtitle: const Text('Backup data ke cloud'),
                trailing: const Icon(Icons.chevron_right),
                onTap: _showConnectAccountDialog,
              ),
            ]),
          // Business Section
          _buildSection('Bisnis', [
            ListTile(
              leading: Icon(
                AppTheme.businessIcons[appProvider.currentBusiness?.type] ??
                    Icons.store,
                color:
                    AppTheme.businessColors[appProvider
                        .currentBusiness
                        ?.type] ??
                    AppTheme.primaryColor,
              ),
              title: Text(appProvider.currentBusiness?.name ?? 'Pilih Bisnis'),
              subtitle: appProvider.currentStore != null
                  ? Text(appProvider.currentStore!.name)
                  : null,
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SelectBusinessScreen(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit Profil Bisnis'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showBusinessProfile(),
            ),
            ListTile(
              leading: const Icon(Icons.group),
              title: const Text('Kelola Karyawan'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showEmployeeManagement(),
            ),
          ]),
          // Transaction Settings
          _buildSection('Transaksi', [
            ListTile(
              leading: const Icon(Icons.percent),
              title: const Text('Pajak Default'),
              subtitle: const Text('0%'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showTaxSettings(),
            ),
            ListTile(
              leading: const Icon(Icons.discount),
              title: const Text('Diskon Cepat'),
              subtitle: const Text('5%, 10%, 15%, 20%'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showDiscountSettings(),
            ),
            ListTile(
              leading: const Icon(Icons.payment),
              title: const Text('Metode Pembayaran'),
              subtitle: const Text('Tunai, QRIS, Transfer'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showPaymentMethodSettings(),
            ),
          ]),
          // Printer Settings
          _buildSection('Printer', [
            ListTile(
              leading: Icon(
                _printerService.isConnected
                    ? Icons.print
                    : Icons.print_disabled,
                color: _printerService.isConnected ? Colors.green : Colors.grey,
              ),
              title: const Text('Printer Thermal'),
              subtitle: Text(
                _printerService.isConnected ? 'Terhubung' : 'Tidak terhubung',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showPrinterSettings(),
            ),
            ListTile(
              leading: const Icon(Icons.receipt),
              title: const Text('Template Struk'),
              subtitle: const Text('Default'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showReceiptSettings(),
            ),
          ]),
          // Sync Settings
          _buildSection('Sinkronisasi', [
            ListTile(
              leading: Icon(
                appProvider.isOnline ? Icons.cloud_done : Icons.cloud_off,
                color: appProvider.isOnline ? Colors.green : Colors.grey,
              ),
              title: const Text('Status Koneksi'),
              subtitle: Text(appProvider.isOnline ? 'Online' : 'Offline'),
            ),
            ListTile(
              leading: _isSyncing
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.sync),
              title: const Text('Sinkronisasi Manual'),
              subtitle: _lastSyncTime != null
                  ? Text('Terakhir: ${_formatTime(_lastSyncTime!)}')
                  : const Text('Belum pernah sinkronisasi'),
              onTap: _isSyncing ? null : _performSync,
            ),
            SwitchListTile(
              secondary: const Icon(Icons.sync_alt),
              title: const Text('Sinkronisasi Otomatis'),
              subtitle: const Text('Sinkronisasi saat online'),
              value: true,
              onChanged: (value) {
                // Toggle auto sync
              },
            ),
          ]),
          // App Settings
          _buildSection('Aplikasi', [
            ListTile(
              leading: const Icon(Icons.notifications),
              title: const Text('Notifikasi'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showNotificationSettings(),
            ),
            ListTile(
              leading: const Icon(Icons.palette),
              title: const Text('Tema'),
              subtitle: const Text('Light'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showThemeSettings(),
            ),
            ListTile(
              leading: const Icon(Icons.info),
              title: const Text('Tentang Aplikasi'),
              subtitle: const Text('Versi 1.0.0'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showAbout(),
            ),
          ]),
          // Logout
          _buildSection('', [
            if (appProvider.isGuestMode)
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text(
                  'Hapus Semua Data',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () => _confirmClearData(),
              )
            else
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text(
                  'Keluar',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () => _confirmLogout(),
              ),
          ]),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
          ),
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(children: children),
        ),
      ],
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour}:${time.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _performSync() async {
    setState(() => _isSyncing = true);

    try {
      final appProvider = Provider.of<AppProvider>(context, listen: false);
      await _syncService.syncData(appProvider.currentUser!.id);
      setState(() => _lastSyncTime = DateTime.now());

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sinkronisasi berhasil'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Sinkronisasi gagal: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSyncing = false);
      }
    }
  }

  void _showProfileSettings() {
    // Navigate to profile settings
  }

  void _showBusinessProfile() {
    // Navigate to business profile
  }

  void _showEmployeeManagement() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EmployeeManagementScreen()),
    );
  }

  void _showTaxSettings() {
    showDialog(
      context: context,
      builder: (context) {
        final controller = TextEditingController(text: '0');
        return AlertDialog(
          title: const Text('Pajak Default'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Persentase Pajak',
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
                // Save tax setting
                Navigator.pop(context);
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  void _showDiscountSettings() {
    // Show discount presets settings
  }

  void _showPaymentMethodSettings() {
    // Show payment method settings
  }

  void _showPrinterSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PrinterSettingsScreen()),
    );
  }

  void _showReceiptSettings() {
    // Show receipt template settings
  }

  void _showNotificationSettings() {
    // Show notification settings
  }

  void _showThemeSettings() {
    // Show theme settings
  }

  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'POS Universal',
      applicationVersion: '1.0.0',
      applicationLegalese: '© 2024 POS Universal',
      children: [
        const SizedBox(height: 16),
        const Text('Aplikasi POS untuk semua jenis usaha'),
      ],
    );
  }

  void _showConnectAccountDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hubungkan Akun'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Dengan menghubungkan akun, Anda dapat:'),
            const SizedBox(height: 12),
            _buildBenefitItem('Backup data ke cloud'),
            _buildBenefitItem('Akses dari banyak perangkat'),
            _buildBenefitItem('Multi kasir / karyawan'),
            _buildBenefitItem('Sinkronisasi otomatis'),
            _buildBenefitItem('Dashboard web'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Nanti Saja'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/register');
            },
            child: const Text('Daftar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/login');
            },
            child: const Text('Login'),
          ),
        ],
      ),
    );
  }

  Widget _buildBenefitItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  void _confirmClearData() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Semua Data?'),
        content: const Text(
          'Semua data akan dihapus permanen dari perangkat ini. '
          'Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              // TODO: Clear all local data
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Data berhasil dihapus')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar'),
        content: const Text('Yakin ingin keluar dari aplikasi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final appProvider = Provider.of<AppProvider>(
                context,
                listen: false,
              );
              appProvider.logout();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                  (route) => false,
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }
}

class PrinterSettingsScreen extends StatefulWidget {
  const PrinterSettingsScreen({super.key});

  @override
  State<PrinterSettingsScreen> createState() => _PrinterSettingsScreenState();
}

class _PrinterSettingsScreenState extends State<PrinterSettingsScreen> {
  final PrinterService _printerService = PrinterService();
  List<Map<String, dynamic>> _devices = [];
  bool _isScanning = false;

  @override
  void initState() {
    super.initState();
    _scanDevices();
  }

  Future<void> _scanDevices() async {
    setState(() => _isScanning = true);

    try {
      _devices = await _printerService.scanDevices();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal scan: $e')));
      }
    }

    setState(() => _isScanning = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan Printer'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isScanning ? null : _scanDevices,
          ),
        ],
      ),
      body: Column(
        children: [
          // Current Printer
          Card(
            margin: const EdgeInsets.all(16),
            child: ListTile(
              leading: Icon(
                _printerService.isConnected
                    ? Icons.print
                    : Icons.print_disabled,
                color: _printerService.isConnected ? Colors.green : Colors.grey,
              ),
              title: Text(
                _printerService.isConnected
                    ? 'Printer Terhubung'
                    : 'Tidak ada printer',
              ),
              trailing: _printerService.isConnected
                  ? TextButton(
                      onPressed: () {
                        _printerService.disconnect();
                        setState(() {});
                      },
                      child: const Text('Putuskan'),
                    )
                  : null,
            ),
          ),
          // Available Devices
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Text(
                  'Perangkat Tersedia',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                if (_isScanning)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _devices.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.bluetooth_searching,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _isScanning
                              ? 'Mencari perangkat...'
                              : 'Tidak ada perangkat ditemukan',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _devices.length,
                    itemBuilder: (context, index) {
                      final device = _devices[index];
                      return ListTile(
                        leading: const Icon(Icons.bluetooth),
                        title: Text(device['name'] ?? 'Unknown'),
                        subtitle: Text(device['address'] ?? ''),
                        trailing: ElevatedButton(
                          onPressed: () async {
                            try {
                              await _printerService.connect(device['address']);
                              setState(() {});
                              if (mounted) {
                                // ignore: use_build_context_synchronously
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Printer terhubung'),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              }
                            } catch (e) {
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Gagal menghubungkan: $e'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            }
                          },
                          child: const Text('Hubungkan'),
                        ),
                      );
                    },
                  ),
          ),
          // Test Print
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _printerService.isConnected
                      ? () async {
                          try {
                            await _printerService.testPrint();
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Test print berhasil'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Test print gagal: $e'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          }
                        }
                      : null,
                  icon: const Icon(Icons.print),
                  label: const Text('Test Print'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class EmployeeManagementScreen extends StatefulWidget {
  const EmployeeManagementScreen({super.key});

  @override
  State<EmployeeManagementScreen> createState() =>
      _EmployeeManagementScreenState();
}

class _EmployeeManagementScreenState extends State<EmployeeManagementScreen> {
  // TODO: Load employees from service

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Karyawan')),
      body: const Center(child: Text('Daftar karyawan akan muncul di sini')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Add employee
        },
        icon: const Icon(Icons.person_add),
        label: const Text('Tambah Karyawan'),
      ),
    );
  }
}
