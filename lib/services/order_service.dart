import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import '../core/storage/local_storage_service.dart';
import '../features/booking/domain/order_model.dart';

class OrderService {
  static const String _storageKey = 'local_orders.json';
  final FirebaseFirestore? _firestore;
  static final Map<String, Order> _inMemoryOrders = {};

  OrderService({FirebaseFirestore? firestore})
      : _firestore = firestore;

  static Future<void> loadPersistedOrders() async {
    try {
      final data = await LocalStorageService.readJson(_storageKey);
      if (data is List) {
        for (final item in data) {
          if (item is Map<String, dynamic>) {
            final order = Order.fromMap(item, item['id'] as String?);
            _inMemoryOrders[order.id] = order;
          } else if (item is Map) {
            final map = Map<String, dynamic>.from(item);
            final order = Order.fromMap(map, map['id'] as String?);
            _inMemoryOrders[order.id] = order;
          }
        }
      }
    } catch (_) {}
  }

  static Future<void> _saveOrders() async {
    try {
      final list = _inMemoryOrders.values.map((o) => o.toMap()).toList();
      await LocalStorageService.saveJson(_storageKey, list);
    } catch (_) {}
  }

  CollectionReference<Map<String, dynamic>>? get _ordersRef {
    try {
      return (_firestore ?? FirebaseFirestore.instance).collection('orders');
    } catch (_) {
      return null;
    }
  }

  /// Saves an order to Firestore orders collection with in-memory fallback.
  /// If order.id is empty, generates an ID.
  /// Returns the order id.
  Future<String> createOrder(Order order) async {
    final id = order.id.isEmpty ? 'ORD-${DateTime.now().millisecondsSinceEpoch}' : order.id;
    final orderWithId = order.copyWith(id: id);
    _inMemoryOrders[id] = orderWithId;
    _saveOrders();

    try {
      final ref = _ordersRef;
      if (ref != null) {
        await ref
            .doc(id)
            .set(orderWithId.toMap())
            .timeout(const Duration(milliseconds: 1500));
      }
    } catch (_) {
      // Offline / Firestore not enabled: in-memory fallback holds the record
    }
    return id;
  }

  /// Fetches an order by its ID.
  Future<Order?> getOrderById(String id) async {
    try {
      final ref = _ordersRef;
      if (ref != null) {
        final docSnapshot = await ref
            .doc(id)
            .get()
            .timeout(const Duration(milliseconds: 1500));
        if (docSnapshot.exists && docSnapshot.data() != null) {
          return Order.fromMap(docSnapshot.data()!, docSnapshot.id);
        }
      }
    } catch (_) {}
    return _inMemoryOrders[id];
  }

  /// Updates order status to paid (and sets paidAt timestamp).
  Future<void> markOrderAsPaid(String orderId) async {
    final existing = _inMemoryOrders[orderId];
    if (existing != null) {
      _inMemoryOrders[orderId] = existing.copyWith(
        status: OrderStatus.paid,
        paidAt: DateTime.now(),
      );
      _saveOrders();
    }
    try {
      final ref = _ordersRef;
      if (ref != null) {
        await ref.doc(orderId).update({
          'status': OrderStatus.paid.toMap(),
          'paidAt': DateTime.now().toIso8601String(),
        }).timeout(const Duration(milliseconds: 1500));
      }
    } catch (_) {}
  }

  /// Streams list of orders for a specific user ordered by createdAt descending.
  Stream<List<Order>> getUserOrders(String userId) {
    try {
      final ref = _ordersRef;
      if (ref != null) {
        return ref
            .where('userId', isEqualTo: userId)
            .snapshots()
            .map((snapshot) {
          final orders = snapshot.docs
              .map((doc) => Order.fromMap(doc.data(), doc.id))
              .toList();
          orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return orders;
        });
      }
    } catch (_) {}
    final userOrders = _inMemoryOrders.values
        .where((o) => o.userId == userId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return Stream.value(userOrders);
  }
}
