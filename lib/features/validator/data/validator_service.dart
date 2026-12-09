import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../services/ticket_service.dart' as ts;
import '../domain/scan_result.dart';

class ValidatorService {
  ValidatorService(this._firestore, {ts.TicketService? ticketService})
      : _ticketService = ticketService;

  final FirebaseFirestore _firestore;
  final ts.TicketService? _ticketService;

  /// Returns all active events.
  Future<List<Map<String, dynamic>>> getEventsForPanitia(String uid) async {
    try {
      final snap = await _firestore
          .collection('events')
          .where('isActive', isEqualTo: true)
          .get()
          .timeout(const Duration(milliseconds: 1500));
      if (snap.docs.isNotEmpty) {
        return snap.docs.map((d) => {'id': d.id, ...d.data()}).toList();
      }
    } catch (_) {}
    return [];
  }

  /// Validates [code] (e.g. "VER-A8B3K1") and marks it used if valid for [eventId].
  Future<ScanResult> validateCode(
    String code,
    String panitiaUid, {
    String? eventId,
  }) async {
    final cleanCode = code.trim().toUpperCase();

    // 1. Cek di Firestore jika ada dengan timeout 1.5 detik
    try {
      final snap = await _firestore
          .collection('tickets')
          .where('ticketCode', isEqualTo: cleanCode)
          .limit(1)
          .get()
          .timeout(const Duration(milliseconds: 1500));

      if (snap.docs.isNotEmpty) {
        final doc = snap.docs.first;
        final data = doc.data();

        final ticketEventId = data['eventId'] as String? ?? '';
        final ticketEventName = data['eventName'] as String? ?? 'Event lain';

        // Cek kecocokan event jika eventId diberikan
        if (eventId != null && eventId.isNotEmpty && ticketEventId.isNotEmpty && ticketEventId != eventId) {
          return ScanResult(
            status: ScanStatus.wrongEvent,
            ticketCode: cleanCode,
            eventName: ticketEventName,
          );
        }

        final statusStr = data['status'] as String?;
        final isAlreadyUsed = data['isUsed'] == true || statusStr == 'used';

        if (isAlreadyUsed) {
          final usedAt = data['usedAt'] is Timestamp
              ? (data['usedAt'] as Timestamp).toDate()
              : DateTime.tryParse(data['usedAt']?.toString() ?? '');
          return ScanResult(
            status: ScanStatus.alreadyUsed,
            ticketCode: cleanCode,
            holderName: (data['buyerInfo'] as Map<String, dynamic>?)?['name'] as String? ?? data['holderName'] as String?,
            category: data['ticketCategoryName'] as String? ?? data['category'] as String?,
            quantity: (data['quantity'] as num?)?.toInt() ?? 1,
            usedAt: usedAt,
          );
        }

        // Mark as used
        try {
          await doc.reference.update({
            'isUsed': true,
            'status': 'used',
            'usedAt': FieldValue.serverTimestamp(),
            'validatedBy': panitiaUid,
          }).timeout(const Duration(milliseconds: 1500));
        } catch (_) {}

        return ScanResult(
          status: ScanStatus.valid,
          ticketCode: cleanCode,
          holderName: (data['buyerInfo'] as Map<String, dynamic>?)?['name'] as String? ?? data['holderName'] as String?,
          category: data['ticketCategoryName'] as String? ?? data['category'] as String?,
          quantity: (data['quantity'] as num?)?.toInt() ?? 1,
        );
      }
    } catch (_) {}

    // 2. Cek di inMemoryTickets dari TicketService jika Firestore kosong/offline/belum aktif
    final ticketService = _ticketService;
    if (ticketService != null) {
      final inMemResult = await ticketService.validateTicket(cleanCode, '', panitiaUid);
      if (inMemResult.ticket != null) {
        final t = inMemResult.ticket!;

        // Cek kecocokan event
        if (eventId != null && eventId.isNotEmpty && t.eventId.isNotEmpty && t.eventId != eventId) {
          return ScanResult(
            status: ScanStatus.wrongEvent,
            ticketCode: cleanCode,
            eventName: t.eventTitle,
          );
        }

        if (inMemResult.isAlreadyUsed) {
          return ScanResult(
            status: ScanStatus.alreadyUsed,
            ticketCode: cleanCode,
            holderName: (t.attendeeName != null && t.attendeeName!.isNotEmpty)
                ? t.attendeeName!
                : t.buyerInfo.name,
            category: t.ticketCategoryName,
            quantity: 1,
            usedAt: t.usedAt,
          );
        }

        // Tandai tiket sebagai used
        await ticketService.markTicketUsed(t.id, panitiaUid);

        return ScanResult(
          status: ScanStatus.valid,
          ticketCode: cleanCode,
          holderName: (t.attendeeName != null && t.attendeeName!.isNotEmpty)
              ? t.attendeeName!
              : t.buyerInfo.name,
          category: t.ticketCategoryName,
          quantity: 1,
        );
      }
    }

    return const ScanResult(status: ScanStatus.notFound);
  }
}
