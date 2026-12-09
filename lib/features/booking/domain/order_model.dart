enum OrderStatus {
  pending,
  paid,
  cancelled;

  String toMap() => name;

  static OrderStatus fromMap(String? value) {
    switch (value) {
      case 'paid':
        return OrderStatus.paid;
      case 'cancelled':
        return OrderStatus.cancelled;
      default:
        return OrderStatus.pending;
    }
  }
}

class BuyerInfo {
  final String name;
  final String email;
  final String phone;

  const BuyerInfo({
    required this.name,
    required this.email,
    required this.phone,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
    };
  }

  factory BuyerInfo.fromMap(Map<String, dynamic> map) {
    return BuyerInfo(
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
    );
  }
}

class OrderItem {
  final String ticketCategoryId;
  final String ticketCategoryName;
  final int quantity;
  final int pricePerTicket;

  const OrderItem({
    required this.ticketCategoryId,
    required this.ticketCategoryName,
    required this.quantity,
    required this.pricePerTicket,
  });

  int get subtotal => quantity * pricePerTicket;

  Map<String, dynamic> toMap() {
    return {
      'ticketCategoryId': ticketCategoryId,
      'ticketCategoryName': ticketCategoryName,
      'quantity': quantity,
      'pricePerTicket': pricePerTicket,
      'subtotal': subtotal,
    };
  }

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      ticketCategoryId: map['ticketCategoryId'] as String? ?? '',
      ticketCategoryName: map['ticketCategoryName'] as String? ?? '',
      quantity: (map['quantity'] as num?)?.toInt() ?? 0,
      pricePerTicket: (map['pricePerTicket'] as num?)?.toInt() ?? 0,
    );
  }

  OrderItem copyWith({
    String? ticketCategoryId,
    String? ticketCategoryName,
    int? quantity,
    int? pricePerTicket,
  }) {
    return OrderItem(
      ticketCategoryId: ticketCategoryId ?? this.ticketCategoryId,
      ticketCategoryName: ticketCategoryName ?? this.ticketCategoryName,
      quantity: quantity ?? this.quantity,
      pricePerTicket: pricePerTicket ?? this.pricePerTicket,
    );
  }
}

class Order {
  final String id;
  final String userId;
  final String eventId;
  final String eventTitle;
  final String eventDate; // stored as String for display e.g. "Sabtu, 15 November 2026"
  final String venue;
  final String ticketCategoryId;
  final String ticketCategoryName;
  final int quantity;
  final int pricePerTicket;
  final List<OrderItem> items;
  final int serviceFee;
  final int totalAmount;
  final String paymentMethod;
  final OrderStatus status;
  final BuyerInfo buyerInfo;
  final List<String> attendeeNames;
  final DateTime createdAt;
  final DateTime? paidAt;
  const Order({
    required this.id,
    required this.userId,
    required this.eventId,
    required this.eventTitle,
    required this.eventDate,
    required this.venue,
    required this.ticketCategoryId,
    required this.ticketCategoryName,
    required this.quantity,
    required this.pricePerTicket,
    this.items = const [],
    required this.serviceFee,
    required this.totalAmount,
    required this.paymentMethod,
    required this.status,
    required this.buyerInfo,
    this.attendeeNames = const [],
    required this.createdAt,
    this.paidAt,
  });
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'eventId': eventId,
      'eventTitle': eventTitle,
      'eventDate': eventDate,
      'venue': venue,
      'ticketCategoryId': ticketCategoryId,
      'ticketCategoryName': ticketCategoryName,
      'quantity': quantity,
      'pricePerTicket': pricePerTicket,
      'items': items.map((e) => e.toMap()).toList(),
      'serviceFee': serviceFee,
      'totalAmount': totalAmount,
      'paymentMethod': paymentMethod,
      'status': status.toMap(),
      'buyerInfo': buyerInfo.toMap(),
      'attendeeNames': attendeeNames,
      'createdAt': createdAt.toIso8601String(),
      'paidAt': paidAt?.toIso8601String(),
    };
  }

  factory Order.fromMap(Map<String, dynamic> map, [String? docId]) {
    return Order(
      id: (docId ?? map['id'] ?? '') as String,
      userId: map['userId'] as String? ?? '',
      eventId: map['eventId'] as String? ?? '',
      eventTitle: map['eventTitle'] as String? ?? '',
      eventDate: map['eventDate'] as String? ?? '',
      venue: map['venue'] as String? ?? '',
      ticketCategoryId: map['ticketCategoryId'] as String? ?? '',
      ticketCategoryName: map['ticketCategoryName'] as String? ?? '',
      quantity: (map['quantity'] as num?)?.toInt() ?? 0,
      pricePerTicket: (map['pricePerTicket'] as num?)?.toInt() ?? 0,
      items: (map['items'] as List<dynamic>?)
              ?.map((item) => OrderItem.fromMap(item as Map<String, dynamic>))
              .toList() ??
          (map['ticketCategoryId'] != null
              ? [
                  OrderItem(
                    ticketCategoryId: map['ticketCategoryId'] as String? ?? '',
                    ticketCategoryName:
                        map['ticketCategoryName'] as String? ?? '',
                    quantity: (map['quantity'] as num?)?.toInt() ?? 0,
                    pricePerTicket:
                        (map['pricePerTicket'] as num?)?.toInt() ?? 0,
                  ),
                ]
              : const []),
      serviceFee: (map['serviceFee'] as num?)?.toInt() ?? 0,
      totalAmount: (map['totalAmount'] as num?)?.toInt() ?? 0,
      paymentMethod: map['paymentMethod'] as String? ?? '',
      status: OrderStatus.fromMap(map['status'] as String?),
      buyerInfo: BuyerInfo.fromMap(
        (map['buyerInfo'] as Map<String, dynamic>?) ?? {},
      ),
      attendeeNames: (map['attendeeNames'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] is DateTime
              ? map['createdAt'] as DateTime
              : DateTime.tryParse(map['createdAt'].toString()) ?? DateTime.now())
          : DateTime.now(),
      paidAt: map['paidAt'] != null
          ? (map['paidAt'] is DateTime
              ? map['paidAt'] as DateTime
              : DateTime.tryParse(map['paidAt'].toString()))
          : null,
    );
  }
  Order copyWith({
    String? id,
    String? userId,
    String? eventId,
    String? eventTitle,
    String? eventDate,
    String? venue,
    String? ticketCategoryId,
    String? ticketCategoryName,
    int? quantity,
    int? pricePerTicket,
    List<OrderItem>? items,
    int? serviceFee,
    int? totalAmount,
    String? paymentMethod,
    OrderStatus? status,
    BuyerInfo? buyerInfo,
    List<String>? attendeeNames,
    DateTime? createdAt,
    DateTime? paidAt,
  }) {
    return Order(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      eventId: eventId ?? this.eventId,
      eventTitle: eventTitle ?? this.eventTitle,
      eventDate: eventDate ?? this.eventDate,
      venue: venue ?? this.venue,
      ticketCategoryId: ticketCategoryId ?? this.ticketCategoryId,
      ticketCategoryName: ticketCategoryName ?? this.ticketCategoryName,
      quantity: quantity ?? this.quantity,
      pricePerTicket: pricePerTicket ?? this.pricePerTicket,
      items: items ?? this.items,
      serviceFee: serviceFee ?? this.serviceFee,
      totalAmount: totalAmount ?? this.totalAmount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      status: status ?? this.status,
      buyerInfo: buyerInfo ?? this.buyerInfo,
      attendeeNames: attendeeNames ?? this.attendeeNames,
      createdAt: createdAt ?? this.createdAt,
      paidAt: paidAt ?? this.paidAt,
    );
  }
}
