import '../core/storage/local_storage_service.dart';
import '../features/events/domain/event_model.dart';
import 'dummy_event_data.dart';

class EventService {
  static const String _storageKey = 'event_sold_counts.json';
  List<Event> _events = List.from(DummyEventData.events);
  static Map<String, int> _persistedSoldCount = {};

  EventService() {
    _applyPersistedCounts();
  }

  static Future<void> loadPersistedCounts() async {
    try {
      final data = await LocalStorageService.readJson(_storageKey);
      if (data is Map) {
        _persistedSoldCount = data.map((k, v) => MapEntry(k.toString(), (v as num).toInt()));
      }
    } catch (_) {}
  }

  void _applyPersistedCounts() {
    if (_persistedSoldCount.isEmpty) return;
    _events = _events.map((event) {
      final updatedCategories = event.ticketCategories.map((cat) {
        final key = '${event.id}_${cat.id}';
        final addedSold = _persistedSoldCount[key] ?? 0;
        if (addedSold > 0) {
          return cat.copyWith(soldCount: cat.soldCount + addedSold);
        }
        return cat;
      }).toList();

      return Event(
        id: event.id,
        title: event.title,
        organizerName: event.organizerName,
        description: event.description,
        thumbnailUrl: event.thumbnailUrl,
        category: event.category,
        eventDate: event.eventDate,
        venue: event.venue,
        city: event.city,
        ticketCategories: updatedCategories,
        panitiaUids: event.panitiaUids,
        isActive: event.isActive,
        createdAt: event.createdAt,
        seatMapZones: event.seatMapZones,
        seatMapLayout: event.seatMapLayout,
        isOnline: event.isOnline,
        onlinePlatform: event.onlinePlatform,
        meetingLink: event.meetingLink,
      );
    }).toList();
  }

  /// Returns all available events.
  List<Event> getEvents() {
    return List.unmodifiable(_events);
  }

  /// Finds an event by its ID.
  Future<Event?> getEventById(String id) async {
    try {
      return _events.firstWhere((event) => event.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Synchronous event getter for reactive consumers
  Event? getEventByIdSync(String id) {
    try {
      return _events.firstWhere((event) => event.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Filters events by category (e.g. 'Semua', 'Musik', 'Olahraga', 'Seni', 'Seminar').
  Future<List<Event>> getEventsByCategory(String category) async {
    if (category.isEmpty || category.toLowerCase() == 'semua') {
      return List.unmodifiable(_events);
    }
    return _events
        .where((e) => e.category.toLowerCase() == category.toLowerCase())
        .toList();
  }

  /// Searches events by title, description, venue, or city.
  Future<List<Event>> searchEvents(String query) async {
    if (query.trim().isEmpty) {
      return List.unmodifiable(_events);
    }
    final q = query.trim().toLowerCase();
    return _events.where((e) {
      return e.title.toLowerCase().contains(q) ||
          e.description.toLowerCase().contains(q) ||
          e.venue.toLowerCase().contains(q) ||
          e.city.toLowerCase().contains(q) ||
          e.category.toLowerCase().contains(q);
    }).toList();
  }

  /// Updates ticket category sold count locally for simulated booking
  void incrementSoldCount(String eventId, String ticketCategoryId, int count) {
    final key = '${eventId}_$ticketCategoryId';
    _persistedSoldCount[key] = (_persistedSoldCount[key] ?? 0) + count;
    LocalStorageService.saveJson(_storageKey, _persistedSoldCount);

    _events = _events.map((event) {
      if (event.id != eventId) return event;
      final updatedCategories = event.ticketCategories.map((cat) {
        if (cat.id != ticketCategoryId) return cat;
        return cat.copyWith(soldCount: cat.soldCount + count);
      }).toList();
      return Event(
        id: event.id,
        title: event.title,
        organizerName: event.organizerName,
        description: event.description,
        thumbnailUrl: event.thumbnailUrl,
        category: event.category,
        eventDate: event.eventDate,
        venue: event.venue,
        city: event.city,
        ticketCategories: updatedCategories,
        panitiaUids: event.panitiaUids,
        isActive: event.isActive,
        createdAt: event.createdAt,
        seatMapZones: event.seatMapZones,
        seatMapLayout: event.seatMapLayout,
        isOnline: event.isOnline,
        onlinePlatform: event.onlinePlatform,
        meetingLink: event.meetingLink,
      );
    }).toList();
  }
}
