import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:veria/app/providers.dart';

void main() {
  test('filteredEventsProvider returns all 41 dummy events on initial state', () {
    final container = ProviderContainer();
    final events = container.read(filteredEventsProvider);
    expect(events.length, equals(41));
  });

  test('eventsProvider reduces remaining stock permanently when tickets are purchased', () {
    final container = ProviderContainer();
    final initialEvents = container.read(eventsProvider);
    final event1 = initialEvents.firstWhere((e) => e.id == 'event_1');
    final regCategory = event1.ticketCategories.firstWhere((c) => c.id == 'cat_sync_2');
    final initialRemaining = regCategory.remainingStock;

    // Simulasi pembelian 3 tiket
    container.read(eventsProvider.notifier).reduceStock(
      eventId: 'event_1',
      ticketCategoryId: 'cat_sync_2',
      count: 3,
    );

    final updatedEvents = container.read(eventsProvider);
    final updatedEvent1 = updatedEvents.firstWhere((e) => e.id == 'event_1');
    final updatedRegCat = updatedEvent1.ticketCategories.firstWhere((c) => c.id == 'cat_sync_2');

    expect(updatedRegCat.remainingStock, equals(initialRemaining - 3));
  });

  test('filteredEventsProvider filters by city correctly', () {
    final container = ProviderContainer();

    // Filter Bandung -> harus dapat 3 event Bandung
    container.read(selectedCityProvider.notifier).state = 'Bandung';
    final bandungEvents = container.read(filteredEventsProvider);
    expect(bandungEvents.length, equals(3));
    for (final e in bandungEvents) {
      expect(e.city, equals('Bandung'));
    }

    // Filter Bali -> harus dapat 2 event Bali
    container.read(selectedCityProvider.notifier).state = 'Bali';
    final baliEvents = container.read(filteredEventsProvider);
    expect(baliEvents.length, equals(2));
    expect(baliEvents.first.city, equals('Bali'));

    // Kembali ke Semua Kota -> harus dapat 41 event
    container.read(selectedCityProvider.notifier).state = 'Semua Kota';
    final allEvents = container.read(filteredEventsProvider);
    expect(allEvents.length, equals(41));
  });

  test('filteredEventsProvider filters by format (Online / Offline) correctly', () {
    final container = ProviderContainer();

    // Filter Online -> harus dapat 3 event daring
    container.read(selectedFormatProvider.notifier).state = 'Online';
    final onlineEvents = container.read(filteredEventsProvider);
    expect(onlineEvents.length, equals(3));
    for (final e in onlineEvents) {
      expect(e.isOnline, isTrue);
      expect(e.seatMapZones, isEmpty);
    }

    // Filter Offline -> harus dapat 38 event offline
    container.read(selectedFormatProvider.notifier).state = 'Offline';
    final offlineEvents = container.read(filteredEventsProvider);
    expect(offlineEvents.length, equals(38));
    for (final e in offlineEvents) {
      expect(e.isOnline, isFalse);
    }
  });

  test('filteredEventsProvider filters Olahraga in Jakarta correctly', () {
    final container = ProviderContainer();

    container.read(selectedCategoryProvider.notifier).state = 'Olahraga';
    container.read(selectedCityProvider.notifier).state = 'Jakarta';
    final results = container.read(filteredEventsProvider);

    expect(results, isNotEmpty);
    for (final e in results) {
      expect(e.category, equals('Olahraga'));
      expect(e.city, equals('Jakarta'));
    }
  });

  test('trendingEventsProvider returns top 5 and updates dynamically on sales', () {
    final container = ProviderContainer();
    final initialTrending = container.read(trendingEventsProvider);

    expect(initialTrending.length, equals(5));
    for (int i = 0; i < initialTrending.length - 1; i++) {
      expect(
        initialTrending[i].trendingScore >= initialTrending[i + 1].trendingScore,
        isTrue,
      );
    }

    // Pick a non-top-1 event and simulate a big ticket rush
    final allEvents = container.read(eventsProvider);
    final candidate = allEvents.firstWhere(
      (e) => e.id != initialTrending.first.id && !e.isSoldOut && e.totalRemainingStock > 10,
    );
    final cat = candidate.ticketCategories.firstWhere((c) => c.remainingStock > 10);

    container.read(eventsProvider.notifier).reduceStock(
      eventId: candidate.id,
      ticketCategoryId: cat.id,
      count: cat.remainingStock - 1,
    );

    final updatedTrending = container.read(trendingEventsProvider);
    expect(updatedTrending.length, equals(5));
    expect(updatedTrending.any((e) => e.id == candidate.id), isTrue);
  });
}
