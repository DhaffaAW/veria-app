import 'package:flutter/material.dart' show Color;

/// Tipe layout venue yang menentukan tampilan peta tempat duduk.
enum SeatMapLayout {
  concert,    // panggung atas tengah, zona di bawahnya
  theater,    // panggung atas, baris kursi berkursi
  stadium,    // panggung bawah/lapangan, tribun melingkar
  conference, // podium depan, meja kursi baris
}

/// Satu zona pada peta tempat duduk (misalnya VIP, VVIP, Festival).
class SeatMapZone {
  /// Nama zona — harus cocok dengan [TicketCategory.name] agar bisa di-highlight.
  final String name;
  final Color color;
  /// Posisi & ukuran zona dalam koordinat 0.0–1.0 relatif lebar × tinggi canvas.
  final double left;
  final double top;
  final double width;
  final double height;
  final bool isSeated;

  const SeatMapZone({
    required this.name,
    required this.color,
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    this.isSeated = false,
  });
}

class TicketCategory {
  final String id;
  final String name;
  final int price;
  final int totalStock;
  final int soldCount;
  final String? description;

  const TicketCategory({
    required this.id,
    required this.name,
    required this.price,
    required this.totalStock,
    required this.soldCount,
    this.description,
  });

  int get remainingStock => totalStock - soldCount;
  bool get isSoldOut => remainingStock <= 0;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'totalStock': totalStock,
      'soldCount': soldCount,
      'description': description,
    };
  }

  factory TicketCategory.fromMap(Map<String, dynamic> map) {
    return TicketCategory(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      price: (map['price'] as num?)?.toInt() ?? 0,
      totalStock: (map['totalStock'] as num?)?.toInt() ?? 0,
      soldCount: (map['soldCount'] as num?)?.toInt() ?? 0,
      description: map['description'] as String?,
    );
  }

  TicketCategory copyWith({
    String? id,
    String? name,
    int? price,
    int? totalStock,
    int? soldCount,
    String? description,
  }) {
    return TicketCategory(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      totalStock: totalStock ?? this.totalStock,
      soldCount: soldCount ?? this.soldCount,
      description: description ?? this.description,
    );
  }
}

class Event {
  final String id;
  final String title;
  final String organizerName;
  final String description;
  final String thumbnailUrl;
  final String category;
  final DateTime eventDate;
  final String venue;
  final String city;
  final List<TicketCategory> ticketCategories;
  final List<String> panitiaUids;
  final bool isActive;
  final DateTime createdAt;
  final List<SeatMapZone> seatMapZones;
  final SeatMapLayout seatMapLayout;
  final bool isOnline;
  final String? onlinePlatform; // e.g. 'Zoom Cloud Meetings', 'Google Meet', 'YouTube Live'
  final String? meetingLink;

  const Event({
    required this.id,
    required this.title,
    required this.organizerName,
    required this.description,
    required this.thumbnailUrl,
    required this.category,
    required this.eventDate,
    required this.venue,
    required this.city,
    required this.ticketCategories,
    required this.panitiaUids,
    this.isActive = true,
    required this.createdAt,
    this.seatMapZones = const [],
    this.seatMapLayout = SeatMapLayout.concert,
    this.isOnline = false,
    this.onlinePlatform,
    this.meetingLink,
  });

  int get minPrice {
    if (ticketCategories.isEmpty) return 0;
    return ticketCategories.map((c) => c.price).reduce((a, b) => a < b ? a : b);
  }

  bool get isSoldOut {
    return ticketCategories.every((cat) => cat.isSoldOut);
  }

  int get totalRemainingStock {
    if (ticketCategories.isEmpty) return 0;
    return ticketCategories.fold(0, (sum, cat) => sum + cat.remainingStock);
  }

  int get totalStock {
    if (ticketCategories.isEmpty) return 0;
    return ticketCategories.fold(0, (sum, cat) => sum + cat.totalStock);
  }

  int get totalSoldCount => totalStock - totalRemainingStock;

  double get soldRatio => totalStock > 0 ? totalSoldCount / totalStock : 0.0;

  /// Dynamic popularity score based on sell-through ratio and total tickets sold.
  double get trendingScore => (soldRatio * 1000) + (totalSoldCount * 1.5);
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'organizerName': organizerName,
      'description': description,
      'thumbnailUrl': thumbnailUrl,
      'category': category,
      'eventDate': eventDate.toIso8601String(),
      'venue': venue,
      'city': city,
      'ticketCategories': ticketCategories.map((c) => c.toMap()).toList(),
      'panitiaUids': panitiaUids,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'isOnline': isOnline,
      'onlinePlatform': onlinePlatform,
      'meetingLink': meetingLink,
    };
  }

  factory Event.fromMap(Map<String, dynamic> map, [String? docId]) {
    return Event(
      id: (docId ?? map['id'] ?? '') as String,
      title: map['title'] as String? ?? '',
      organizerName: map['organizerName'] as String? ?? '',
      description: map['description'] as String? ?? '',
      thumbnailUrl: map['thumbnailUrl'] as String? ?? '',
      category: map['category'] as String? ?? '',
      isOnline: map['isOnline'] as bool? ?? false,
      onlinePlatform: map['onlinePlatform'] as String?,
      meetingLink: map['meetingLink'] as String?,
      eventDate: map['eventDate'] != null
          ? (map['eventDate'] is DateTime
              ? map['eventDate'] as DateTime
              : DateTime.tryParse(map['eventDate'].toString()) ?? DateTime.now())
          : DateTime.now(),
      venue: map['venue'] as String? ?? '',
      city: map['city'] as String? ?? '',
      ticketCategories: (map['ticketCategories'] as List<dynamic>?)
              ?.map((item) => TicketCategory.fromMap(item as Map<String, dynamic>))
              .toList() ??
          [],
      panitiaUids: (map['panitiaUids'] as List<dynamic>?)
              ?.map((item) => item.toString())
              .toList() ??
          [],
      isActive: map['isActive'] as bool? ?? true,
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] is DateTime
              ? map['createdAt'] as DateTime
              : DateTime.tryParse(map['createdAt'].toString()) ?? DateTime.now())
          : DateTime.now(),
    );
  }
}
