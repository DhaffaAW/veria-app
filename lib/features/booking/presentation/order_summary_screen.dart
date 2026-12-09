import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/theme/colors.dart';
import '../../../app/theme/text_styles.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/ticket_code_generator.dart';

class OrderSummaryScreen extends ConsumerStatefulWidget {
  final String eventId;

  const OrderSummaryScreen({super.key, required this.eventId});

  @override
  ConsumerState<OrderSummaryScreen> createState() => _OrderSummaryScreenState();
}

class _OrderSummaryScreenState extends ConsumerState<OrderSummaryScreen> {
  bool _isLoading = false;

  Future<void> _proceedToPayment({
    required Event event,
    required List<OrderItem> items,
    required BuyerInfo buyerInfo,
    required List<String> attendeeNames,
    required int serviceFee,
    required int totalAmount,
  }) async {
    setState(() => _isLoading = true);

    try {
      final orderCode = TicketCodeGenerator.generate();
      final guest = ref.read(guestUserProvider);
      final userId = guest?.uid ?? ref.read(authStateProvider).valueOrNull?.uid ?? 'guest-demo-user';
      
      final totalQuantity = items.fold(0, (sum, item) => sum + item.quantity);
      final primaryItem = items.isNotEmpty ? items.first : null;
      
      final order = Order(
        id: orderCode,
        userId: userId,
        eventId: event.id,
        eventTitle: event.title,
        eventDate: event.eventDate.toIso8601String(),
        venue: event.venue,
        ticketCategoryId: primaryItem?.ticketCategoryId ?? '',
        ticketCategoryName: items.length > 1 
            ? '${primaryItem?.ticketCategoryName ?? ''} +${items.length - 1} Kategori'
            : (primaryItem?.ticketCategoryName ?? ''),
        quantity: totalQuantity,
        pricePerTicket: primaryItem?.pricePerTicket ?? 0,
        items: items,
        serviceFee: serviceFee,
        totalAmount: totalAmount,
        paymentMethod: '',
        status: OrderStatus.pending,
        buyerInfo: buyerInfo,
        attendeeNames: attendeeNames,
        createdAt: DateTime.now(),
      );

      final createdId =
          await ref.read(orderServiceProvider).createOrder(order);
      final finalOrder = order.copyWith(id: createdId);

      ref.read(bookingProvider.notifier).setPendingOrder(finalOrder);

      if (mounted) {
        context.push('/payment/$createdId/method');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal membuat pesanan: $e'),
            backgroundColor: VeriaColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final booking = ref.watch(bookingProvider);
    final event = booking.event;
    final buyerInfo = booking.buyerInfo;
    final orderItems = booking.toOrderItems(event);
    final totalQuantity = booking.totalQuantity;

    // Safety fallback if navigated directly without prior state
    if (event == null || orderItems.isEmpty || buyerInfo == null) {
      return Scaffold(
        backgroundColor: VeriaColors.backgroundLight,
        appBar: AppBar(
          title: Text(
            'Ringkasan Pesanan',
            style: VeriaTextStyles.heading3.copyWith(
              color: VeriaColors.textPrimary,
            ),
          ),
          backgroundColor: VeriaColors.backgroundLight,
          elevation: 0,
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Data pesanan belum lengkap.',
                style: VeriaTextStyles.bodyMedium.copyWith(
                  color: VeriaColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.go('/home'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: VeriaColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Kembali ke Beranda'),
              ),
            ],
          ),
        ),
      );
    }

    final subtotal = booking.calculateSubtotal(event);
    const serviceFee = 0;
    final totalAmount = subtotal;

    return Scaffold(
      backgroundColor: VeriaColors.backgroundLight,
      appBar: AppBar(
        title: Text(
          'Ringkasan Pesanan',
          style: VeriaTextStyles.heading3.copyWith(
            color: VeriaColors.textPrimary,
          ),
        ),
        backgroundColor: VeriaColors.backgroundLight,
        elevation: 0,
        scrolledUnderElevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: VeriaColors.border,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Event Info Card
            _buildSectionCard(
              title: 'Detail Event',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    style: VeriaTextStyles.heading3.copyWith(
                      color: VeriaColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 16,
                        color: VeriaColors.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          DateFormatter.formatEventDate(event.eventDate),
                          style: VeriaTextStyles.bodyMedium.copyWith(
                            color: VeriaColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: VeriaColors.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${event.venue}, ${event.city}',
                          style: VeriaTextStyles.bodyMedium.copyWith(
                            color: VeriaColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),
            const Divider(color: VeriaColors.border, height: 1),
            const SizedBox(height: 16),

            // Buyer Info Card
            _buildSectionCard(
              title: 'Data Pemesan',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildKeyValueRow('Nama Lengkap', buyerInfo.name),
                  const SizedBox(height: 8),
                  _buildKeyValueRow('Email', buyerInfo.email),
                  const SizedBox(height: 8),
                  _buildKeyValueRow('Nomor HP', buyerInfo.phone),
                  if (booking.attendeeNames.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    const Divider(color: VeriaColors.border, height: 1),
                    const SizedBox(height: 10),
                    Text(
                      'Daftar Nama Peserta:',
                      style: VeriaTextStyles.bodySmall.copyWith(
                        fontWeight: FontWeight.w600,
                        color: VeriaColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ...booking.attendeeNames.asMap().entries.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            Text(
                              'Tiket ${entry.key + 1}: ',
                              style: VeriaTextStyles.bodySmall.copyWith(
                                color: VeriaColors.textSecondary,
                              ),
                            ),
                            Text(
                              entry.value,
                              style: VeriaTextStyles.bodySmall.copyWith(
                                fontWeight: FontWeight.w600,
                                color: VeriaColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Divider(color: VeriaColors.border, height: 1),
            const SizedBox(height: 16),
            // Order & Price Detail Card (Multi-Category Support)
            _buildSectionCard(
              title: 'Rincian Tiket ($totalQuantity Tiket)',
              child: Column(
                children: [
                  ...orderItems.map((item) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.ticketCategoryName,
                                  style: VeriaTextStyles.bodyLarge.copyWith(
                                    color: VeriaColors.textPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${item.quantity}x @ ${CurrencyFormatter.formatRupiah(item.pricePerTicket)}',
                                  style: VeriaTextStyles.bodySmall.copyWith(
                                    color: VeriaColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            CurrencyFormatter.formatRupiah(item.subtotal),
                            style: VeriaTextStyles.bodyLarge.copyWith(
                              color: VeriaColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 12),
                  const Divider(color: VeriaColors.border, height: 1),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total',
                        style: VeriaTextStyles.heading3.copyWith(
                          color: VeriaColors.textPrimary,
                        ),
                      ),
                      Text(
                        CurrencyFormatter.formatRupiah(totalAmount),
                        style: VeriaTextStyles.heading3.copyWith(
                          color: VeriaColors.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        decoration: const BoxDecoration(
          color: VeriaColors.backgroundLight,
          border: Border(
            top: BorderSide(color: VeriaColors.border, width: 1),
          ),
        ),
        child: SizedBox(
          height: 52,
          child: ElevatedButton(
            onPressed: _isLoading
                ? null
                : () => _proceedToPayment(
                      event: event,
                      items: orderItems,
                      buyerInfo: buyerInfo,
                      attendeeNames: booking.attendeeNames,
                      serviceFee: serviceFee,
                      totalAmount: totalAmount,
                    ),
            style: ElevatedButton.styleFrom(
              backgroundColor: VeriaColors.primary,
              disabledBackgroundColor: VeriaColors.textDisabled,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                  )
                : Text(
                    'Lanjut ke Pembayaran',
                    style: VeriaTextStyles.label.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: VeriaColors.backgroundLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: VeriaColors.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: VeriaTextStyles.label.copyWith(
              color: VeriaColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildKeyValueRow(String key, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          key,
          style: VeriaTextStyles.bodyMedium.copyWith(
            color: VeriaColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: VeriaTextStyles.bodyMedium.copyWith(
            color: VeriaColors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
