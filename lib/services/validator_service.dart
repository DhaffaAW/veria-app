import '../features/events/domain/event_model.dart';
import 'dummy_event_data.dart';
import 'ticket_service.dart';

class ValidatorService {
  final TicketService _ticketService;

  ValidatorService({TicketService? ticketService})
      : _ticketService = ticketService ?? TicketService();

  /// Returns events that panitia can validate.
  /// For prototype demo purposes, returns all events or events where panitiaUids contains uid.
  Future<List<Event>> getEventsForPanitia(String uid) async {
    final panitiaEvents = DummyEventData.events
        .where((e) => e.panitiaUids.contains(uid))
        .toList();

    // In prototype, if user is not explicitly registered in panitiaUids,
    // allow validating all events for demo purposes.
    if (panitiaEvents.isEmpty) {
      return List.unmodifiable(DummyEventData.events);
    }
    return panitiaEvents;
  }

  /// Validates a ticket code for a specific event.
  Future<ScanResult> validateTicketCode(
    String code,
    String eventId,
    String panitiaUid,
  ) async {
    return await _ticketService.validateTicket(code, eventId, panitiaUid);
  }

  /// Marks a validated ticket as used.
  Future<void> markTicketUsed(String ticketId, String panitiaUid) async {
    await _ticketService.markTicketUsed(ticketId, panitiaUid);
  }
}
