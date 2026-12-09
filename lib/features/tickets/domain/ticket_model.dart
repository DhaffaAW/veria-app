import '../../booking/domain/order_model.dart';

enum TicketStatus {
  active,
  used,
  cancelled;

  String toMap() => name;

  static TicketStatus fromMap(String? value) {
    switch (value) {
      case 'used':
        return TicketStatus.used;
      case 'cancelled':
        return TicketStatus.cancelled;
      default:
        return TicketStatus.active;
    }
  }
}

class Ticket {
  final String id;
  final String orderId;
  final String userId;
  final String eventId;
  final String eventTitle;
  final String venue;
  final String ticketCode;
  final String ticketCategoryName;
  final DateTime eventDate;
  final BuyerInfo buyerInfo;
  final String? attendeeName;
  final TicketStatus status;
  final DateTime issuedAt;
  final DateTime? usedAt;
  final String? usedByUid;
  const Ticket({
    required this.id,
    required this.orderId,
    required this.userId,
    required this.eventId,
    required this.eventTitle,
    required this.venue,
    required this.ticketCode,
    required this.ticketCategoryName,
    required this.eventDate,
    required this.buyerInfo,
    this.attendeeName,
    required this.status,
    required this.issuedAt,
    this.usedAt,
    this.usedByUid,
  });
  bool get isActive => status == TicketStatus.active;
  bool get isUsed => status == TicketStatus.used;
  bool get isCancelled => status == TicketStatus.cancelled;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'orderId': orderId,
      'userId': userId,
      'eventId': eventId,
      'eventTitle': eventTitle,
      'venue': venue,
      'ticketCode': ticketCode,
      'ticketCategoryName': ticketCategoryName,
      'eventDate': eventDate.toIso8601String(),
      'buyerInfo': buyerInfo.toMap(),
      'attendeeName': attendeeName ?? buyerInfo.name,
      'status': status.toMap(),
      'issuedAt': issuedAt.toIso8601String(),
      'usedAt': usedAt?.toIso8601String(),
    };
  }

  factory Ticket.fromMap(Map<String, dynamic> map, [String? docId]) {
    return Ticket(
      id: (docId ?? map['id'] ?? '') as String,
      orderId: map['orderId'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      eventId: map['eventId'] as String? ?? '',
      eventTitle: map['eventTitle'] as String? ?? '',
      venue: map['venue'] as String? ?? '',
      ticketCode: map['ticketCode'] as String? ?? '',
      ticketCategoryName: map['ticketCategoryName'] as String? ?? '',
      eventDate: map['eventDate'] != null
          ? (map['eventDate'] is DateTime
              ? map['eventDate'] as DateTime
              : DateTime.tryParse(map['eventDate'].toString()) ?? DateTime.now())
          : DateTime.now(),
      buyerInfo: BuyerInfo.fromMap(
        (map['buyerInfo'] as Map<String, dynamic>?) ?? {},
      ),
      attendeeName: (map['attendeeName'] as String?)?.isNotEmpty == true
          ? map['attendeeName'] as String
          : (map['buyerInfo']?['name'] as String?),
      status: TicketStatus.fromMap(map['status'] as String?),
      issuedAt: map['issuedAt'] != null
          ? (map['issuedAt'] is DateTime
              ? map['issuedAt'] as DateTime
              : DateTime.tryParse(map['issuedAt'].toString()) ?? DateTime.now())
          : DateTime.now(),
      usedAt: map['usedAt'] != null
          ? (map['usedAt'] is DateTime
              ? map['usedAt'] as DateTime
              : DateTime.tryParse(map['usedAt'].toString()))
          : null,
      usedByUid: map['usedByUid'] as String?,
    );
  }

  Ticket copyWith({
    String? id,
    String? orderId,
    String? userId,
    String? eventId,
    String? eventTitle,
    String? venue,
    String? ticketCode,
    String? ticketCategoryName,
    DateTime? eventDate,
    BuyerInfo? buyerInfo,
    String? attendeeName,
    TicketStatus? status,
    DateTime? issuedAt,
    DateTime? usedAt,
    String? usedByUid,
  }) {
    return Ticket(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      userId: userId ?? this.userId,
      eventId: eventId ?? this.eventId,
      eventTitle: eventTitle ?? this.eventTitle,
      venue: venue ?? this.venue,
      ticketCode: ticketCode ?? this.ticketCode,
      ticketCategoryName: ticketCategoryName ?? this.ticketCategoryName,
      eventDate: eventDate ?? this.eventDate,
      buyerInfo: buyerInfo ?? this.buyerInfo,
      attendeeName: attendeeName ?? this.attendeeName,
      status: status ?? this.status,
      issuedAt: issuedAt ?? this.issuedAt,
      usedAt: usedAt ?? this.usedAt,
      usedByUid: usedByUid ?? this.usedByUid,
    );
  }
}
