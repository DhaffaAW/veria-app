import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import '../core/storage/local_storage_service.dart';
import '../../core/utils/ticket_code_generator.dart';
import '../features/booking/domain/order_model.dart';
import '../features/tickets/domain/ticket_model.dart';

enum ScanStatus {
  idle,
  loading,
  valid,
  alreadyUsed,
  notFound,
}

class ScanResult {
  final ScanStatus status;
  final Ticket? ticket;
  final String? message;

  const ScanResult({
    required this.status,
    this.ticket,
    this.message,
  });

  bool get isValid => status == ScanStatus.valid;
  bool get isAlreadyUsed => status == ScanStatus.alreadyUsed;
  bool get isNotFound => status == ScanStatus.notFound;
  bool get isIdle => status == ScanStatus.idle;
  bool get isLoading => status == ScanStatus.loading;
}

class TicketService {
  static const String _storageKey = 'local_tickets.json';
  final FirebaseFirestore? _firestore;
  static final Map<String, Ticket> _inMemoryTickets = {};

  TicketService({FirebaseFirestore? firestore})
      : _firestore = firestore;

  static Future<void> loadPersistedTickets() async {
    try {
      final data = await LocalStorageService.readJson(_storageKey);
      if (data is List) {
        for (final item in data) {
          if (item is Map<String, dynamic>) {
            final ticket = Ticket.fromMap(item, item['id'] as String?);
            _inMemoryTickets[ticket.id] = ticket;
          } else if (item is Map) {
            final map = Map<String, dynamic>.from(item);
            final ticket = Ticket.fromMap(map, map['id'] as String?);
            _inMemoryTickets[ticket.id] = ticket;
          }
        }
      }
    } catch (_) {}
  }

  static Future<void> _saveTickets() async {
    try {
      final list = _inMemoryTickets.values.map((t) => t.toMap()).toList();
      await LocalStorageService.saveJson(_storageKey, list);
    } catch (_) {}
  }

  CollectionReference<Map<String, dynamic>>? get _ticketsRef {
    try {
      return (_firestore ?? FirebaseFirestore.instance).collection('tickets');
    } catch (_) {
      return null;
    }
  }

  /// Issues [order.quantity] tickets for the given order and persists them.
  /// Returns the list of created tickets.
  Future<List<Ticket>> issueTickets(Order order) async {
    final List<Ticket> createdTickets = [];
    final now = DateTime.now();

    DateTime parsedDate;
    try {
      parsedDate = DateTime.parse(order.eventDate);
    } catch (_) {
      // Fallback if parsing fails: default to 30 days in future so it shows in 'Akan Datang'
      parsedDate = now.add(const Duration(days: 30));
    }
    int ticketSeq = 0;

    if (order.items.isNotEmpty) {
      // Generate tiket per item kategori yang dipesan (misal 2 Reguler, 1 VIP)
      for (final item in order.items) {
        for (int i = 0; i < item.quantity; i++) {
          final id = 'TCK-${DateTime.now().millisecondsSinceEpoch}-$ticketSeq';
          final code = TicketCodeGenerator.generate();
          final attendee = ticketSeq < order.attendeeNames.length
              ? order.attendeeNames[ticketSeq]
              : order.buyerInfo.name;

          final ticket = Ticket(
            id: id,
            orderId: order.id,
            userId: order.userId,
            eventId: order.eventId,
            eventTitle: order.eventTitle,
            venue: order.venue,
            ticketCode: code,
            ticketCategoryName: item.ticketCategoryName,
            eventDate: parsedDate,
            buyerInfo: order.buyerInfo,
            attendeeName: attendee,
            status: TicketStatus.active,
            issuedAt: now,
          );

          _inMemoryTickets[id] = ticket;
          createdTickets.add(ticket);
          ticketSeq++;
        }
      }
    } else {
      // Fallback single-category order
      for (int i = 0; i < order.quantity; i++) {
        final id = 'TCK-${DateTime.now().millisecondsSinceEpoch}-$ticketSeq';
        final code = TicketCodeGenerator.generate();
        final attendee = ticketSeq < order.attendeeNames.length
            ? order.attendeeNames[ticketSeq]
            : order.buyerInfo.name;

        final ticket = Ticket(
          id: id,
          orderId: order.id,
          userId: order.userId,
          eventId: order.eventId,
          eventTitle: order.eventTitle,
          venue: order.venue,
          ticketCode: code,
          ticketCategoryName: order.ticketCategoryName,
          eventDate: parsedDate,
          buyerInfo: order.buyerInfo,
          attendeeName: attendee,
          status: TicketStatus.active,
          issuedAt: now,
        );

        _inMemoryTickets[id] = ticket;
        createdTickets.add(ticket);
        ticketSeq++;
      }
    }
    try {
      final ref = _ticketsRef;
      if (ref != null) {
        final batch = (_firestore ?? FirebaseFirestore.instance).batch();
        for (final ticket in createdTickets) {
          final docRef = ref.doc(ticket.id);
          batch.set(docRef, ticket.toMap());
        }
        await batch.commit().timeout(const Duration(milliseconds: 1500));
      }
    } catch (_) {
      // In-memory cache is ready
    }

    _saveTickets();
    return createdTickets;
  }

  /// Streams active/all tickets for a specific user.
  Stream<List<Ticket>> getUserTickets(String userId) async* {
    List<Ticket> currentInMemory() {
      final list = _inMemoryTickets.values
          .where((t) => t.userId == userId || userId.startsWith('guest_demo_'))
          .toList()
        ..sort((a, b) => b.issuedAt.compareTo(a.issuedAt));
      return list;
    }

    // Emit local/in-memory tickets immediately so UI never hangs offline or in guest mode
    yield currentInMemory();

    if (userId.startsWith('guest_demo_')) {
      return;
    }

    try {
      final ref = _ticketsRef;
      if (ref != null) {
        await for (final snapshot
            in ref.where('userId', isEqualTo: userId).snapshots()) {
          final firestoreTickets = snapshot.docs
              .map((doc) => Ticket.fromMap(doc.data(), doc.id))
              .toList();
          final allMap = <String, Ticket>{};
          for (final t in currentInMemory()) {
            allMap[t.id] = t;
          }
          for (final t in firestoreTickets) {
            allMap[t.id] = t;
          }
          final merged = allMap.values.toList()
            ..sort((a, b) => b.issuedAt.compareTo(a.issuedAt));
          yield merged;
        }
      }
    } catch (_) {
      yield currentInMemory();
    }
  }

  /// Fetches a single ticket by its document ID.
  Future<Ticket?> getTicketById(String id) async {
    try {
      final ref = _ticketsRef;
      if (ref != null) {
        final docSnapshot = await ref
            .doc(id)
            .get()
            .timeout(const Duration(milliseconds: 1500));
        if (docSnapshot.exists && docSnapshot.data() != null) {
          return Ticket.fromMap(docSnapshot.data()!, docSnapshot.id);
        }
      }
    } catch (_) {}
    return _inMemoryTickets[id];
  }

  /// Streams real-time updates for a single ticket by its document ID.
  Stream<Ticket?> ticketStream(String id) async* {
    // Emit in-memory ticket first so guest/offline tickets open immediately
    if (_inMemoryTickets.containsKey(id)) {
      yield _inMemoryTickets[id];
    }

    try {
      final ref = _ticketsRef;
      if (ref != null) {
        await for (final snapshot in ref.doc(id).snapshots()) {
          if (!snapshot.exists || snapshot.data() == null) {
            yield _inMemoryTickets[id];
          } else {
            yield Ticket.fromMap(snapshot.data()!, snapshot.id);
          }
        }
        return;
      }
    } catch (_) {}

    yield _inMemoryTickets[id];
  }

  /// Finds and validates a ticket by ticketCode and eventId.
  Future<ScanResult> validateTicket(
    String ticketCode,
    String eventId,
    String panitiaUid,
  ) async {
    final cleanCode = ticketCode.trim().toUpperCase();

    try {
      final ref = _ticketsRef;
      if (ref != null) {
        Query<Map<String, dynamic>> queryRef = ref.where('ticketCode', isEqualTo: cleanCode);
        if (eventId.isNotEmpty) {
          queryRef = queryRef.where('eventId', isEqualTo: eventId);
        }
        final query = await queryRef
            .limit(1)
            .get()
            .timeout(const Duration(milliseconds: 1500));

        if (query.docs.isNotEmpty) {
          final ticketDoc = query.docs.first;
          final ticket = Ticket.fromMap(ticketDoc.data(), ticketDoc.id);
          return _evaluateTicket(ticket);
        }
      }
    } catch (_) {}

    // In-memory fallback
    final matches = _inMemoryTickets.values.where(
      (t) => t.ticketCode.toUpperCase() == cleanCode && (eventId.isEmpty || t.eventId == eventId),
    );

    if (matches.isEmpty) {
      return const ScanResult(
        status: ScanStatus.notFound,
        message: 'Tiket tidak ditemukan.',
      );
    }

    return _evaluateTicket(matches.first);
  }

  ScanResult _evaluateTicket(Ticket ticket) {
    if (ticket.isUsed) {
      return ScanResult(
        status: ScanStatus.alreadyUsed,
        ticket: ticket,
        message: 'Tiket sudah digunakan sebelumnya.',
      );
    }

    if (ticket.isCancelled) {
      return ScanResult(
        status: ScanStatus.notFound,
        ticket: ticket,
        message: 'Tiket telah dibatalkan.',
      );
    }

    return ScanResult(
      status: ScanStatus.valid,
      ticket: ticket,
      message: 'Tiket valid!',
    );
  }

  /// Marks a ticket as used by a panitia.
  Future<void> markTicketUsed(String ticketId, String panitiaUid) async {
    final existing = _inMemoryTickets[ticketId];
    if (existing != null) {
      _inMemoryTickets[ticketId] = existing.copyWith(
        status: TicketStatus.used,
        usedAt: DateTime.now(),
        usedByUid: panitiaUid,
      );
      _saveTickets();
    }
    try {
      final ref = _ticketsRef;
      if (ref != null) {
        await ref.doc(ticketId).update({
          'status': TicketStatus.used.toMap(),
          'usedAt': DateTime.now().toIso8601String(),
          'usedByUid': panitiaUid,
        });
      }
    } catch (_) {}
  }
}
