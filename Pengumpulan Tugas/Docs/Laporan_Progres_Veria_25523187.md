# Laporan Progres Proyek Besar — Tahap Implementasi
**Mata Kuliah:** Fundamen Sains Data  
**Nama:** Dhaffa Arya Wiguna  
**NIM:** 25523187  
**Kelas:** C  
**Judul Proyek Awal:** Aplikasi Ticketing Event (Konser, Festival, Olahraga, Seminar, dan Seni)  
**Nama Produk:** Veria  

---

## 1. Project Refinement (Rumusan Ulang Nilai Tambah Produk)
Setelah menerima evaluasi dari tiga *peer reviewer* pada tahap validasi ide, nilai tambah utama **Veria** dirumuskan kembali sebagai platform *ticketing* terpadu (**Mobile Android + Web**) yang dirancang praktis untuk event skala kampus, komunitas, hingga festival menengah:

1. **Satu Aplikasi untuk Pembeli & Panitia**: Pembeli dan panitia menggunakan aplikasi yang sama dengan pemisahan hak akses. Panitia masuk melalui portal khusus **Masuk sebagai Panitia** (terproteksi PIN rahasia) untuk memindai QR Code atau memasukkan kode tiket manual (`VER-XXXXXX`) di pintu masuk.
2. **Transparansi Harga (Tanpa Biaya Layanan Tambahan) & Seat Map Visual**: Total pembayaran di Ringkasan Pesanan sesuai harga tiket tanpa potongan biaya layanan 5%, dilengkapi **Maps Seat / Denah Kursi** interaktif (*Concert, Theater, Stadium, Conference*) agar pembeli tidak bingung memilih zona tempat duduk.
3. **Cerdas dengan Machine Learning & Asisten AI**: Setiap event dilengkapi analisis permintaan berbasis **K-Means Clustering** dan **Multiple Linear Regression**, serta fitur chat **Veria AI Assistant** untuk membantu pengguna mencari event sesuai kota, kategori, dan budget.

---

## 2. Tabel Tindak Lanjut Evaluasi Peer Reviewer

| Nama Reviewer | Masukan | Keputusan dan Alasan | Perubahan yang Dilakukan | Bukti / Status Implementasi |
| :--- | :--- | :--- | :--- | :--- |
| **Alfarazel Jopalino** (25523086) | 1. Antisipasi sinyal lemah di lokasi acara dengan mode *offline* sementara.<br>2. Fitur oper tiket / pindah nama resmi di dalam aplikasi. | 1. **Diterima & Diimplementasikan** sebagian (penyimpanan lokal tiket & katalog agar tetap dapat diakses saat sinyal lemah).<br>2. **Ditunda (Rencana Pengembangan)** karena membutuhkan alur verifikasi identitas dua pihak di luar cakupan MVP saat ini. | 1. Menggunakan `LocalStorageService` untuk persistensi tiket, pesanan, dan stok tiket lokal di perangkat di samping sinkronisasi Supabase.<br>2. Dicatat pada roadmap pengembangan tahap lanjutan. | **Sudah Diimplementasikan** (`lib/core/storage/local_storage_service.dart`, `lib/services/ticket_service.dart`). Fitur oper tiket berstatus **Rencana Pengembangan**. |
| **Luqman Atharasyid Arya Putra** (25523226) | 1. Penegasan keunggulan biaya layanan terjangkau, satu aplikasi pembeli–panitia, dan input kode manual darurat.<br>2. Strategi *baseline cold start* pada ML rekomendasi/prediksi.<br>3. *Dynamic QR Code* & verifikasi identitas KTP/NIM anti-calo. | 1. **Diterima & Diimplementasikan** karena menjadi pembeda utama Veria dibanding kompetitor besar.<br>2. **Diterima & Diimplementasikan** pada engine ML.<br>3. **Ditunda (Rencana Pengembangan)** untuk verifikasi KTP/NIM dan *Dynamic QR* agar fokus pada stabilitas alur *end-to-end* sebelum tenggat waktu. | 1. Menghapus biaya layanan 5% pada `OrderSummaryScreen`; memindahkan portal panitia ke tombol *Masuk sebagai Panitia* ber-PIN + scanner QR & input manual.<br>2. Menambahkan *fallback baseline* rata-rata penjualan di `VeriaMlEngine` untuk event baru dengan `soldCount == 0`. | **Sudah Diimplementasikan** (`order_summary_screen.dart`, `login_screen.dart`, `validator_screen.dart`, `veria_ml_engine.dart`). Verifikasi NIM/KTP & Dynamic QR berstatus **Rencana Pengembangan**. |
| **Alfia Syakira Al Amin** (25523222) | 1. Biaya layanan terjangkau untuk acara kampus/komunitas.<br>2. *Dynamic QR Code* untuk keamanan tiket. | 1. **Diterima & Diimplementasikan** (biaya layanan dihapus sehingga 0%).<br>2. **Ditunda (Rencana Pengembangan)**; saat ini keamanan dijaga dengan kode unik `VER-XXXXXX` yang langsung terkunci statusnya menjadi *"Sudah Dipakai"* setelah di-scan pertama kali. | 1. Menghapus komponen `Biaya Layanan (5%)` di Ringkasan Pesanan.<br>2. Memastikan status tiket langsung berubah di validator saat pemindaian pertama. | **Sudah Diimplementasikan** (`order_summary_screen.dart`, `validator_screen.dart`). Dynamic QR berstatus **Rencana Pengembangan**. |

---

## 3. Tabel Before vs. After

| Aspek | Before (Tahap Ide Awal) | After (Tahap Implementasi Sekarang) | Status |
| :--- | :--- | :--- | :--- |
| **Masalah** | Fokus pada pemalsuan tiket manual/PDF, calo, kebingungan posisi duduk, dan antrean pintu masuk. | Masalah diperjelas mencakup kendala pengguna mencari event sesuai kota/budget serta keterbukaan biaya layanan pada acara komunitas. | Sudah Diimplementasikan |
| **Target Pengguna** | Pembeli tiket (mahasiswa/anak muda) dan panitia acara. | Tetap sama: Pembeli tiket (event lokal–nasional) dan Panitia acara (validasi pintu masuk). *(Tidak berubah karena sesuai fokus produk).* | Sudah Diimplementasikan |
| **Fitur Utama** | Konsep dasar katalog event, denah kursi, E-Ticket QR, dan scanner panitia. | 41 event tersebar di 19 kota Indonesia + Online (5 kategori: Musik, Olahraga, Seminar, Seni, Lainnya); halaman Home terkurasi (*Carousel, SPOTLIGHT, Rekomendasi Untukmu, Lagi Trending Sekarang, Konser Spesial Untukmu*); halaman Jelajah Event 2–4 kolom dengan filter read-only; autentikasi Google, Email+Password (Daftar → Masuk), dan Panitia ber-PIN. | Sudah Diimplementasikan |
| **Keunggulan Produk** | Satu aplikasi pembeli–panitia dan denah kursi visual. | Ditambah **0% biaya layanan** (harga transparan), asisten chat AI, analisis permintaan ML, dan input kode manual darurat di validator. | Sudah Diimplementasikan |
| **Integrasi Mobile–Web** | Baru berupa rancangan/konsep Android dan web. | Satu codebase Flutter untuk Android (`APK`) dan Web (`Vercel`) dengan tampilan adaptif (`EventListScreen` di mobile, `VeriaWebPortalView` di desktop >= 800px) dan alur pemesanan *end-to-end* hingga validasi tiket. | Sudah Diimplementasikan |
| **Pemanfaatan Data & Backend** | Data masih direncanakan / dummy statis. | Terintegrasi **Supabase** (`supabase_flutter`) dengan skema tabel `events`, `orders`, dan `tickets` (`supabase_schema.sql`), dipadukan **Firebase Auth** (Google Login & Email/Password) serta penyimpanan lokal untuk ketahanan *offline*. | Sudah Diimplementasikan |
| **Machine Learning** | Baru berupa ide prediksi keramaian & deteksi calo. | **K-Means Clustering (3 klaster)** untuk segmentasi event (*Cepat Habis, Populer & Terjangkau, Eksklusif & Kurasi*) + **Multiple Linear Regression (Gradient Descent)** untuk prediksi persentase permintaan & estimasi hari habis (dengan *cold-start baseline*). | Sudah Diimplementasikan |
| **AI API** | Belum ada implementasi AI API. | Fitur chat **Veria AI Assistant** (`Tanya AI`) yang terintegrasi dengan endpoint **Google Gemini API** serta pemahaman konteks percakapan, filter budget/kota/kategori, dan FAQ aplikasi Veria. | Sudah Diimplementasikan |
| **Manfaat bagi Pengguna** | Sekadar membeli tiket dan menghindari antrean. | Pembeli lebih cepat menemukan event sesuai budget lewat chat AI, melihat tingkat kelarisan tiket (ML) & posisi kursi sebelum bayar, tanpa biaya layanan tambahan; panitia memvalidasi tiket dalam hitungan detik. | Sudah Diimplementasikan |

*(Catatan fitur belum selesai / rencana lanjutan: oper tiket resmi antar-akun, verifikasi KTP/NIM anti-calo, dan Dynamic QR Code berkala.)*

---

## 4. Progres Teknis & Pengujian
1. **Integrasi Mobile–Web & Alur End-to-End**:
   - Pembeli memilih event di Home / Jelajahi → melihat Detail Event (Deskripsi, Analisis ML, Maps Seat) → memilih kategori tiket → mengisi data pemesan → meninjau Ringkasan Pesanan → melakukan pembayaran → E-Ticket (`VER-XXXXXX` + QR Code) muncul di menu **Tiket Saya** → Panitia masuk lewat **Masuk sebagai Panitia** dan memvalidasi QR Code di `/validator`.
2. **Integrasi Supabase & Google Login**:
   - **Supabase**: Terhubung ke `https://qmcloygvsrznvjvrtmid.supabase.co` menggunakan `supabase_flutter` dengan tabel `events`, `orders`, dan `tickets` (`supabase_schema.sql`).
   - **Autentikasi & Hak Akses**: Google Login & Email/Password via **Firebase Auth**, serta hak akses khusus **Panitia** yang diproteksi di `router.dart` (`/validator` hanya dapat diakses oleh role panitia).
3. **Machine Learning (`lib/features/ml/veria_ml_engine.dart`)**:
   - Menggunakan fitur `[soldRatio, normalizedPrice, proximity, isWeekend]` untuk menjalankan **K-Means Clustering** ($k=3$) dan **Multiple Linear Regression** (*Gradient Descent*, 120 epoch). Hasilnya tampil di kartu *Analisis Permintaan (Machine Learning)* pada Detail Event dan mengurutkan *Rekomendasi Untukmu*.
4. **AI API (`lib/services/veria_ai_service.dart` & `veria_ai_assistant_sheet.dart`)**:
   - Antarmuka chat **Veria AI Assistant** dengan riwayat percakapan persisten (`aiChatHistoryProvider`), pemrosesan filter budget/kota/kategori, pemahaman alur aplikasi Veria, serta integrasi Gemini API (`AppConfig.geminiApiKey`). *(Catatan: agar respons live dari server Google Gemini aktif tanpa fallback lokal, perlu API key Google AI Studio berawalan `AIza...`.)*
5. **Pengujian Otomatis**:
   - Seluruh **14 unit & widget test** (`flutter test`) lulus tanpa kegagalan (`event_provider_test.dart`, `ml_engine_test.dart`, `veria_ai_service_test.dart`, `event_list_screen_test.dart`, `widget_test.dart`) serta `flutter analyze` bebas error.

---

## 5. Deliverables & Tautan Pengumpulan
1. **Link Aplikasi Web (Vercel):**  
   `https://veria-web-lilac.vercel.app`
2. **Link Aplikasi Mobile (APK Android):**  
   `[ISI LINK GOOGLE DRIVE APK DI SINI — upload file build/app/outputs/flutter-apk/app-release.apk]`
3. **Link Repository GitHub (Source Code):**  
   `https://github.com/DhaffaAW/veria-app`  
   *(Repository build web: `https://github.com/DhaffaAW/veria-web`)*

### Petunjuk Singkat Menjalankan Aplikasi dari Source Code
```bash
git clone https://github.com/DhaffaAW/veria-app.git
cd veria-app
flutter pub get
flutter run
```
*(Untuk menjalankan Web: `flutter run -d chrome`. Untuk skema database Supabase, jalankan `supabase_schema.sql` di Supabase SQL Editor.)*
