# KampusLapor Mobile 📱
Flutter app untuk pelaporan kerusakan fasilitas kampus.
Menggunakan **backend Supabase yang sama** dengan versi web.

---

## 🗂️ Struktur File

```
lib/
├── main.dart                        ← Entry point + auth gate
├── utils/
│   └── constants.dart               ← Supabase URL, warna, dll
├── models/
│   └── models.dart                  ← Profile, Report, Category, dll
├── services/
│   ├── supabase_service.dart        ← Auth, CRUD laporan, upload foto
│   ├── location_service.dart        ← GPS (platform-specific)
│   └── biometric_service.dart       ← Biometric auth (platform-specific)
├── widgets/
│   └── widgets.dart                 ← StatusBadge, ReportCard, dll
└── screens/
    ├── login_screen.dart            ← Login + Biometric login
    ├── register_screen.dart         ← Registrasi akun
    ├── dashboard_screen.dart        ← Daftar laporan + stats
    ├── buat_laporan_screen.dart     ← Buat laporan + KAMERA + GPS
    └── detail_laporan_screen.dart   ← Detail laporan
```

---

## 🚀 Cara Setup

### 1. Buat project Flutter baru
```bash
flutter create kampus_lapor_mobile
cd kampus_lapor_mobile
```

### 2. Salin semua file dari folder ini ke project Flutter

### 3. Tambah assets folder
```bash
mkdir -p assets/images
```

### 4. Install dependencies
```bash
flutter pub get
```

### 5. Android — tambah ke `android/build.gradle`
```gradle
// Di bagian allprojects > repositories, pastikan ada:
maven { url 'https://storage.googleapis.com/download.flutter.io' }
```

### 6. Android — minimum SDK
Di `android/app/build.gradle`:
```gradle
android {
    defaultConfig {
        minSdkVersion 21     // ← minimal 21 untuk biometrik
        targetSdkVersion 34
    }
}
```

### 7. iOS — minimum deployment target
Di `ios/Podfile`:
```ruby
platform :ios, '12.0'   # ← minimal 12.0
```

Lalu jalankan:
```bash
cd ios && pod install && cd ..
```

### 8. Jalankan app
```bash
flutter run
```

---

## ✨ Platform-Specific Features

### 📷 Kamera (Mobile-only)
- Buka kamera native HP untuk foto langsung kerusakan
- Atau pilih dari galeri (multi-select hingga 3 foto)
- File: `lib/screens/buat_laporan_screen.dart` → `_pickFromCamera()`

### 📍 GPS (Mobile-only)
- Deteksi koordinat lokasi secara otomatis
- Auto reverse-geocoding (koordinat → nama jalan)
- Koordinat disimpan ke database bersama laporan
- File: `lib/services/location_service.dart`

### 🔐 Biometric Auth (Mobile-only)
- Login dengan sidik jari / Face ID
- Otomatis muncul kalau perangkat mendukung
- File: `lib/services/biometric_service.dart`

---

## 🔗 Backend

Menggunakan **Supabase yang sama** dengan versi web:
- URL: `https://vnlahltcvpdcwdcdaxta.supabase.co`
- Tables: `profiles`, `reports`, `categories`, `report_photos`
- Storage: `foto-laporan`
- Auth: Supabase Auth (email + password)

---

## 📋 Fitur

| Fitur | Web | Mobile |
|-------|-----|--------|
| Login / Register | ✅ | ✅ |
| Dashboard laporan | ✅ | ✅ |
| Buat laporan | ✅ | ✅ |
| Upload foto | ✅ File input | ✅ **Kamera native** |
| Lokasi | ✅ Input manual | ✅ **GPS otomatis** |
| Biometric login | ❌ | ✅ **Fingerprint/Face ID** |
| PWA / Offline | ✅ | ❌ |
| Detail laporan | ✅ | ✅ |
