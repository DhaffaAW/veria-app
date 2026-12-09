import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/app_config.dart';
import '../features/events/domain/event_model.dart';

/// Layanan sinkronisasi data Mobile & Web melalui Supabase.
/// Jika kredensial Supabase belum diisi di [AppConfig], semua operasi
/// akan dilewati secara aman agar aplikasi tetap berjalan offline/lokal.
class SupabaseSyncService {
  SupabaseSyncService._();

  static bool _initialized = false;

  static bool get isReady => _initialized && AppConfig.isSupabaseConfigured;

  static Future<void> initializeIfConfigured() async {
    if (!AppConfig.isSupabaseConfigured || _initialized) return;
    try {
      await Supabase.initialize(
        url: AppConfig.supabaseUrl,
        publishableKey: AppConfig.supabaseAnonKey,
      );
      _initialized = true;
    } catch (e) {
      debugPrint('Supabase init skipped: $e');
    }
  }

  static SupabaseClient? get _client =>
      isReady ? Supabase.instance.client : null;

  /// Mengambil daftar event dari Supabase (jika tersedia).
  static Future<List<Map<String, dynamic>>> fetchEventsRaw() async {
    final client = _client;
    if (client == null) return const [];
    try {
      final rows = await client
          .from('events')
          .select()
          .eq('is_active', true)
          .order('event_date', ascending: true);
      return List<Map<String, dynamic>>.from(rows);
    } catch (e) {
      debugPrint('Supabase fetchEvents error: $e');
      return const [];
    }
  }

  /// Menyimpan/sinkronisasi katalog event lokal ke tabel `events` di Supabase.
  static Future<void> seedEventsIfEmpty(List<Event> events) async {
    final client = _client;
    if (client == null || events.isEmpty) return;
    try {
      final existing = await client.from('events').select('id').limit(1);
      if ((existing as List).isNotEmpty) return;

      final payload = events.map((e) {
        return {
          'id': e.id,
          'title': e.title,
          'organizer_name': e.organizerName,
          'description': e.description,
          'thumbnail_url': e.thumbnailUrl,
          'category': e.category,
          'event_date': e.eventDate.toIso8601String(),
          'venue': e.venue,
          'city': e.city,
          'is_online': e.isOnline,
          'online_platform': e.onlinePlatform,
          'is_active': e.isActive,
          'ticket_categories': e.ticketCategories
              .map((c) => {
                    'id': c.id,
                    'name': c.name,
                    'price': c.price,
                    'totalStock': c.totalStock,
                    'soldCount': c.soldCount,
                  })
              .toList(),
        };
      }).toList();

      await client.from('events').upsert(payload);
    } catch (e) {
      debugPrint('Supabase seedEvents error: $e');
    }
  }

  /// Menyimpan pesanan tiket ke tabel `orders` di Supabase agar tersinkron di Web & Mobile.
  static Future<void> recordOrder({
    required String orderId,
    required String userUid,
    required String eventId,
    required String ticketCategoryId,
    required int quantity,
    required int totalPrice,
    required String paymentMethod,
    required String buyerName,
    required String buyerEmail,
  }) async {
    final client = _client;
    if (client == null) return;
    try {
      await client.from('orders').upsert({
        'id': orderId,
        'user_uid': userUid,
        'event_id': eventId,
        'ticket_category_id': ticketCategoryId,
        'quantity': quantity,
        'total_price': totalPrice,
        'payment_method': paymentMethod,
        'status': 'paid',
        'buyer_name': buyerName,
        'buyer_email': buyerEmail,
      });
    } catch (e) {
      debugPrint('Supabase recordOrder error: $e');
    }
  }
}
