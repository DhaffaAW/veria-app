extension DateTimeExt on DateTime {
  bool get isUpcoming => isAfter(DateTime.now());
  bool get isPast => isBefore(DateTime.now());
}
