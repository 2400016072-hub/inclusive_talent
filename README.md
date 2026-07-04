# Inclusive Talent Pool 📱

Aplikasi mobile **bursa kerja inklusif** (Flutter) yang menghubungkan talenta
penyandang disabilitas dengan perusahaan yang menyediakan lingkungan kerja
inklusif. Backend menggunakan **MockAPI**.

Sesuai konsep dokumen (SDGs 8 – Pertumbuhan Ekonomi): pencatatan profil talenta,
info lowongan, dan promosi perusahaan inklusif.

---

## ✨ Fitur

- **Login & Registrasi** pengguna (data tersimpan di MockAPI `/users`)
- **Sesi tersimpan** (auto-login) menggunakan `shared_preferences`
- **Daftar Lowongan / Perusahaan** dari MockAPI `/company` + pencarian
- **Detail Perusahaan** + tombol lamar
- **Daftar Talenta Disabilitas** dari `/users` + pencarian
- **Profil & Edit Profil** (update ke MockAPI)
- UI rapi Material 3, tema biru inklusif

---

## 🔌 Backend (MockAPI)

| Resource   | Endpoint |
|------------|----------|
| Perusahaan | `https://6a476626abfcbaade1185890.mockapi.io/company` |
| Pengguna   | `https://6a476626abfcbaade1185890.mockapi.io/users`   |

Dikonfigurasi di `lib/services/api_service.dart` (`baseUrl`).

---

## 🗂️ Struktur Project

```
lib/
├── main.dart                  # Entry point + Provider
├── models/
│   ├── user.dart              # Model pengguna
│   └── company.dart           # Model perusahaan
├── services/
│   └── api_service.dart       # Semua request ke MockAPI (GET/POST/PUT)
├── providers/
│   └── auth_provider.dart     # State auth (login, register, logout, session)
├── utils/
│   └── theme.dart             # Design system / tema aplikasi
├── widgets/
│   └── network_avatar.dart    # Avatar dengan fallback
└── screens/
    ├── splash_screen.dart
    ├── login_screen.dart
    ├── register_screen.dart
    ├── home_shell.dart        # Bottom navigation
    ├── jobs_screen.dart       # Daftar perusahaan/lowongan
    ├── company_detail_screen.dart
    ├── talents_screen.dart    # Daftar talenta
    ├── profile_screen.dart
    └── edit_profile_screen.dart
```

---

## 🚀 Cara Menjalankan (CMD / Terminal)

> Wajib sudah terpasang **Flutter SDK** (>= 3.0). Cek dengan `flutter doctor`.
> Jika belum: https://docs.flutter.dev/get-started/install

1. **Ekstrak** zip ini, lalu masuk ke foldernya:
   ```bash
   cd inclusive_talent_pool
   ```

2. **Buat folder platform** (android/ios/web) — hanya sekali:
   ```bash
   flutter create .
   ```
   > Perintah ini menambahkan folder `android/`, `ios/`, `web/` tanpa menimpa
   > kode di `lib/`.

3. **Ambil dependency:**
   ```bash
   flutter pub get
   ```

4. **Jalankan aplikasi:**
   ```bash
   flutter run
   ```
   Pilih device (emulator Android / Chrome / HP). Untuk web langsung:
   ```bash
   flutter run -d chrome
   ```

Selesai! Aplikasi langsung terhubung ke MockAPI.

---

## 🔑 Cara Login (Demo)

Karena data pengguna berasal dari MockAPI, gunakan **email + password** salah
satu akun yang ada. Buka tab **Talenta** untuk melihat nama pengguna, atau cek
langsung endpoint `/users`. Contoh saat dokumen ini dibuat:

- Email: `wallace_leuschke5@gmail.com` — Password: `lfJkLskW9VaKAz_`

Atau tekan **Daftar** untuk membuat akun baru (otomatis tersimpan ke MockAPI).

---

## 🛠️ Troubleshooting

- **`flutter: command not found`** → Flutter belum ada di PATH. Install dulu.
- **Layar putih / data kosong** → pastikan ada koneksi internet (MockAPI online).
- **Error build Android** → jalankan `flutter doctor` dan ikuti saran yang muncul.
