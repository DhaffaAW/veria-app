import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/config/app_config.dart';
import '../core/utils/currency_formatter.dart';
import '../core/utils/date_formatter.dart';
import '../features/events/domain/event_model.dart';

class VeriaAiChatTurn {
  final String text;
  final bool isUser;

  const VeriaAiChatTurn({
    required this.text,
    required this.isUser,
  });
}

class VeriaAiResponse {
  final String message;
  final List<Event> recommendedEvents;
  final bool usedLiveApi;

  const VeriaAiResponse({
    required this.message,
    required this.recommendedEvents,
    required this.usedLiveApi,
  });
}

/// Layanan AI untuk asisten Veria yang memahami alur aplikasi, FAQ pengguna,
/// konteks percakapan, filter budget/kota/kategori, serta integrasi Gemini API.
class VeriaAiService {
  VeriaAiService._();

  static Future<VeriaAiResponse> askAssistant({
    required String userPrompt,
    required List<Event> catalog,
    List<VeriaAiChatTurn> history = const [],
  }) async {
    final parsed = _parseConstraints(userPrompt, history);
    final matched = _findMatchingEvents(parsed, catalog);

    if (AppConfig.isGeminiConfigured) {
      final liveText = await _tryGeminiApi(
        userPrompt: userPrompt,
        history: history,
        catalog: catalog,
        matched: matched,
        parsed: parsed,
      );
      if (liveText != null) {
        return VeriaAiResponse(
          message: liveText,
          recommendedEvents: parsed.isEventIntent ? matched.events : const [],
          usedLiveApi: true,
        );
      }
    }

    final faqResponse = _tryAnswerAppQuestion(userPrompt, catalog);
    if (faqResponse != null) {
      return faqResponse;
    }

    return _buildConversationalResponse(userPrompt, parsed, matched);
  }

  /// Menjawab pertanyaan seputar cara pakai, fitur, akun, refund, & event spesifik di Veria.
  static VeriaAiResponse? _tryAnswerAppQuestion(
    String prompt,
    List<Event> catalog,
  ) {
    final q = prompt.toLowerCase().trim();

    // 1. Cek apakah user menanyakan event spesifik berdasarkan kata kunci judul
    final specificEvent = _findSpecificEventByTitle(q, catalog);
    if (specificEvent != null) {
      final cats = specificEvent.ticketCategories
          .map((c) => '${c.name} (${CurrencyFormatter.formatRupiah(c.price)})')
          .join(', ');
      final loc = specificEvent.isOnline
          ? 'Online (${specificEvent.onlinePlatform ?? "Streaming"})'
          : '${specificEvent.venue}, ${specificEvent.city}';
      return VeriaAiResponse(
        message:
            'Untuk ${specificEvent.title}, acaranya tanggal ${DateFormatter.formatShortDate(specificEvent.eventDate)} di $loc. Pilihan tiketnya: $cats. Ketuk kartu di bawah kalau mau lihat detail atau langsung pesan ya!',
        recommendedEvents: [specificEvent],
        usedLiveApi: false,
      );
    }

    // 2. Refund / Pembatalan / Pindah Nama
    if (_matchesAny(q, [
      'refund',
      'batal',
      'cancel',
      'kembalian',
      'uang kembali',
      'pindah nama',
      'oper tiket',
      'ganti nama',
      'reschedule',
    ])) {
      return const VeriaAiResponse(
        message:
            'Saat ini Veria belum mendukung refund otomatis atau oper tiket/pindah nama langsung di aplikasi. Jadi pastikan jadwal, kota, dan kategori tiket sudah sesuai sebelum bayar ya. Jika ada kendala darurat, kamu bisa hubungi support@veria.id.',
        recommendedEvents: [],
        usedLiveApi: false,
      );
    }

    // 3. Login / Daftar / Akun / Lupa Password
    if (_matchesAny(q, [
      'login',
      'daftar',
      'register',
      'sign in',
      'signup',
      'akun',
      'lupa password',
      'reset password',
      'ganti password',
      'google',
    ])) {
      return const VeriaAiResponse(
        message:
            'Di Veria kamu bisa masuk atau daftar pakai Email & Password (setelah Daftar, langsung masuk lewat halaman Masuk), atau langsung pakai akun Google. Kalau lupa password, tinggal klik "Lupa Password?" di halaman Masuk ya!',
        recommendedEvents: [],
        usedLiveApi: false,
      );
    }

    // 4. Cara pesan / beli tiket
    if (_matchesAny(q, [
      'cara pesen',
      'cara pesan',
      'cara beli',
      'cara order',
      'gimana pesen',
      'gimana pesan',
      'gimana beli',
      'gampang',
      'ribet',
      'susah gak',
      'langkah',
      'alur beli',
      'pesennya',
      'pesannya',
      'pesenya',
      'checkout',
      'memesan',
    ])) {
      return const VeriaAiResponse(
        message:
            'Gampang banget kok, nggak ribet sama sekali! Alurnya cuma 4 langkah:\n'
            '1. Pilih event yang kamu mau lewat Home, menu Jelajahi, atau langsung dari chat ini.\n'
            '2. Tekan "Pesan Tiket", lalu pilih kategori tiket (untuk event offline kamu bisa lihat posisi zona di Denah Kursi / Seat Map).\n'
            '3. Isi data pemesan dan pilih metode pembayaran.\n'
            '4. Setelah bayar, E-Ticket berisi QR Code resmi langsung muncul di menu "Tiket Saya"!',
        recommendedEvents: [],
        usedLiveApi: false,
      );
    }

    // 5. Metode pembayaran
    if (_matchesAny(q, [
      'bayar',
      'pembayaran',
      'qris',
      'transfer',
      'virtual account',
      'ewallet',
      'e-wallet',
      'gopay',
      'ovo',
      'dana',
      'metode',
    ])) {
      return const VeriaAiResponse(
        message:
            'Di Veria kamu bisa bayar pakai QRIS, Virtual Account bank, transfer, sampai E-Wallet. Begitu pembayaran selesai, tiket aktif dan QR Code-nya langsung otomatis masuk ke menu "Tiket Saya".',
        recommendedEvents: [],
        usedLiveApi: false,
      );
    }

    // 6. Denah kursi / Seat Map
    if (_matchesAny(q, [
      'denah',
      'seat map',
      'seatmap',
      'maps seat',
      'posisi duduk',
      'tempat duduk',
      'pilih kursi',
      'panggung',
    ])) {
      return const VeriaAiResponse(
        message:
            'Untuk semua event offline di Veria, ada Maps Seat / Denah Kursi visual sebelum kamu bayar. Jadi kamu bisa lihat langsung posisi tiap zona (seperti VIP, Festival, atau Reguler) terhadap panggung supaya nggak salah pilih!',
        recommendedEvents: [],
        usedLiveApi: false,
      );
    }

    // 7. QR Code, Tiket Saya, Check-in, & Keamanan anti-calo
    if (_matchesAny(q, [
      'qr',
      'tiket saya',
      'lihat tiket',
      'cek tiket',
      'dimana tiket',
      'di mana tiket',
      'riwayat tiket',
      'tiket aktif',
      'check in',
      'check-in',
      'masuk venue',
      'cetak',
      'print',
      'palsu',
      'screenshot',
      'calo',
      'aman',
    ])) {
      return const VeriaAiResponse(
        message:
            'Tiketnya nggak perlu dicetak! Cukup buka menu "Tiket Saya" (tab Tiket Aktif) lalu tunjukkan QR Code atau kode unik (VER-XXXXXX) ke panitia di pintu masuk. Sekali di-scan, status tiket langsung terkunci jadi "Sudah Dipakai" sehingga aman dari pemalsuan maupun screenshot.',
        recommendedEvents: [],
        usedLiveApi: false,
      );
    }

    // 8. Panitia / Validator
    if (_matchesAny(q, [
      'panitia',
      'validator',
      'scanner',
      'scan tiket',
      'staf',
    ])) {
      return const VeriaAiResponse(
        message:
            'Untuk panitia acara, aksesnya ada di halaman Login lewat tombol "Masuk sebagai Panitia" dengan PIN khusus panitia. Di dalam portal validator, panitia bisa langsung scan QR Code pembeli atau ketik kode tiket manual jika kamera bermasalah.',
        recommendedEvents: [],
        usedLiveApi: false,
      );
    }

    // 9. Machine Learning / Prediksi Permintaan
    if (_matchesAny(q, [
      'machine learning',
      'prediksi',
      'k-means',
      'kmeans',
      'regresi',
      'analisis permintaan',
    ])) {
      return const VeriaAiResponse(
        message:
            'Di halaman Detail Event ada fitur Analisis Permintaan berbasis Machine Learning (K-Means Clustering & Regresi Linear) yang mengelompokkan segmen event serta memprediksi persentase permintaan dan estimasi hari tiket habis.',
        recommendedEvents: [],
        usedLiveApi: false,
      );
    }

    // 10. Tentang aplikasi Veria / fitur umum
    if (_matchesAny(q, [
      'veria itu apa',
      'apa itu veria',
      'fitur veria',
      'fitur aplikasi',
      'bisa apa aja',
      'bantu apa',
      'siapa kamu',
      'kamu siapa',
    ])) {
      return const VeriaAiResponse(
        message:
            'Aku Veria AI, asisten di aplikasi Veria! Veria adalah aplikasi pemesanan dan validasi tiket event (konser, olahraga, seminar, seni, hingga festival komunitas) untuk pembeli dan panitia. Kamu bisa tanya aku soal cari event, budget, cara pesan, Seat Map, sampai cek Tiket Saya!',
        recommendedEvents: [],
        usedLiveApi: false,
      );
    }

    return null;
  }

  static bool _matchesAny(String q, List<String> keywords) {
    for (final k in keywords) {
      if (q.contains(k)) return true;
    }
    return false;
  }

  static Event? _findSpecificEventByTitle(String q, List<Event> catalog) {
    for (final e in catalog) {
      final words = e.title
          .toLowerCase()
          .split(RegExp(r'\s+'))
          .where((w) => w.length >= 4 && w != '2026' && w != '2027' && w != 'fest')
          .toList();
      var hits = 0;
      for (final w in words) {
        if (q.contains(w)) hits++;
      }
      if (hits >= 2 || (words.length == 1 && hits == 1)) {
        return e;
      }
    }
    return null;
  }

  static Future<String?> _tryGeminiApi({
    required String userPrompt,
    required List<VeriaAiChatTurn> history,
    required List<Event> catalog,
    required _MatchResult matched,
    required _ParsedConstraints parsed,
  }) async {
    try {
      final catalogSource = (parsed.isEventIntent && matched.events.isNotEmpty)
          ? matched.events
          : catalog.where((e) => e.isActive && !e.isSoldOut).take(15).toList();

      final eventContext = catalogSource
          .map((e) =>
              '- ${e.title} | ${e.category} | ${e.isOnline ? "Online" : e.city} | ${DateFormatter.formatShortDate(e.eventDate)} | Mulai ${CurrencyFormatter.formatRupiah(e.minPrice)}')
          .join('\n');

      final recentHistory = history
          .skip(history.length > 6 ? history.length - 6 : 0)
          .map((h) => '${h.isUser ? "Pembeli" : "Veria AI"}: ${h.text}')
          .join('\n');

      final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-3.8-flash:generateContent?key=${AppConfig.geminiApiKey}',
      );

      final body = jsonEncode({
        'contents': [
          {
            'parts': [
              {
                'text': '''Kamu adalah Veria AI, asisten resmi aplikasi tiket event "Veria".
Gaya bahasa: santai, hangat, ramah, tapi tetap profesional dan mudah dipahami pembeli (pakai "aku/kamu", jangan kaku atau seperti robot).

PENGETAHUAN LENGKAP APLIKASI VERIA:
1. Login & Daftar: Pengguna bisa daftar & masuk pakai Email+Password (setelah Daftar langsung ke halaman Masuk), Google Sign-In, atau "Masuk sebagai Panitia" (pakai PIN khusus panitia untuk masuk ke portal validasi QR).
2. Jelajahi Event: Ada 41 event aktif di 19 kota Indonesia + event Online dalam 5 kategori (Musik, Olahraga, Seminar, Seni, Lainnya). Bisa difilter di menu Jelajahi berdasarkan Kategori, Lokasi, Tanggal, dan Format (Online/Offline).
3. Detail Event: Menampilkan deskripsi, jadwal, venue, Analisis Permintaan berbasis Machine Learning (K-Means Clustering & Regresi Linear), Denah Kursi / Seat Map visual (untuk event offline), serta kategori tiket & sisa stok.
4. Cara Pesan & Bayar: Pilih event -> klik "Pesan Tiket" -> pilih kategori tiket -> isi data pemesan -> pilih metode pembayaran (QRIS, Virtual Account, E-Wallet, Transfer) -> bayar -> E-Ticket langsung terbit.
5. Tiket Saya: Punya tab "Tiket Aktif" dan "Riwayat Tiket". Tiket tidak perlu dicetak; cukup tunjukkan QR Code atau kode unik (VER-XXXXXX) ke panitia di pintu masuk. Sekali di-scan, status langsung berubah menjadi "Sudah Dipakai" agar aman dari pemalsuan/calo.
6. Refund / Pindah Nama: Saat ini Veria belum mendukung refund otomatis atau oper tiket pindah nama di aplikasi; jika ada kendala, hubungi support@veria.id.

ATURAN MENJAWAB:
- Jawab TEPAT sesuai pertanyaan user. Jangan ngawur dan jangan melemparkan rekomendasi event kalau user bertanya soal cara pesan, pembayaran, tiket, panitia, atau hal umum.
- Kalau user meminta rekomendasi event dengan budget/kota/kategori tertentu, PATUHI batas tersebut secara ketat (jangan sebut event di atas budget user).
- Jika menanyakan daftar event, cukup sebutkan secara ringkas karena kartu event yang bisa diklik sudah muncul di bawah pesanmu.

DAFTAR EVENT RELEVAN SAAT INI:
$eventContext

RIWAYAT CHAT:
$recentHistory

PESAN TERBARU PEMBELI:
$userPrompt'''
              }
            ]
          }
        ],
      });

      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(const Duration(seconds: 15));

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body) as Map<String, dynamic>;
        final candidates = decoded['candidates'] as List<dynamic>?;
        final text = candidates?.isNotEmpty == true
            ? (candidates!.first['content']['parts'][0]['text'] as String?)
            : null;
        if (text != null && text.trim().isNotEmpty) {
          return text.trim();
        }
      }
    } catch (_) {}
    return null;
  }

  static _ParsedConstraints _parseConstraints(
    String prompt,
    List<VeriaAiChatTurn> history,
  ) {
    final q = prompt.toLowerCase().trim();

    final isGreeting = _isSimpleGreeting(q);
    final isThanks = q.contains('makasih') ||
        q.contains('terima kasih') ||
        q.contains('thanks') ||
        q == 'oke' ||
        q == 'ok' ||
        q == 'siap';

    String? category = _extractCategory(q);
    String? city = _extractCity(q);
    int? maxBudget = _extractMaxBudget(q);
    bool? isOnline = _extractFormat(q);

    // Hanya anggap event-search intent jika benar-benar menanyakan event/kategori/kota/budget
    // (dan bukan pertanyaan tentang "cara/bagaimana/dimana tiket saya/refund/login").
    final looksLikeFaq = _matchesAny(q, [
      'cara ',
      'gimana ',
      'bagaimana ',
      'tiket saya',
      'lihat tiket',
      'refund',
      'batal',
      'login',
      'daftar',
      'panitia',
      'bayar',
    ]);

    final isEventIntent = !looksLikeFaq &&
        (category != null ||
            city != null ||
            maxBudget != null ||
            isOnline != null ||
            _matchesAny(q, [
              'event',
              'acara',
              'rekomendasi',
              'cariin',
              'carikan',
              'ada apa',
              'yang seru',
              'trending',
              'rame',
            ]));

    final isFollowUp = q.startsWith('yg ') ||
        q.startsWith('yang ') ||
        q.startsWith('kalau ') ||
        q.startsWith('kalo ') ||
        q.contains('budget') ||
        q.contains('sesuai');

    if (isFollowUp && history.isNotEmpty) {
      for (final turn in history.reversed) {
        if (!turn.isUser) continue;
        final prev = turn.text.toLowerCase();
        category ??= _extractCategory(prev);
        city ??= _extractCity(prev);
        isOnline ??= _extractFormat(prev);
        if (category != null || city != null) break;
      }
    }

    return _ParsedConstraints(
      category: category,
      city: city,
      maxBudget: maxBudget,
      isOnline: isOnline,
      isGreeting: isGreeting,
      isThanks: isThanks,
      isEventIntent: isEventIntent,
      rawQuery: q,
    );
  }

  static bool _isSimpleGreeting(String q) {
    const greetings = [
      'halo',
      'hai',
      'hi',
      'hello',
      'pagi',
      'siang',
      'sore',
      'malam',
      'p',
      'tes',
      'test',
    ];
    return greetings.contains(q) ||
        (q.length <= 15 &&
            (q.startsWith('halo') || q.startsWith('hai') || q.startsWith('selamat')));
  }

  static String? _extractCategory(String q) {
    if (q.contains('musik') ||
        q.contains('konser') ||
        q.contains('jazz') ||
        q.contains('indie') ||
        q.contains('band') ||
        q.contains('akustik')) {
      return 'Musik';
    }
    if (q.contains('olahraga') ||
        q.contains('lari') ||
        q.contains('marathon') ||
        q.contains('run') ||
        q.contains('basket') ||
        q.contains('sepeda') ||
        q.contains('badminton') ||
        q.contains('triathlon')) {
      return 'Olahraga';
    }
    if (q.contains('seminar') ||
        q.contains('tech') ||
        q.contains('teknologi') ||
        q.contains('ai') ||
        q.contains('workshop') ||
        q.contains('summit') ||
        q.contains('conference') ||
        q.contains('startup')) {
      return 'Seminar';
    }
    if (q.contains('seni') ||
        q.contains('pameran') ||
        q.contains('teater') ||
        q.contains('batik') ||
        q.contains('budaya') ||
        q.contains('tari')) {
      return 'Seni';
    }
    if (q.contains('kopi') ||
        q.contains('kuliner') ||
        q.contains('cosplay') ||
        q.contains('esports') ||
        q.contains('karnaval') ||
        q.contains('lainnya')) {
      return 'Lainnya';
    }
    return null;
  }

  static String? _extractCity(String q) {
    const cityAliases = <String, String>{
      'jakarta': 'Jakarta',
      'jkt': 'Jakarta',
      'bandung': 'Bandung',
      'bdg': 'Bandung',
      'surabaya': 'Surabaya',
      'sby': 'Surabaya',
      'yogyakarta': 'Yogyakarta',
      'jogja': 'Yogyakarta',
      'yogya': 'Yogyakarta',
      'semarang': 'Semarang',
      'medan': 'Medan',
      'palembang': 'Palembang',
      'banda aceh': 'Banda Aceh',
      'aceh': 'Banda Aceh',
      'bali': 'Bali',
      'ubud': 'Bali',
      'lombok': 'Lombok',
      'kupang': 'Kupang',
      'balikpapan': 'Balikpapan',
      'pontianak': 'Pontianak',
      'banjarmasin': 'Banjarmasin',
      'ikn': 'IKN Nusantara',
      'nusantara': 'IKN Nusantara',
      'makassar': 'Makassar',
      'manado': 'Manado',
      'ambon': 'Ambon',
      'jayapura': 'Jayapura',
    };
    for (final entry in cityAliases.entries) {
      if (q.contains(entry.key)) return entry.value;
    }
    return null;
  }

  static int? _extractMaxBudget(String q) {
    if (q.contains('gratis') || q.contains('free')) return 0;

    final ribuMatch =
        RegExp(r'(\d+(?:[.,]\d+)?)\s*(?:ribu|rb|k)\b').firstMatch(q);
    if (ribuMatch != null) {
      final numStr = ribuMatch.group(1)!.replaceAll(',', '.');
      final val = double.tryParse(numStr);
      if (val != null) return (val * 1000).round();
    }

    final jutaMatch =
        RegExp(r'(\d+(?:[.,]\d+)?)\s*(?:juta|jt)\b').firstMatch(q);
    if (jutaMatch != null) {
      final numStr = jutaMatch.group(1)!.replaceAll(',', '.');
      final val = double.tryParse(numStr);
      if (val != null) return (val * 1000000).round();
    }

    final directMatch = RegExp(r'\b(\d{2,3}[.,]?\d{3})\b').firstMatch(q);
    if (directMatch != null) {
      final cleaned = directMatch.group(1)!.replaceAll(RegExp(r'[.,]'), '');
      final val = int.tryParse(cleaned);
      if (val != null) return val;
    }

    if (q.contains('murah') || q.contains('terjangkau') || q.contains('hemat')) {
      return 150000;
    }
    return null;
  }

  static bool? _extractFormat(String q) {
    if (q.contains('online') || q.contains('daring')) return true;
    if (q.contains('offline') || q.contains('langsung') || q.contains('tatap muka')) {
      return false;
    }
    return null;
  }

  static _MatchResult _findMatchingEvents(
    _ParsedConstraints c,
    List<Event> catalog,
  ) {
    if (c.isGreeting || c.isThanks || !c.isEventIntent) {
      return const _MatchResult(events: [], exactMatch: true);
    }

    final active = catalog.where((e) => e.isActive && !e.isSoldOut).toList();

    var filtered = active.where((e) {
      if (c.category != null && e.category != c.category) return false;
      if (c.city != null && e.city != c.city) return false;
      if (c.isOnline != null && e.isOnline != c.isOnline) return false;
      if (c.maxBudget != null && e.minPrice > c.maxBudget!) return false;
      return true;
    }).toList();

    if (filtered.isNotEmpty) {
      filtered.sort((a, b) => a.minPrice.compareTo(b.minPrice));
      return _MatchResult(
        events: filtered.take(4).toList(),
        exactMatch: true,
      );
    }

    if (c.maxBudget != null) {
      final budgetOnly = active
          .where((e) => e.minPrice <= c.maxBudget!)
          .toList()
        ..sort((a, b) => b.trendingScore.compareTo(a.trendingScore));
      if (budgetOnly.isNotEmpty) {
        return _MatchResult(
          events: budgetOnly.take(4).toList(),
          exactMatch: false,
          relaxedToBudgetOnly: true,
        );
      }
    }

    final fallback = List<Event>.from(active)
      ..sort((a, b) => b.trendingScore.compareTo(a.trendingScore));
    return _MatchResult(
      events: fallback.take(4).toList(),
      exactMatch: false,
    );
  }

  static VeriaAiResponse _buildConversationalResponse(
    String prompt,
    _ParsedConstraints c,
    _MatchResult match,
  ) {
    if (c.isGreeting) {
      return const VeriaAiResponse(
        message:
            'Hai! Lagi cari event apa nih? Kamu bisa tanya soal konser musik, olahraga, seminar, kota tertentu, cara pesan tiket, atau sebutin budget kamu ya.',
        recommendedEvents: [],
        usedLiveApi: false,
      );
    }

    if (c.isThanks) {
      return const VeriaAiResponse(
        message:
            'Sama-sama! Kalau masih ada yang mau ditanyain soal event atau cara pesannya, tinggal chat lagi aja ya.',
        recommendedEvents: [],
        usedLiveApi: false,
      );
    }

    if (!c.isEventIntent) {
      return const VeriaAiResponse(
        message:
            'Maaf, aku kurang nangkep maksudnya nih. Kamu bisa tanya seputar Veria, misalnya:\n'
            '• Cari event (kategori, kota, atau budget tertentu)\n'
            '• Cara pesan, bayar, & lihat Tiket Saya (QR Code)\n'
            '• Denah Kursi (Seat Map) & kebijakan refund\n'
            'Mau dibantu yang mana?',
        recommendedEvents: [],
        usedLiveApi: false,
      );
    }

    final budgetLabel = c.maxBudget != null
        ? (c.maxBudget == 0
            ? 'gratis'
            : CurrencyFormatter.formatRupiah(c.maxBudget!))
        : null;

    if (match.events.isEmpty) {
      return const VeriaAiResponse(
        message:
            'Hmm, untuk kriteria itu belum ada event yang pas nih. Coba sebutkan kategori atau kota lain ya, biar aku bantu carikan!',
        recommendedEvents: [],
        usedLiveApi: false,
      );
    }

    if (!match.exactMatch && match.relaxedToBudgetOnly && budgetLabel != null) {
      final prevTopic = c.category != null
          ? 'kategori ${c.category}'
          : (c.city != null ? 'kota ${c.city}' : 'kriteria tersebut');
      return VeriaAiResponse(
        message:
            'Untuk $prevTopic yang di bawah $budgetLabel kebetulan lagi belum ada nih. Tapi tenang, ini beberapa event seru lain yang masih masuk budget $budgetLabel kamu:',
        recommendedEvents: match.events,
        usedLiveApi: false,
      );
    }

    if (!match.exactMatch) {
      return VeriaAiResponse(
        message:
            'Belum ada yang pas persis sama kombinasi itu, tapi ini beberapa event yang lagi ramai dan paling menarik buat kamu cek:',
        recommendedEvents: match.events,
        usedLiveApi: false,
      );
    }

    final parts = <String>[];
    final categoryVal = c.category;
    if (categoryVal != null) parts.add('event ${categoryVal.toLowerCase()}');
    if (c.city != null) parts.add('di ${c.city}');
    if (c.isOnline == true) parts.add('format online');
    if (budgetLabel != null) parts.add('dengan budget maksimal $budgetLabel');

    final summary = parts.isNotEmpty
        ? parts.join(' ')
        : 'event pilihan yang cocok buat kamu';

    final lowest = CurrencyFormatter.formatRupiah(match.events.first.minPrice);

    return VeriaAiResponse(
      message:
          'Bisa banget! Ini rekomendasi $summary yang tersedia di Veria, harganya mulai dari $lowest aja. Ketuk kartu di bawah buat cek jadwal dan denah kursinya ya!',
      recommendedEvents: match.events,
      usedLiveApi: false,
    );
  }
}

class _ParsedConstraints {
  final String? category;
  final String? city;
  final int? maxBudget;
  final bool? isOnline;
  final bool isGreeting;
  final bool isThanks;
  final bool isEventIntent;
  final String rawQuery;

  const _ParsedConstraints({
    this.category,
    this.city,
    this.maxBudget,
    this.isOnline,
    required this.isGreeting,
    required this.isThanks,
    required this.isEventIntent,
    required this.rawQuery,
  });
}

class _MatchResult {
  final List<Event> events;
  final bool exactMatch;
  final bool relaxedToBudgetOnly;

  const _MatchResult({
    required this.events,
    required this.exactMatch,
    this.relaxedToBudgetOnly = false,
  });
}
