# Catatan Pengecekan & Perbaikan Aplikasi Veria

**Tanggal:** 8 Desember 2026  
**Perangkat Uji:** Vivo T1 5G (`V2157`, ID: `3465277727000FI`, Android 14 / API 34)

---

## 1. Perbaikan Environment & Build Android

- **Android SDK Path** ([android/local.properties](android/local.properties)):
  - Mengubah `sdk.dir` dari `D:\Android\Sdk` (tidak ada) menjadi `C:\Users\asus\AppData\Local\Android\Sdk`.
  - Menjalankan `flutter config --android-sdk "C:\Users\asus\AppData\Local\Android\Sdk"`.
- **Java / JDK 17:**
  - Menginstall **Eclipse Temurin JDK 17** (`C:\Program Files\Eclipse Adoptium\jdk-17.0.21.10002-hotspot`) karena Gradle 9.3.1 membutuhkan minimal JDK 17 (sebelumnya hanya ada JDK 9.0.4).
  - Menjalankan `flutter config --jdk-dir="C:\Program Files\Eclipse Adoptium\jdk-17.0.21.10002-hotspot"`.
- **Android NDK & SDK Components:**
  - Menginstall `ndk/28.2.13676358`, Android SDK Platform 34–36, dan CMake `3.22.1`.

---

## 2. Perbaikan Bug di Kode Aplikasi

1. **Tiket Lokal / Mode Guest Tidak Muncul atau "Tiket tidak ditemukan"**  
   - **File:** `lib/services/ticket_service.dart`
   - **Perubahan:** Memperbaiki `getUserTickets` (sebelumnya `.handleError` tidak memancarkan data fallback) dan `ticketStream` (sebelumnya mengembalikan `null` jika dokumen belum ada di Firestore) menggunakan `async*` agar data lokal/in-memory langsung ditampilkan dan tetap menjadi fallback aman saat offline atau mode Guest.

2. **Daftar Tiket Tidak Otomatis Refresh Setelah Bayar / Scan**  
   - **File:** `lib/features/payment/presentation/payment_method_screen.dart`, `lib/features/validator/presentation/validator_provider.dart`
   - **Perubahan:** Menambahkan `ref.invalidate(userTicketsProvider)` setelah `issueTickets` dan setelah validasi tiket berstatus `valid`.

3. **Tanggal Event Dummy Sudah Lewat**  
   - **File:** `lib/services/dummy_event_data.dart`
   - **Perubahan:** Memajukan 8 `eventDate` yang sudah lewat (November–awal Desember 2026) ke akhir Desember 2026–Januari 2027 agar tiket baru yang dibeli masuk ke tab *Active Tickets*.

4. **Judul AppBar Layar Validator Selalu Statis**  
   - **File:** `lib/features/validator/presentation/validator_screen.dart`
   - **Perubahan:** Menggunakan `currentEvent?.title` sebagai fallback pada `title` AppBar agar nama event tampil sesuai event yang dipilih.

---

## 3. Hasil Verifikasi Terakhir

- `flutter analyze`: **No issues found**
- `flutter test`: **8/8 tests passed** (`event_list_screen_test.dart`, `event_provider_test.dart`, `widget_test.dart`)
- `flutter build apk --debug`: **Success** (`build/app/outputs/flutter-apk/app-debug.apk`)
- `adb install -r` & launch ke `V2157`: **Success**, aplikasi berjalan tanpa crash fatal di `logcat`.

---

## 4. Catatan untuk Lanjut Nanti

- **Uji manual di HP:** Coba alur lengkap di Vivo T1 5G (login Google / Guest, pilih kursi, checkout, buka *My Tickets*, share tiket, dan scan QR / input manual di mode Panitia).
- **Catatan koneksi kabel USB:** Saat *Proses debug USB* nyala di Vivo T1 5G, jika mode USB kembali ke *Charging*, perangkat memang tidak tampil di *This PC* tetapi tetap terbaca di `adb devices`.
- **Maintenance plugin:** Saat `assembleDebug`, Gradle memberi peringatan bahwa `mobile_scanner` masih memakai Kotlin Gradle Plugin (KGP) lama—pertimbangkan update versi `mobile_scanner` saat upgrade Flutter di masa depan.
