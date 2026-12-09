import 'package:flutter/foundation.dart';

enum ScanStatus { valid, alreadyUsed, notFound, wrongEvent }

@immutable
class ScanResult {
  const ScanResult({
    required this.status,
    this.ticketCode,
    this.holderName,
    this.category,
    this.quantity,
    this.usedAt,
    this.message,
    this.eventName,
  });

  final ScanStatus status;
  final String? ticketCode;
  final String? holderName;
  final String? category;
  final int? quantity;
  final DateTime? usedAt;
  final String? message;
  final String? eventName;

  bool get isValid => status == ScanStatus.valid;
  bool get isAlreadyUsed => status == ScanStatus.alreadyUsed;
  bool get isNotFound => status == ScanStatus.notFound;
  bool get isWrongEvent => status == ScanStatus.wrongEvent;
}
