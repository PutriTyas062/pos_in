# POS Universal - Aplikasi Point of Sale untuk Semua Jenis Usaha

Aplikasi POS (Point of Sale) lengkap yang mendukung berbagai jenis usaha dengan **Guest Mode** (tanpa login), fitur offline-first, multi-business, dan sinkronisasi cloud opsional menggunakan Supabase.

## 🚀 Fitur Utama

### ⚡ Guest Mode (Tanpa Login)
- ✅ **Langsung pakai** - Tanpa registrasi atau login
- ✅ Isi nama usaha, langsung mulai transaksi
- ✅ Data tersimpan di perangkat (SQLite)
- ✅ Login/Backup opsional di menu pengaturan
- ✅ Tutorial 3 langkah saat pertama buka

### 🌐 Backup Cloud (Opsional)
Hubungkan akun nanti jika Anda ingin:
- ✅ Backup data ke cloud
- ✅ Akses dari banyak perangkat
- ✅ Multi kasir / karyawan
- ✅ Sinkronisasi otomatis
- ✅ Dashboard web

### Multi-Business Support
- ✅ Satu akun dapat mengelola banyak bisnis
- ✅ Setiap bisnis dapat memiliki banyak toko/cabang
- ✅ Jenis usaha: Toko, Cafe, Jasa, Laundry, Lainnya

### Offline-First
- ✅ Bekerja tanpa koneksi internet
- ✅ Database lokal SQLite
- ✅ Sinkronisasi otomatis saat online (jika sudah login)
- ✅ Indikator status online/offline

### Manajemen Item
- ✅ Tambah/Edit/Hapus item
- ✅ Kategori item
- ✅ Tracking stok otomatis
- ✅ Barcode scanner
- ✅ SKU dan harga modal
- ✅ Alert stok minimum

### Transaksi/Kasir
- ✅ Interface kasir yang mudah
- ✅ Pencarian item cepat
- ✅ Scan barcode
- ✅ Diskon per transaksi
- ✅ Pajak otomatis
- ✅ Multiple metode pembayaran (Tunai, QRIS, Transfer)
- ✅ Hitung kembalian otomatis

### Laporan
- ✅ Laporan harian
- ✅ Laporan bulanan
- ✅ Item terlaris
- ✅ Grafik pendapatan
- ✅ Breakdown per kategori
- ✅ Analisis metode pembayaran

### Thermal Printer
- ✅ Cetak struk ke printer thermal Bluetooth
- ✅ Scan dan hubungkan printer
- ✅ Template struk customizable
- ✅ Test print

### Lainnya
- ✅ Manajemen karyawan dengan role
- ✅ Manajemen pelanggan
- ✅ Export laporan PDF
- ✅ Share struk via WhatsApp
- ✅ Material Design 3
- ✅ Responsif untuk berbagai ukuran layar

## 🛠️ Teknologi

- **Flutter** - Framework UI cross-platform
- **Supabase** - Backend as a Service
- **SQLite** - Database lokal untuk offline
- **Provider** - State management
- **Connectivity Plus** - Deteksi koneksi
- **Mobile Scanner** - Barcode scanning
- **Flutter Blue Plus** - Bluetooth thermal printer
- **PDF & Printing** - Generate dan cetak struk

## 📋 Persyaratan

- Flutter SDK ^3.9.2
- Dart SDK ^3.9.2
- Android Studio / VS Code
- Android SDK (untuk Android)
- Xcode (untuk iOS)

## 🔧 Instalasi

1. Clone repository:
```bash
git clone <repository-url>
cd pos_in
```

2. Install dependencies:
```bash
flutter pub get
```

3. **Jalankan tanpa Supabase (Guest Mode)**:
```bash
flutter run
```
   Aplikasi akan berjalan dengan mode lokal. Data tersimpan di SQLite.

4. **Setup Supabase (Opsional - untuk Cloud Backup)**:
   - Buat project di [Supabase](https://supabase.com)
   - Copy URL dan Anon Key
   - Buka `lib/config/supabase_config.dart`
   - Ganti `YOUR_SUPABASE_URL` dan `YOUR_SUPABASE_ANON_KEY`
   - Jalankan SQL schema yang ada di file tersebut di Supabase SQL Editor

## 📖 Cara Pakai

### First Time Setup (3 Langkah)
1. **Buka Aplikasi** - Lihat tutorial singkat (bisa di-skip)
2. **Isi Nama Usaha** - Contoh: "Warung Makan Barokah"
3. **Selesai** - Langsung masuk dashboard dan mulai transaksi!

### Hubungkan Akun (Opsio
│   ├── onboarding/     # Tutorial & Quick Setup
│   ├── auth/           # Login, Register (optional)
│   ├── business/       # Business selection, creation
│   ├── home/           # Dashboard
│   ├── transaction/    # Kasir/Transaksi
│   ├── items/          # Manajemen item
│   ├── reports/        # Laporan
│   └── settings/       # Pengaturan
├── widgets/             # Reusable widgets
└── utils/              # Helper functions
```

## 🎯 Prinsip Design

### 1. Guest Mode First
- Tanpa email, password, OTP
- User langsung bisa pakai
- Login ditawarkan saat butuh backup/sync

### 2. Netral terhadap Jenis Usaha
Gunakan istilah umum: **Item**, **Kategori**, **Transaksi**, **Customer**

Dengan begitu:
- Warung → item = makanan
- Laundry → item = paket cuci
- Salon → item = layanan potong rambut
- Bengkel → item = jasa servis

### 3. Ringan & Cepat
- Ukuran aplikasi minimal
- UI bersih & modern
- Performa optimal
- Tutorial singkat 3 langkah/
├── config/              # Konfigurasi app (theme, constants, supabase)
├── models/              # Data models
├── services/            # Business logic & API services
├── providers/           # State management
├── screens/             # UI screens
│   ├── auth/           # Login, Register
│   ├── business/       # Business selection, creation
│   ├── home/           # Dashboard
│   ├── transaction/    # Kasir/Transaksi
│   ├── items/          # Manajemen item
│   ├── reports/        # Laporan
│   └── settings/       # Pengaturan
├── widgets/             # Reusable widgets
└── utils/              # Helper functions
```

## 🗃️ Database Schema (Supabase)

Aplikasi menggunakan 10 tabel utama:
- `users` - Data pengguna
- `businesses` - Data bisnis
- `stores` - Toko/cabang
- `employees` - Karyawan
- `categories` - Kategori item
- `items` - Item/produk/jasa
- `customers` - Data pelanggan
- `transactions` - Transaksi penjualan
- `transaction_items` - Detail item per transaksi
- `sync_log` - Log sinkronisasi

SQL schema lengkap ada di `lib/config/supabase_config.dart`

## 🔐 Security

- Row Level Security (RLS) enabled di semua tabel
- User hanya bisa akses data bisnis mereka sendiri
- Password di-hash dengan Supabase Auth
- API keys disimpan di environment config

## 📱 Platform Support

- ✅ Android
- ✅ iOS
- ⚠️ Web (Limited - no barcode scanner & bluetooth)
- ⚠️ Desktop (Limited - no barcode scanner & bluetooth)

## 🤝 Kontribusi

Kontribusi sangat diterima! Silakan:
1. Fork repository
2. Buat branch feature (`git checkout -b feature/AmazingFeature`)
3. Commit changes (`git commit -m 'Add some AmazingFeature'`)
4. Push ke branch (`git push origin feature/AmazingFeature`)
5. Buat Pull Request

## 📄 License

Distributed under the MIT License.

## 🙏 Acknowledgments

- Flutter Team
- Supabase Team
- All open source contributors

## 📞 Support

Untuk pertanyaan dan dukungan, silakan buat issue di repository ini.

---

**POS Universal** - Solusi POS untuk semua jenis usaha Anda! 🚀
