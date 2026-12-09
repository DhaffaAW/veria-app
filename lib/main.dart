import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/storage/local_storage_service.dart';
import 'core/utils/date_formatter.dart';
import 'services/dummy_event_data.dart';
import 'services/event_service.dart';
import 'services/order_service.dart';
import 'services/supabase_sync_service.dart';
import 'services/ticket_service.dart';
// Note: firebase_options.dart should be generated via `flutterfire configure`.
// A development placeholder is provided in firebase_options.dart.
import 'firebase_options.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DateFormatter.initialize();
  await LocalStorageService.initialize();
  await Future.wait([
    EventService.loadPersistedCounts(),
    TicketService.loadPersistedTickets(),
    OrderService.loadPersistedOrders(),
    SupabaseSyncService.initializeIfConfigured(),
  ]);
  await SupabaseSyncService.seedEventsIfEmpty(DummyEventData.events);
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase not yet configured: $e');
  }
  runApp(const ProviderScope(child: VeriaApp()));
}
