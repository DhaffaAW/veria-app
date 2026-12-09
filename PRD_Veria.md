# Product Requirements Document
# Veria — Aplikasi Ticketing Event

**Versi:** 1.0.0
**Tanggal:** 24 Oktober 2026
**Status:** Draft
**Platform:** Flutter (Android & iOS)
**Penulis:** Tim Produk Veria

---

## Daftar Isi

1. [Ringkasan Produk](#1-ringkasan-produk)
2. [Tujuan dan Ruang Lingkup](#2-tujuan-dan-ruang-lingkup)
3. [Pengguna dan Persona](#3-pengguna-dan-persona)
4. [Arsitektur Informasi](#4-arsitektur-informasi)
5. [Alur Fitur Utama](#5-alur-fitur-utama)
   - 5.1 Autentikasi
   - 5.2 Pemesanan Tiket
   - 5.3 Pembayaran (Simulasi)
   - 5.4 Validasi Peserta (Panitia)
6. [Spesifikasi Layar](#6-spesifikasi-layar)
7. [Desain Sistem (Design System)](#7-desain-sistem-design-system)
8. [Spesifikasi Teknis Flutter](#8-spesifikasi-teknis-flutter)
9. [Manajemen State dan Data](#9-manajemen-state-dan-data)
10. [Model Data](#10-model-data)
11. [Keamanan](#11-keamanan)
12. [Kriteria Penerimaan (Acceptance Criteria)](#12-kriteria-penerimaan-acceptance-criteria)
13. [Out of Scope](#13-out-of-scope)
14. [Glosarium](#14-glosarium)

---

## 1. Ringkasan Produk

Veria adalah aplikasi mobile ticketing event yang memungkinkan pengguna mencari event, memesan tiket, menyelesaikan pembayaran, dan menerima tiket digital dengan QR Code. Panitia event dapat memvalidasi tiket peserta langsung dari aplikasi menggunakan kamera atau input kode manual.

Tahap ini adalah **prototipe fungsional** yang mencakup seluruh alur end-to-end: pemesanan, simulasi pembayaran, penerbitan tiket digital, dan validasi QR Code oleh panitia.

---

## 2. Tujuan dan Ruang Lingkup

### Tujuan

- Memvalidasi alur pengguna dari pemilihan event hingga tiket siap dipakai.
- Membuktikan bahwa proses validasi panitia dapat berjalan tanpa koneksi payment gateway nyata.
- Menyediakan fondasi desain dan arsitektur yang dapat dikembangkan ke production.

### Ruang Lingkup Prototipe

| Fitur | Status |
|---|---|
| Login dengan Google | Included |
| Daftar dan detail event | Included |
| Pemilihan kategori dan jumlah tiket | Included |
| Form data diri pemesan | Included |
| Ringkasan order | Included |
| Simulasi pembayaran (tanpa gateway asli) | Included |
| Tiket digital dengan QR Code | Included |
| Validasi tiket oleh panitia (scan + manual) | Included |
| Payment gateway asli | Out of Scope |
| Dashboard panitia (analitik, laporan) | Out of Scope |
| Manajemen event oleh organizer | Out of Scope |
| Notifikasi push | Out of Scope |

---

## 3. Pengguna dan Persona

### 3.1 Pembeli Tiket (Buyer)

Pengguna umum yang ingin membeli dan menggunakan tiket event.

| Atribut | Deskripsi |
|---|---|
| Usia | 18–35 tahun |
| Perangkat | Android atau iOS, mid-range ke atas |
| Kebiasaan | Terbiasa berbelanja online, familiar dengan QR Code |
| Kebutuhan utama | Proses pembelian cepat, tiket mudah ditemukan kembali |

**User Story Utama:**
- Sebagai pembeli, saya ingin melihat daftar event yang tersedia agar bisa memilih yang saya minati.
- Sebagai pembeli, saya ingin mengisi data diri sekali saja agar tidak perlu mengulang di pembelian berikutnya.
- Sebagai pembeli, saya ingin mendapat tiket digital segera setelah bayar agar tidak perlu mencetak apapun.

### 3.2 Panitia / Validator

Petugas yang bertugas memvalidasi tiket peserta di pintu masuk acara.

| Atribut | Deskripsi |
|---|---|
| Perangkat | HP Android atau iOS milik pribadi/panitia |
| Kondisi pakai | Ramai, pencahayaan bervariasi, waktu terbatas per peserta |
| Kebutuhan utama | Proses scan cepat, status tiket jelas, tidak mudah error |

**User Story Utama:**
- Sebagai panitia, saya ingin memindai QR Code peserta agar tidak perlu memeriksa data secara manual.
- Sebagai panitia, saya ingin tahu apakah tiket sudah pernah digunakan agar tidak ada tiket yang dipakai dua kali.
- Sebagai panitia, saya ingin bisa input kode manual jika kamera tidak bisa membaca QR Code.

---

## 4. Arsitektur Informasi

```
Veria App
├── Onboarding / Splash
├── Autentikasi
│   └── Login dengan Google
├── Buyer Area
│   ├── Home (Daftar Event)
│   ├── Detail Event
│   ├── Pemesanan
│   │   ├── Pilih Kategori Tiket
│   │   ├── Form Data Diri
│   │   └── Ringkasan Order
│   ├── Pembayaran
│   │   ├── Pilih Metode Bayar
│   │   └── Konfirmasi Pembayaran (Simulasi)
│   ├── Tiket Saya
│   │   └── Detail Tiket + QR Code
│   └── Profil
└── Panitia Area
    ├── Login Panitia (Google, akun khusus)
    ├── Pilih Event
    ├── Scanner QR Code
    │   └── Hasil Scan (Valid / Sudah Dipakai / Tidak Terdaftar)
    └── Input Kode Manual
```

---

## 5. Alur Fitur Utama

### 5.1 Autentikasi

```
Splash Screen (1.5 detik)
    |
    └── Belum login? --> Halaman Login
                            |
                            └── Tombol "Lanjutkan dengan Google"
                                    |
                                    └── Google OAuth Flow
                                            |
                                            ├── Berhasil --> Home (Buyer) atau Panitia Area
                                            └── Gagal --> Toast error, kembali ke Login
```

**Aturan bisnis:**
- Satu akun Google bisa berperan sebagai buyer dan panitia (dibedakan dari flag role di database).
- Sesi login disimpan secara lokal; pengguna tidak perlu login ulang kecuali logout manual.
- Panitia login menggunakan akun Google yang sudah terdaftar sebagai panitia oleh admin.

---

### 5.2 Alur Pemesanan Tiket

```
Home (Daftar Event)
    |
    └── Tap event --> Detail Event
                        |
                        └── Tap "Pesan Tiket" --> Pilih Kategori Tiket
                                                    |
                                                    ├── Pilih kategori (VIP / Reguler / dst.)
                                                    ├── Atur jumlah tiket (min 1, max 10)
                                                    └── Tap "Lanjutkan" --> Form Data Diri
                                                                                |
                                                                                ├── Nama lengkap
                                                                                ├── Email
                                                                                ├── Nomor HP
                                                                                └── Tap "Lanjutkan" --> Ringkasan Order
                                                                                                            |
                                                                                                            └── Tap "Lanjut ke Pembayaran"
```

**Aturan bisnis:**
- Stok tiket ditampilkan secara real-time; tombol "Pesan Tiket" dinonaktifkan jika stok habis.
- Pengguna tidak bisa memesan lebih dari 10 tiket dalam satu transaksi.
- Data diri auto-fill dari profil Google jika tersedia, tetapi dapat diubah.
- Ringkasan order menampilkan: nama event, tanggal, kategori, jumlah, harga satuan, total, dan biaya layanan.

---

### 5.3 Alur Pembayaran (Simulasi)

```
Ringkasan Order
    |
    └── Pilih Metode Bayar
            ├── Transfer Bank (BCA, BNI, Mandiri)
            └── E-Wallet (GoPay, OVO, DANA)
                |
                └── Tap "Bayar Sekarang"
                        |
                        └── Loading 2 detik (simulasi proses)
                                |
                                └── Halaman Konfirmasi Berhasil
                                        ├── Status: "Pembayaran Berhasil"
                                        ├── Ringkasan singkat order
                                        ├── Tombol "Lihat Tiket"
                                        └── Tombol "Kembali ke Home"
```

**Aturan bisnis:**
- Tombol "Bayar Sekarang" menghasilkan transaksi dengan status `paid` secara langsung tanpa validasi gateway.
- Setiap tiket yang berhasil dibayar mendapat `ticket_code` unik (format: `VER-XXXXXX`, 6 karakter alfanumerik acak).
- QR Code di-generate dari `ticket_code` menggunakan library `qr_flutter`.
- Setelah pembayaran, status tiket tersimpan di database dan tidak bisa diubah menjadi pending kembali.

---

### 5.4 Alur Validasi Peserta (Panitia)

```
Panitia Area Home
    |
    └── Pilih Event yang Dikelola
            |
            └── Halaman Validator
                    ├── Tab: "Scan QR Code"
                    │       |
                    │       └── Kamera aktif (mobile_scanner)
                    │               |
                    │               └── QR terbaca --> Cek ke database
                    │                                       |
                    │                                       ├── VALID --> Overlay hijau, nama peserta, kategori tiket
                    │                                       │           Tiket ditandai `used`, tombol "Scan Berikutnya"
                    │                                       ├── SUDAH DIPAKAI --> Overlay kuning, info kapan dipakai
                    │                                       └── TIDAK TERDAFTAR --> Overlay merah, pesan error
                    │
                    └── Tab: "Input Kode Manual"
                            |
                            └── Field input kode tiket
                                    |
                                    └── Tap "Cek Tiket" --> Hasil sama seperti di atas
```

**Aturan bisnis:**
- Setelah tiket di-scan dan statusnya `valid`, status langsung diubah ke `used` dengan timestamp.
- Tiket dengan status `used` tidak bisa dipakai lagi; sistem menampilkan waktu pemakaian pertama.
- Panitia hanya bisa memvalidasi tiket event yang ditugaskan ke akun mereka.
- Scanner tidak otomatis menutup setelah scan; panitia tap "Scan Berikutnya" untuk reset.

---

## 6. Spesifikasi Layar

### S-01: Splash Screen

| Elemen | Spesifikasi |
|---|---|
| Logo Veria | Tengah layar, ukuran 120x120px |
| Nama aplikasi | Typography `heading1`, di bawah logo |
| Durasi | 1.5 detik, lalu navigasi otomatis |
| Background | `colorBackground` (putih/hitam sesuai tema) |

---

### S-02: Halaman Login

| Elemen | Spesifikasi |
|---|---|
| Logo + nama app | Atas, centered |
| Tagline | "Pesan tiket. Hadiri event." — `bodyLarge`, `colorTextSecondary` |
| Tombol Google | Full-width, ikon Google SVG + label "Lanjutkan dengan Google" |
| Footer | "Dengan login, Anda menyetujui Syarat dan Ketentuan kami." |

---

### S-03: Home / Daftar Event

| Elemen | Spesifikasi |
|---|---|
| AppBar | Logo Veria (kiri), ikon notifikasi + avatar (kanan) |
| Search bar | Di bawah AppBar, placeholder "Cari event..." |
| Filter kategori | Horizontal scroll chips: Semua, Musik, Olahraga, Seni, Seminar |
| Event card | Thumbnail (16:9), nama event, tanggal, lokasi, harga mulai dari Rp X |
| Layout | ListView vertical dengan card full-width |
| State kosong | Ilustrasi + teks "Belum ada event tersedia" |
| State loading | Shimmer placeholder 3 card |

**Event Card:**
```
+----------------------------------+
| [Thumbnail 16:9]                 |
+----------------------------------+
| Nama Event                       |
| Sabtu, 15 Nov 2026               |
| Balai Sidang Jakarta             |
| Mulai dari Rp 250.000            |
+----------------------------------+
```

---

### S-04: Detail Event

| Elemen | Spesifikasi |
|---|---|
| Hero image | Full-width, aspect ratio 16:9 |
| Nama event | `heading1` |
| Organizer | Nama penyelenggara, `bodySmall`, `colorTextSecondary` |
| Info row | Ikon kalender + tanggal; ikon lokasi + venue |
| Deskripsi | `bodyMedium`, collapsible jika lebih dari 4 baris |
| Kategori tiket | Daftar: nama kategori, harga, sisa stok |
| CTA | Tombol "Pesan Tiket" fixed di bottom, full-width |

---

### S-05: Pilih Kategori Tiket

| Elemen | Spesifikasi |
|---|---|
| Header | Nama event (subtitle) |
| Daftar kategori | Card per kategori: nama, harga, deskripsi singkat, stok |
| Selector jumlah | Tombol minus/plus dengan angka di tengah |
| State stok habis | Card di-grey-out, label "Habis", tombol minus/plus dinonaktifkan |
| Subtotal | Kalkulasi real-time di bagian bawah |
| CTA | "Lanjutkan" — aktif hanya jika minimal 1 tiket dipilih |

---

### S-06: Form Data Diri

| Elemen | Spesifikasi |
|---|---|
| Field Nama Lengkap | Required, auto-fill dari Google account |
| Field Email | Required, auto-fill dari Google account, validasi format |
| Field Nomor HP | Required, hanya angka, prefix +62 |
| Validasi | Inline error di bawah field saat blur |
| CTA | "Lanjutkan" — aktif jika semua field valid |

---

### S-07: Ringkasan Order

| Elemen | Spesifikasi |
|---|---|
| Nama event | `heading2` |
| Tanggal dan lokasi | `bodyMedium` |
| Data pemesan | Nama, email, HP |
| Rincian tiket | Tabel: kategori, jumlah, harga satuan, subtotal |
| Biaya layanan | 5% dari subtotal (nominal tetap untuk prototipe) |
| Total | `heading2`, bold |
| CTA | "Lanjut ke Pembayaran" |

---

### S-08: Pilih Metode Bayar

| Elemen | Spesifikasi |
|---|---|
| Grup "Transfer Bank" | BCA, BNI, Mandiri — radio button dengan logo bank |
| Grup "E-Wallet" | GoPay, OVO, DANA — radio button dengan logo |
| Total tagihan | Ditampilkan ulang di bagian bawah |
| CTA | "Bayar Sekarang" — aktif setelah metode dipilih |

---

### S-09: Konfirmasi Pembayaran Berhasil

| Elemen | Spesifikasi |
|---|---|
| Ikon sukses | Checkmark dalam lingkaran, warna `colorSuccess` |
| Judul | "Pembayaran Berhasil" — `heading1` |
| Kode order | "Order #VER-XXXXXX" — monospace |
| Ringkasan | Nama event, tanggal, kategori, jumlah |
| CTA primer | "Lihat Tiket" |
| CTA sekunder | "Kembali ke Home" |

---

### S-10: Tiket Saya (Daftar)

| Elemen | Spesifikasi |
|---|---|
| Tab | "Akan Datang" / "Selesai" |
| Tiket card | Nama event, tanggal, kategori, status badge, thumbnail kecil |
| State kosong | Teks "Belum ada tiket." + CTA ke Home |

---

### S-11: Detail Tiket (Tiket Digital)

| Elemen | Spesifikasi |
|---|---|
| Header | Nama event, tanggal, venue |
| QR Code | 220x220px, centered, border tipis |
| Kode tiket | Di bawah QR Code, format `VER-XXXXXX`, monospace, copyable |
| Data peserta | Nama, email, kategori tiket |
| Status badge | "Aktif" (hijau) / "Sudah Digunakan" (abu) |
| Tombol | "Simpan ke Galeri" (opsional, prototipe) |

---

### S-12: Panitia — Pilih Event

| Elemen | Spesifikasi |
|---|---|
| Header | "Pilih Event" |
| Daftar event | Hanya event yang ditugaskan ke akun panitia ini |
| Info event | Nama, tanggal, jumlah tiket terjual |

---

### S-13: Panitia — Validator (Scanner)

| Elemen | Spesifikasi |
|---|---|
| Header | Nama event yang sedang divalidasi |
| Tab | "Scan QR" / "Input Manual" |
| Kamera | Full-area preview dengan frame pemandu scan |
| Tab Input Manual | TextField + tombol "Cek Tiket" |
| Overlay hasil | Full-screen overlay berwarna (hijau/kuning/merah) dengan detail |

**Overlay Valid:**
```
+----------------------------------+
|                                  |
|   [Ikon centang besar]           |
|   TIKET VALID                    |
|                                  |
|   Budi Santoso                   |
|   VIP — 1 Tiket                  |
|   VER-A8B3K1                     |
|                                  |
|   [ Scan Berikutnya ]            |
|                                  |
+----------------------------------+
```

**Overlay Sudah Dipakai:**
```
+----------------------------------+
|   [Ikon seru]                    |
|   TIKET SUDAH DIGUNAKAN          |
|                                  |
|   Dipakai: 15 Nov 2026, 19:32    |
|   VER-A8B3K1                     |
|                                  |
|   [ Scan Berikutnya ]            |
+----------------------------------+
```

**Overlay Tidak Terdaftar:**
```
+----------------------------------+
|   [Ikon silang]                  |
|   TIKET TIDAK DITEMUKAN          |
|                                  |
|   Kode ini tidak terdaftar       |
|   di sistem Veria.               |
|                                  |
|   [ Scan Berikutnya ]            |
+----------------------------------+
```

---

## 7. Desain Sistem (Design System)

### 7.1 Prinsip Desain

- **Kejelasan di atas estetika.** Setiap elemen punya fungsi eksplisit; tidak ada dekorasi tanpa tujuan.
- **Hierarki informasi ketat.** Pengguna tahu ke mana harus melihat tanpa membaca semua teks.
- **Kecepatan interaksi.** CTA utama selalu accessible; tidak perlu scroll berlebihan untuk aksi kritis.
- **Konsisten di dua role.** Buyer dan panitia menggunakan komponen yang sama; hanya konteks yang berbeda.

### 7.2 Palet Warna

Referensi: desain Loket.com — clean, putih dominan, aksen satu warna kuat, teks gelap.

```dart
// Veria Color Tokens
// DILARANG: gradasi biru-ungu, neon, warna metalik/glossy

class VeriaColors {
  // Primer — merah koral, terinspirasi energi event
  static const Color primary        = Color(0xFFE8352A);
  static const Color primaryLight   = Color(0xFFFF6B5E);
  static const Color primaryDark    = Color(0xFFB71C1C);

  // Netral
  static const Color backgroundLight = Color(0xFFFFFFFF);
  static const Color backgroundDark  = Color(0xFF121212);
  static const Color surfaceLight    = Color(0xFFF5F5F5);
  static const Color surfaceDark     = Color(0xFF1E1E1E);

  static const Color textPrimary     = Color(0xFF111111);
  static const Color textSecondary   = Color(0xFF666666);
  static const Color textDisabled    = Color(0xFFBBBBBB);
  static const Color border          = Color(0xFFE0E0E0);

  // Status
  static const Color success         = Color(0xFF2E7D32);
  static const Color successBg       = Color(0xFFE8F5E9);
  static const Color warning         = Color(0xFFF57F17);
  static const Color warningBg       = Color(0xFFFFF8E1);
  static const Color error           = Color(0xFFC62828);
  static const Color errorBg         = Color(0xFFFFEBEE);
}
```

### 7.3 Tipografi

```dart
// Font: Inter (Google Fonts)
// Fallback: SF Pro (iOS), Roboto (Android)

class VeriaTextStyles {
  static const TextStyle heading1 = TextStyle(
    fontSize: 24, fontWeight: FontWeight.w700, height: 1.3,
  );
  static const TextStyle heading2 = TextStyle(
    fontSize: 20, fontWeight: FontWeight.w700, height: 1.3,
  );
  static const TextStyle heading3 = TextStyle(
    fontSize: 16, fontWeight: FontWeight.w600, height: 1.4,
  );
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16, fontWeight: FontWeight.w400, height: 1.5,
  );
  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14, fontWeight: FontWeight.w400, height: 1.5,
  );
  static const TextStyle bodySmall = TextStyle(
    fontSize: 12, fontWeight: FontWeight.w400, height: 1.4,
  );
  static const TextStyle label = TextStyle(
    fontSize: 14, fontWeight: FontWeight.w500, height: 1.4,
  );
  static const TextStyle mono = TextStyle(
    fontSize: 14, fontFamily: 'RobotoMono', letterSpacing: 1.5,
  );
}
```

### 7.4 Spacing dan Grid

```
Base unit: 4px
xs:  4px
sm:  8px
md:  16px
lg:  24px
xl:  32px
xxl: 48px

Padding layar: 16px horizontal
Border radius: 8px (card), 12px (tombol), 4px (chip)
```

### 7.5 Komponen Utama

#### Tombol Primer
```dart
// FilledButton — background primary, teks putih
// Height: 52px, border-radius: 12px, full-width di halaman form
// State: default, hover/pressed (10% darker), disabled (opacity 0.4)
```

#### Tombol Sekunder
```dart
// OutlinedButton — border primary, teks primary, background transparan
// Dimensi sama dengan tombol primer
```

#### Card Event
```dart
// Container dengan radius 8px, border Color(0xFFE0E0E0) 1px
// Tidak ada shadow berlebihan — cukup border tipis
// Thumbnail AspectRatio 16:9 dengan ClipRRect
```

#### Input Field
```dart
// TextFormField dengan OutlineInputBorder
// Border normal: Color(0xFFE0E0E0)
// Border fokus: primary
// Border error: error color
// Label floating, hint text abu
```

#### Status Badge
```dart
// Container kecil, padding horizontal 8px vertikal 4px
// Radius 4px, background warna status (sukses/error/warning) bg
// Teks warna status, fontSize 11, fontWeight 600
```

### 7.6 Ikonografi

- Library: `lucide_icons` atau `material_symbols`
- Gaya: outline (bukan filled) untuk ikon navigasi, filled hanya untuk state aktif
- Ukuran standar: 20px (inline), 24px (AppBar/nav), 48px (ilustrasi state kosong)

### 7.7 Animasi

- Transisi halaman: `FadeTransition` + `SlideTransition` (durasi 200ms, curve `easeOut`)
- Loading shimmer: `shimmer` package, arah kiri ke kanan
- Overlay hasil scan: fade in 150ms
- Tidak ada animasi lottie atau particle; prototipe harus cepat dan ringan

---

## 8. Spesifikasi Teknis Flutter

### 8.1 Struktur Proyek

```
lib/
├── main.dart
├── app/
│   ├── app.dart              # MaterialApp + router config
│   ├── router.dart           # GoRouter configuration
│   └── theme/
│       ├── colors.dart
│       ├── text_styles.dart
│       └── theme_data.dart
├── core/
│   ├── constants/
│   ├── extensions/
│   ├── utils/
│   │   ├── ticket_code_generator.dart
│   │   └── qr_encoder.dart
│   └── widgets/             # Shared/reusable widgets
│       ├── veria_button.dart
│       ├── veria_text_field.dart
│       ├── event_card.dart
│       ├── status_badge.dart
│       └── ticket_card.dart
├── features/
│   ├── auth/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │       ├── login_screen.dart
│   │       └── splash_screen.dart
│   ├── events/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │       ├── event_list_screen.dart
│   │       └── event_detail_screen.dart
│   ├── booking/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │       ├── ticket_category_screen.dart
│   │       ├── buyer_form_screen.dart
│   │       └── order_summary_screen.dart
│   ├── payment/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │       ├── payment_method_screen.dart
│   │       └── payment_success_screen.dart
│   ├── tickets/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │       ├── my_tickets_screen.dart
│   │       └── ticket_detail_screen.dart
│   ├── validator/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │       ├── validator_screen.dart
│   │       ├── scan_result_overlay.dart
│   │       └── manual_input_tab.dart
│   └── profile/
│       └── presentation/
│           └── profile_screen.dart
└── services/
    ├── auth_service.dart
    ├── firestore_service.dart
    └── ticket_service.dart
```

### 8.2 Dependencies

```yaml
# pubspec.yaml

dependencies:
  flutter:
    sdk: flutter

  # Autentikasi
  firebase_core: ^3.0.0
  firebase_auth: ^5.0.0
  google_sign_in: ^6.2.0
  cloud_firestore: ^5.0.0

  # State Management
  flutter_riverpod: ^2.5.0
  riverpod_annotation: ^2.3.0

  # Navigasi
  go_router: ^14.0.0

  # QR Code
  qr_flutter: ^4.1.0          # Generate QR Code
  mobile_scanner: ^5.0.0      # Scan QR Code via kamera

  # UI Utilities
  google_fonts: ^6.2.0
  shimmer: ^3.0.0
  cached_network_image: ^3.3.0

  # Utilities
  intl: ^0.19.0               # Format tanggal dan mata uang
  uuid: ^4.4.0                # Generate kode unik tiket

dev_dependencies:
  flutter_test:
    sdk: flutter
  riverpod_generator: ^2.4.0
  build_runner: ^2.4.0
  flutter_lints: ^4.0.0
```

### 8.3 Konfigurasi Firebase

Layanan Firebase yang digunakan:

| Layanan | Kegunaan |
|---|---|
| Firebase Auth | Login Google, manajemen sesi |
| Cloud Firestore | Database utama (events, orders, tickets) |
| Firebase Storage | Thumbnail event (opsional prototipe) |

**Aturan Firestore Security (ringkasan):**
- Koleksi `events`: read publik, write hanya admin.
- Koleksi `orders`: read/write hanya oleh `userId` yang sesuai.
- Koleksi `tickets`: read oleh owner atau panitia event yang ditugaskan; write status `used` hanya oleh panitia.

---

## 9. Manajemen State dan Data

### 9.1 State Management: Riverpod

```
Setiap fitur memiliki:
├── [feature]_repository.dart      # Abstraksi akses data
├── [feature]_provider.dart        # Riverpod providers
└── [feature]_notifier.dart        # StateNotifier untuk aksi kompleks
```

**Provider utama:**

```dart
// auth_provider.dart
final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

// events_provider.dart
final eventsProvider = FutureProvider<List<Event>>((ref) {
  return ref.read(eventRepositoryProvider).getEvents();
});

// booking_notifier.dart
@riverpod
class BookingNotifier extends _$BookingNotifier {
  // State: selectedCategory, quantity, buyerForm, paymentMethod
}

// validator_notifier.dart
@riverpod
class ValidatorNotifier extends _$ValidatorNotifier {
  Future<ScanResult> validateTicket(String ticketCode) async { ... }
}
```

### 9.2 Navigasi: GoRouter

```dart
// Rute buyer
/                         --> SplashScreen
/login                    --> LoginScreen
/home                     --> EventListScreen
/events/:id               --> EventDetailScreen
/booking/:eventId/ticket  --> TicketCategoryScreen
/booking/:eventId/form    --> BuyerFormScreen
/booking/:eventId/summary --> OrderSummaryScreen
/payment/:orderId/method  --> PaymentMethodScreen
/payment/:orderId/success --> PaymentSuccessScreen
/my-tickets               --> MyTicketsScreen
/my-tickets/:ticketId     --> TicketDetailScreen
/profile                  --> ProfileScreen

// Rute panitia
/validator                --> ValidatorEventSelectScreen
/validator/:eventId       --> ValidatorScreen
```

**Guard navigasi:**
- Route buyer: redirect ke `/login` jika tidak ada sesi aktif.
- Route validator: redirect ke `/login` jika tidak ada sesi, redirect ke `/home` jika role bukan panitia.

---

## 10. Model Data

### 10.1 Koleksi: `events`

```dart
class Event {
  final String id;
  final String title;
  final String organizerName;
  final String description;
  final DateTime eventDate;
  final String venue;
  final String city;
  final String thumbnailUrl;
  final String category;           // 'musik', 'olahraga', 'seni', 'seminar'
  final List<TicketCategory> ticketCategories;
  final List<String> panitiaUids;  // UID panitia yang ditugaskan
  final bool isActive;
  final DateTime createdAt;
}

class TicketCategory {
  final String id;
  final String name;              // 'VIP', 'Reguler', 'Early Bird'
  final int price;                // Rupiah, integer
  final int totalStock;
  final int soldCount;
  final String? description;

  int get remainingStock => totalStock - soldCount;
}
```

### 10.2 Koleksi: `orders`

```dart
class Order {
  final String id;
  final String userId;
  final String eventId;
  final String eventTitle;
  final DateTime eventDate;
  final String venue;
  final String ticketCategoryId;
  final String ticketCategoryName;
  final int quantity;
  final int pricePerTicket;
  final int serviceFee;           // 5% dari subtotal
  final int totalAmount;
  final String paymentMethod;     // 'bca', 'bni', 'mandiri', 'gopay', 'ovo', 'dana'
  final OrderStatus status;       // pending, paid, cancelled
  final BuyerInfo buyerInfo;
  final DateTime createdAt;
  final DateTime? paidAt;
}

class BuyerInfo {
  final String name;
  final String email;
  final String phone;
}

enum OrderStatus { pending, paid, cancelled }
```

### 10.3 Koleksi: `tickets`

```dart
class Ticket {
  final String id;
  final String orderId;
  final String userId;
  final String eventId;
  final String eventTitle;
  final DateTime eventDate;
  final String venue;
  final String ticketCode;         // 'VER-A8B3K1' — unik, indexed
  final String ticketCategoryName;
  final BuyerInfo buyerInfo;
  final TicketStatus status;       // active, used, cancelled
  final DateTime issuedAt;
  final DateTime? usedAt;
  final String? usedByUid;         // UID panitia yang scan
}

enum TicketStatus { active, used, cancelled }
```

### 10.4 Koleksi: `users`

```dart
class UserProfile {
  final String uid;
  final String displayName;
  final String email;
  final String? photoUrl;
  final UserRole role;             // buyer, panitia
  final DateTime createdAt;
}

enum UserRole { buyer, panitia }
```

---

## 11. Keamanan

### 11.1 Generasi Kode Tiket

```dart
// Format: VER-[6 karakter alfanumerik huruf besar + angka]
// Contoh: VER-A8B3K1
// Panjang: 10 karakter total

String generateTicketCode() {
  const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  final random = Random.secure();
  final code = List.generate(6, (_) => chars[random.nextInt(chars.length)]).join();
  return 'VER-$code';
}
// Setelah generate: cek keunikan di Firestore sebelum commit.
```

### 11.2 Validasi Sisi Server (Firestore Rules)

```javascript
// Firestore Security Rules (ringkasan)

rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    // Events: siapapun bisa baca, hanya admin yang bisa tulis
    match /events/{eventId} {
      allow read: if true;
      allow write: if false; // admin via Firebase Admin SDK
    }

    // Orders: hanya pemilik yang bisa baca/buat
    match /orders/{orderId} {
      allow read, create: if request.auth != null
                          && request.auth.uid == resource.data.userId;
      allow update: if false; // hanya via Cloud Function
    }

    // Tickets: pemilik bisa baca; panitia event bisa baca dan update status
    match /tickets/{ticketId} {
      allow read: if request.auth != null
                  && (request.auth.uid == resource.data.userId
                      || isPanitia(resource.data.eventId));
      allow update: if request.auth != null
                    && isPanitia(resource.data.eventId)
                    && request.resource.data.status == 'used';
    }

    function isPanitia(eventId) {
      return get(/databases/$(database)/documents/events/$(eventId))
             .data.panitiaUids.hasAny([request.auth.uid]);
    }
  }
}
```

### 11.3 Catatan Keamanan Prototipe

- Kode unik tiket tidak mengandung informasi yang bisa di-decode untuk mendapat data sensitif.
- QR Code hanya meng-encode `ticket_code` string; data peserta tidak disertakan di dalam QR.
- Validasi status `used` dilakukan server-side; klaim dari client tidak dipercaya langsung.
- Sesi login dikelola oleh Firebase Auth; token diperbarui otomatis.

---

## 12. Kriteria Penerimaan (Acceptance Criteria)

### AC-01: Autentikasi Google

- [ ] Tap "Lanjutkan dengan Google" membuka Google account picker.
- [ ] Setelah pilih akun, pengguna diarahkan ke Home tanpa langkah tambahan.
- [ ] Sesi tetap aktif setelah app ditutup dan dibuka kembali.
- [ ] Logout menghapus sesi dan mengarahkan ke halaman Login.

### AC-02: Daftar Event

- [ ] Halaman menampilkan minimal 3 event dummy saat pertama dibuka.
- [ ] Search bar memfilter event berdasarkan nama secara real-time.
- [ ] Filter kategori mengubah daftar event yang ditampilkan.
- [ ] Tap event card membuka halaman Detail Event yang sesuai.
- [ ] State loading menampilkan shimmer, bukan layar kosong.

### AC-03: Alur Pemesanan

- [ ] Pilih kategori tiket mengupdate subtotal secara real-time.
- [ ] Tombol minus tidak bisa di-tap jika jumlah sudah 1.
- [ ] Tombol plus tidak bisa di-tap jika jumlah sudah 10 atau melebihi stok.
- [ ] Field email divalidasi format; error tampil saat field di-blur.
- [ ] Ringkasan order menampilkan total yang konsisten dengan kalkulasi di layar sebelumnya.

### AC-04: Pembayaran Simulasi

- [ ] Tombol "Bayar Sekarang" tidak aktif sebelum metode bayar dipilih.
- [ ] Tap "Bayar Sekarang" menampilkan loading selama 2 detik.
- [ ] Setelah loading, pengguna diarahkan ke halaman Konfirmasi Berhasil.
- [ ] Kode order ditampilkan di halaman konfirmasi dan konsisten dengan data di Firestore.
- [ ] Tap "Lihat Tiket" membuka halaman Detail Tiket dengan QR Code yang sudah di-generate.

### AC-05: Tiket Digital

- [ ] QR Code ditampilkan dengan jelas, bisa di-scan oleh kamera lain.
- [ ] Kode tiket format `VER-XXXXXX` ditampilkan di bawah QR Code.
- [ ] Status badge menampilkan "Aktif" untuk tiket yang belum digunakan.
- [ ] Status badge berubah menjadi "Sudah Digunakan" setelah tiket di-scan panitia.

### AC-06: Validasi Panitia — Scan QR

- [ ] Panitia hanya melihat event yang ditugaskan ke akun mereka.
- [ ] Kamera membuka izin saat pertama digunakan; jika ditolak, tampil pesan instruksi.
- [ ] Scan tiket valid: overlay hijau, nama peserta dan kategori tampil dalam 1 detik.
- [ ] Setelah scan valid: status tiket di Firestore berubah ke `used` dengan timestamp.
- [ ] Scan tiket yang sudah dipakai: overlay kuning, waktu pemakaian pertama ditampilkan.
- [ ] Scan kode tidak valid: overlay merah, pesan "Tiket tidak ditemukan".
- [ ] Tap "Scan Berikutnya" menutup overlay dan kamera siap scan lagi.

### AC-07: Validasi Panitia — Input Manual

- [ ] TextField menerima input kode tiket.
- [ ] Tap "Cek Tiket" menghasilkan status yang sama seperti flow scan QR.
- [ ] Input kosong tidak memicu request ke database.

---

## 13. Out of Scope

Fitur-fitur berikut **tidak** dikerjakan dalam versi prototipe ini:

- Payment gateway asli (Midtrans, Xendit, dll.)
- Notifikasi push (FCM)
- Dashboard analitik panitia (jumlah scan, grafik check-in)
- Manajemen event oleh organizer (buat/edit/hapus event)
- Refund atau pembatalan tiket
- Berbagi tiket ke pengguna lain
- Tiket multi-entry (tiket yang bisa dipakai lebih dari sekali)
- Laporan ekspor (CSV/PDF)
- Mode offline penuh (data di-cache, sync saat online)
- Internasionalisasi / multi-bahasa

---

## 14. Glosarium

| Istilah | Definisi |
|---|---|
| Buyer | Pengguna yang membeli dan memegang tiket event |
| Panitia | Pengguna dengan role khusus yang memvalidasi tiket di hari acara |
| Ticket Code | Kode unik format `VER-XXXXXX` yang merepresentasikan satu tiket |
| QR Code | Representasi visual dari `ticket_code` yang bisa di-scan |
| Order | Transaksi pembelian yang bisa berisi satu atau lebih tiket |
| Scan Result | Hasil pengecekan tiket: valid, sudah dipakai, atau tidak terdaftar |
| Simulasi Bayar | Mekanisme prototipe yang menganggap semua pembayaran berhasil tanpa gateway asli |
| Role | Peran pengguna di sistem: `buyer` atau `panitia` |
| Stok | Jumlah tiket tersisa dalam satu kategori |

---

*Dokumen ini adalah referensi tunggal (single source of truth) untuk pengembangan prototipe Veria v1.0.*
*Perubahan signifikan terhadap scope atau spesifikasi memerlukan pembaruan dokumen ini sebelum implementasi.*
