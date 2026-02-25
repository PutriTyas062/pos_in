class AppConstants {
  // App Info
  static const String appName = 'POS Universal';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Aplikasi POS untuk Semua Jenis Usaha';

  // Business Types
  static const List<Map<String, dynamic>> businessTypes = [
    {
      'id': 'toko',
      'name': 'Toko / Retail',
      'description': 'Toko kelontong, minimarket, toko bangunan, dll',
      'icon': 'store',
    },
    {
      'id': 'cafe',
      'name': 'Cafe / Restoran',
      'description': 'Cafe, restoran, warung makan, dll',
      'icon': 'coffee',
    },
    {
      'id': 'jasa',
      'name': 'Jasa / Service',
      'description': 'Salon, bengkel, service elektronik, dll',
      'icon': 'handyman',
    },
    {
      'id': 'laundry',
      'name': 'Laundry',
      'description': 'Laundry kiloan, dry clean, dll',
      'icon': 'laundry',
    },
    {
      'id': 'lainnya',
      'name': 'Lainnya',
      'description': 'Jenis usaha lainnya',
      'icon': 'category',
    },
  ];

  // Payment Methods
  static const List<Map<String, dynamic>> paymentMethods = [
    {'id': 'cash', 'name': 'Tunai', 'icon': 'payments'},
    {'id': 'qr', 'name': 'QRIS', 'icon': 'qr_code'},
    {'id': 'transfer', 'name': 'Transfer', 'icon': 'account_balance'},
    {'id': 'debit', 'name': 'Kartu Debit', 'icon': 'credit_card'},
  ];

  // Employee Roles
  static const List<Map<String, dynamic>> employeeRoles = [
    {
      'id': 'owner',
      'name': 'Pemilik',
      'permissions': ['all'],
    },
    {
      'id': 'admin',
      'name': 'Admin',
      'permissions': [
        'manage_items',
        'manage_employees',
        'view_reports',
        'transactions',
      ],
    },
    {
      'id': 'kasir',
      'name': 'Kasir',
      'permissions': ['transactions', 'view_items'],
    },
  ];

  // Default Categories per Business Type
  static const Map<String, List<String>> defaultCategories = {
    'toko': [
      'Makanan',
      'Minuman',
      'Snack',
      'Kebutuhan Rumah',
      'ATK',
      'Lainnya',
    ],
    'cafe': ['Kopi', 'Non-Kopi', 'Makanan', 'Snack', 'Dessert', 'Lainnya'],
    'jasa': ['Potong Rambut', 'Creambath', 'Manicure', 'Pedicure', 'Lainnya'],
    'laundry': [
      'Cuci Kiloan',
      'Cuci Satuan',
      'Dry Clean',
      'Setrika',
      'Express',
      'Lainnya',
    ],
    'lainnya': ['Kategori 1', 'Kategori 2', 'Kategori 3', 'Lainnya'],
  };

  // Tax Settings
  static const double defaultTaxPercent = 0.0;
  static const bool taxEnabled = false;

  // Receipt Settings
  static const String defaultReceiptHeader = 'Terima kasih telah berbelanja';
  static const String defaultReceiptFooter =
      'Barang yang sudah dibeli tidak dapat dikembalikan';

  // Sync Interval (in minutes)
  static const int syncInterval = 5;

  // Date Formats
  static const String dateFormat = 'dd/MM/yyyy';
  static const String timeFormat = 'HH:mm';
  static const String dateTimeFormat = 'dd/MM/yyyy HH:mm';

  // Currency
  static const String currencySymbol = 'Rp';
  static const String currencyCode = 'IDR';
  static const String currencyLocale = 'id_ID';
}
