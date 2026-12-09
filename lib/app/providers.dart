import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/auth/domain/user_profile_model.dart';
import '../features/events/domain/event_model.dart';
import '../features/ml/veria_ml_engine.dart';
import '../features/booking/domain/order_model.dart';
import '../features/tickets/domain/ticket_model.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../services/event_service.dart';
import '../services/order_service.dart';
import '../services/ticket_service.dart';
import '../services/validator_service.dart';

export '../features/auth/domain/user_profile_model.dart';
export '../features/events/domain/event_model.dart';
export '../features/booking/domain/order_model.dart';
export '../features/tickets/domain/ticket_model.dart';
export '../services/ticket_service.dart' show ScanResult, ScanStatus;

// ---------------------------------------------------------------------------
// Service providers
// ---------------------------------------------------------------------------

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

final userServiceProvider = Provider<UserService>((ref) => UserService());

final eventServiceProvider = Provider<EventService>((ref) => EventService());

final orderServiceProvider = Provider<OrderService>((ref) => OrderService());

final ticketServiceProvider = Provider<TicketService>((ref) => TicketService());

final validatorServiceProvider =
    Provider<ValidatorService>((ref) => ValidatorService());

// ---------------------------------------------------------------------------
// Auth state & Guest / Demo Mode
// ---------------------------------------------------------------------------

/// Local guest user for demo mode when Firebase is not connected yet
final guestUserProvider = StateProvider<UserProfile?>((ref) => null);

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.read(authServiceProvider).authStateChanges;
});

// ---------------------------------------------------------------------------
// Current user profile
// ---------------------------------------------------------------------------

final currentUserProfileProvider = StreamProvider<UserProfile?>((ref) {
  final guest = ref.watch(guestUserProvider);
  if (guest != null) {
    return Stream.value(guest);
  }
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) => user != null
        ? ref.read(userServiceProvider).userProfileStream(user.uid)
        : Stream.value(null),
    loading: () => Stream.value(null),
    error: (_, __) => Stream.value(null),
  );
});

/// Local toggle for prototype demo ("Masuk sebagai Panitia")
final isPanitiaModeProvider = StateProvider<bool>((ref) => false);
// ---------------------------------------------------------------------------
// Events
// ---------------------------------------------------------------------------
class EventsNotifier extends StateNotifier<List<Event>> {
  final EventService _eventService;

  EventsNotifier(this._eventService) : super(_eventService.getEvents());

  void refresh() {
    state = _eventService.getEvents();
  }

  void reduceStock({
    required String eventId,
    required String ticketCategoryId,
    required int count,
  }) {
    _eventService.incrementSoldCount(eventId, ticketCategoryId, count);
    state = _eventService.getEvents();
  }
}

final eventsProvider =
    StateNotifierProvider<EventsNotifier, List<Event>>((ref) {
  final eventService = ref.watch(eventServiceProvider);
  return EventsNotifier(eventService);
});

/// Top 5 currently trending events, dynamically ordered by demand & ticket sales.
final trendingEventsProvider = Provider<List<Event>>((ref) {
  final events = ref.watch(eventsProvider);
  final active = events.where((e) => e.isActive && !e.isSoldOut).toList();
  active.sort((a, b) => b.trendingScore.compareTo(a.trendingScore));
  return active.take(5).toList();
});

/// Hasil analisis Machine Learning (K-Means Clustering & Multiple Linear Regression).
final eventMlInsightsProvider = Provider<Map<String, EventMlInsight>>((ref) {
  final events = ref.watch(eventsProvider);
  return VeriaMlEngine.analyzeEvents(events);
});
final eventSearchQueryProvider = StateProvider<String>((ref) => '');

final selectedCategoryProvider = StateProvider<String>((ref) => 'Semua');

final selectedCityProvider = StateProvider<String>((ref) => 'Semua Kota');

/// 'Semua', 'Offline' (Tatap Muka), 'Online' (Daring)
final selectedFormatProvider = StateProvider<String>((ref) => 'Semua');

final selectedDateProvider = StateProvider<DateTime?>((ref) => null);

/// 'Semua Tanggal', 'Bulan Ini', 'Bulan Depan', or 'Pilih Tanggal'
final selectedDateFilterModeProvider =
    StateProvider<String>((ref) => 'Semua Tanggal');

final filteredEventsProvider = Provider<List<Event>>((ref) {
  final query = ref.watch(eventSearchQueryProvider);
  final cat = ref.watch(selectedCategoryProvider);
  final city = ref.watch(selectedCityProvider);
  final format = ref.watch(selectedFormatProvider);
  final selectedDate = ref.watch(selectedDateProvider);
  final dateMode = ref.watch(selectedDateFilterModeProvider);
  final events = ref.watch(eventsProvider);
  final now = DateTime.now();

  return events.where((e) {
    final matchCat = cat == 'Semua' || e.category == cat;
    final matchCity = city == 'Semua Kota' ||
        e.city.toLowerCase() == city.toLowerCase();
    final matchFormat = format == 'Semua' ||
        (format == 'Online' && e.isOnline) ||
        (format == 'Offline' && !e.isOnline);
    final matchQ = query.isEmpty ||
        e.title.toLowerCase().contains(query.toLowerCase()) ||
        e.venue.toLowerCase().contains(query.toLowerCase()) ||
        e.city.toLowerCase().contains(query.toLowerCase()) ||
        (e.onlinePlatform?.toLowerCase().contains(query.toLowerCase()) ?? false);

    bool matchDate = true;
    if (dateMode == 'Bulan Ini') {
      matchDate =
          e.eventDate.year == now.year && e.eventDate.month == now.month;
    } else if (dateMode == 'Bulan Depan') {
      final nextMonth = now.month == 12 ? 1 : now.month + 1;
      final nextYear = now.month == 12 ? now.year + 1 : now.year;
      matchDate =
          e.eventDate.year == nextYear && e.eventDate.month == nextMonth;
    } else if (selectedDate != null) {
      matchDate = e.eventDate.year == selectedDate.year &&
          e.eventDate.month == selectedDate.month &&
          e.eventDate.day == selectedDate.day;
    }

    return matchCat && matchCity && matchFormat && matchQ && matchDate && e.isActive;
  }).toList();
});

// ---------------------------------------------------------------------------
// User tickets
// ---------------------------------------------------------------------------

final userTicketsProvider = StreamProvider<List<Ticket>>((ref) {
  final guest = ref.watch(guestUserProvider);
  final user = ref.watch(authStateProvider).valueOrNull;
  final effectiveUid = guest?.uid ?? user?.uid;
  if (effectiveUid == null) return Stream.value([]);
  return ref.read(ticketServiceProvider).getUserTickets(effectiveUid);
});

// ---------------------------------------------------------------------------
// Booking state
// ---------------------------------------------------------------------------

class BookingState {
  final Event? event;
  final String? selectedCategoryId; // backward-compatibility: category utama
  final int quantity; // total quantity seluruh tiket
  final Map<String, int> selectedQuantities; // categoryId -> qty
  final BuyerInfo? buyerInfo;
  final List<String> attendeeNames;
  final String? paymentMethod;
  final Order? pendingOrder;

  const BookingState({
    this.event,
    this.selectedCategoryId,
    this.quantity = 1,
    this.selectedQuantities = const {},
    this.buyerInfo,
    this.attendeeNames = const [],
    this.paymentMethod,
    this.pendingOrder,
  });

  int get totalQuantity {
    if (selectedQuantities.isNotEmpty) {
      return selectedQuantities.values.fold(0, (sum, q) => sum + q);
    }
    return quantity;
  }

  int calculateSubtotal(Event? event) {
    if (event == null) return 0;
    if (selectedQuantities.isNotEmpty) {
      int sum = 0;
      for (final entry in selectedQuantities.entries) {
        final cat = event.ticketCategories.firstWhere(
          (c) => c.id == entry.key,
          orElse: () => event.ticketCategories.first,
        );
        sum += cat.price * entry.value;
      }
      return sum;
    }
    if (selectedCategoryId != null) {
      final cat = event.ticketCategories.firstWhere(
        (c) => c.id == selectedCategoryId,
        orElse: () => event.ticketCategories.first,
      );
      return cat.price * quantity;
    }
    return 0;
  }

  List<OrderItem> toOrderItems(Event? event) {
    if (event == null) return const [];
    if (selectedQuantities.isNotEmpty) {
      final items = <OrderItem>[];
      for (final entry in selectedQuantities.entries) {
        if (entry.value <= 0) continue;
        final cat = event.ticketCategories.firstWhere(
          (c) => c.id == entry.key,
          orElse: () => event.ticketCategories.first,
        );
        items.add(
          OrderItem(
            ticketCategoryId: cat.id,
            ticketCategoryName: cat.name,
            quantity: entry.value,
            pricePerTicket: cat.price,
          ),
        );
      }
      return items;
    }
    if (selectedCategoryId != null) {
      final cat = event.ticketCategories.firstWhere(
        (c) => c.id == selectedCategoryId,
        orElse: () => event.ticketCategories.first,
      );
      return [
        OrderItem(
          ticketCategoryId: cat.id,
          ticketCategoryName: cat.name,
          quantity: quantity,
          pricePerTicket: cat.price,
        ),
      ];
    }
    return const [];
  }

  BookingState copyWith({
    Event? event,
    String? selectedCategoryId,
    int? quantity,
    Map<String, int>? selectedQuantities,
    BuyerInfo? buyerInfo,
    List<String>? attendeeNames,
    String? paymentMethod,
    Order? pendingOrder,
    bool clearEvent = false,
    bool clearSelectedCategoryId = false,
    bool clearBuyerInfo = false,
    bool clearPaymentMethod = false,
    bool clearPendingOrder = false,
  }) {
    return BookingState(
      event: clearEvent ? null : (event ?? this.event),
      selectedCategoryId: clearSelectedCategoryId
          ? null
          : (selectedCategoryId ?? this.selectedCategoryId),
      quantity: quantity ?? this.quantity,
      selectedQuantities: selectedQuantities ?? this.selectedQuantities,
      buyerInfo: clearBuyerInfo ? null : (buyerInfo ?? this.buyerInfo),
      attendeeNames: attendeeNames ?? this.attendeeNames,
      paymentMethod:
          clearPaymentMethod ? null : (paymentMethod ?? this.paymentMethod),
      pendingOrder:
          clearPendingOrder ? null : (pendingOrder ?? this.pendingOrder),
    );
  }
}

class BookingNotifier extends StateNotifier<BookingState> {
  BookingNotifier() : super(const BookingState());

  void setEvent(Event event) => state = state.copyWith(event: event);

  void selectCategory(String id) =>
      state = state.copyWith(selectedCategoryId: id);

  void setQuantity(int q) => state = state.copyWith(quantity: q);

  void setSelectedQuantities(Map<String, int> quantities) {
    final nonZero = Map<String, int>.from(quantities)
      ..removeWhere((k, v) => v <= 0);
    final total = nonZero.values.fold(0, (sum, q) => sum + q);
    final firstCatId = nonZero.isNotEmpty ? nonZero.keys.first : null;
    state = state.copyWith(
      selectedQuantities: nonZero,
      quantity: total,
      selectedCategoryId: firstCatId,
    );
  }

  void setBuyerInfo(BuyerInfo info, [List<String>? attendees]) =>
      state = state.copyWith(
        buyerInfo: info,
        attendeeNames: attendees ?? state.attendeeNames,
      );

  void setAttendeeNames(List<String> attendees) =>
      state = state.copyWith(attendeeNames: attendees);
  void setPaymentMethod(String method) =>
      state = state.copyWith(paymentMethod: method);

  void setPendingOrder(Order order) =>
      state = state.copyWith(pendingOrder: order);

  void reset() => state = const BookingState();
}

final bookingProvider =
    StateNotifierProvider<BookingNotifier, BookingState>(
  (ref) => BookingNotifier(),
);

// ---------------------------------------------------------------------------
// Validator state
// ---------------------------------------------------------------------------

class ValidatorState {
  final String? selectedEventId;
  final ScanResult? lastResult;
  final bool isLoading;

  const ValidatorState({
    this.selectedEventId,
    this.lastResult,
    this.isLoading = false,
  });

  ValidatorState copyWith({
    String? selectedEventId,
    ScanResult? lastResult,
    bool? isLoading,
    bool clearSelectedEventId = false,
    bool clearLastResult = false,
  }) {
    return ValidatorState(
      selectedEventId: clearSelectedEventId
          ? null
          : (selectedEventId ?? this.selectedEventId),
      lastResult: clearLastResult ? null : (lastResult ?? this.lastResult),
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class ValidatorNotifier extends StateNotifier<ValidatorState> {
  ValidatorNotifier(this._ref) : super(const ValidatorState());

  final Ref _ref;

  void selectEvent(String eventId) =>
      state = state.copyWith(selectedEventId: eventId);

  Future<void> validateCode(String code, String panitiaUid) async {
    state = state.copyWith(isLoading: true, clearLastResult: true);
    final result = await _ref
        .read(ticketServiceProvider)
        .validateTicket(code, state.selectedEventId ?? '', panitiaUid);
    state = state.copyWith(isLoading: false, lastResult: result);
  }

  void clearResult() =>
      state = state.copyWith(lastResult: const ScanResult(status: ScanStatus.idle));
}

final validatorProvider =
    StateNotifierProvider<ValidatorNotifier, ValidatorState>(
  (ref) => ValidatorNotifier(ref),
);
