import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/theme/colors.dart';
import '../../../app/theme/text_styles.dart';
import '../../../core/utils/currency_formatter.dart';

class PaymentMethodScreen extends ConsumerStatefulWidget {
  final String orderId;

  const PaymentMethodScreen({super.key, required this.orderId});

  @override
  ConsumerState<PaymentMethodScreen> createState() =>
      _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends ConsumerState<PaymentMethodScreen> {
  String? _selectedMethod;
  bool _isLoading = false;
  Order? _order;
  bool _fetchingOrder = true;

  @override
  void initState() {
    super.initState();
    _loadOrder();
  }

  Future<void> _loadOrder() async {
    // Check if available from booking state first
    final bookingOrder = ref.read(bookingProvider).pendingOrder;
    if (bookingOrder != null && bookingOrder.id == widget.orderId) {
      setState(() {
        _order = bookingOrder;
        _fetchingOrder = false;
      });
      return;
    }

    try {
      final fetched =
          await ref.read(orderServiceProvider).getOrderById(widget.orderId);
      if (mounted) {
        setState(() {
          _order = fetched;
          _fetchingOrder = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _fetchingOrder = false);
      }
    }
  }

  void _onSelectMethod(String method) {
    setState(() {
      _selectedMethod = method;
    });
    ref.read(bookingProvider.notifier).setPaymentMethod(method);
  }

  Future<void> _onPayNow() async {
    if (_selectedMethod == null || _order == null) return;

    setState(() => _isLoading = true);

    try {
      // 1. Simulate payment delay (2 seconds)
      await Future.delayed(const Duration(seconds: 2));

      // 2. Update order status to 'paid' in Firestore
      await ref.read(orderServiceProvider).markOrderAsPaid(widget.orderId);

      // 3. Issue tickets for this order
      final paidOrder = _order!.copyWith(
        status: OrderStatus.paid,
        paymentMethod: _selectedMethod!,
        paidAt: DateTime.now(),
      );
      await ref.read(ticketServiceProvider).issueTickets(paidOrder);
      ref.invalidate(userTicketsProvider);

      // Kurangi kuota tiket di event secara permanen (dukung multi-kategori dan single-kategori)
      if (paidOrder.items.isNotEmpty) {
        for (final item in paidOrder.items) {
          ref.read(eventsProvider.notifier).reduceStock(
            eventId: paidOrder.eventId,
            ticketCategoryId: item.ticketCategoryId,
            count: item.quantity,
          );
        }
      } else {
        ref.read(eventsProvider.notifier).reduceStock(
          eventId: paidOrder.eventId,
          ticketCategoryId: paidOrder.ticketCategoryId,
          count: paidOrder.quantity,
        );
      }

      // 4. Update pendingOrder in bookingProvider
      ref.read(bookingProvider.notifier).setPendingOrder(paidOrder);
      // 5. Navigate to success screen (replace history so back is disabled)
      if (mounted) {
        context.go('/payment/${widget.orderId}/success');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Pembayaran gagal diproses: $e'),
            backgroundColor: VeriaColors.error,
          ),
        );
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_fetchingOrder) {
      return Scaffold(
        backgroundColor: VeriaColors.backgroundLight,
        appBar: AppBar(
          title: Text(
            'Metode Pembayaran',
            style: VeriaTextStyles.heading3.copyWith(
              color: VeriaColors.textPrimary,
            ),
          ),
          backgroundColor: VeriaColors.backgroundLight,
          elevation: 0,
        ),
        body: const Center(
          child: CircularProgressIndicator(color: VeriaColors.primary),
        ),
      );
    }

    final totalAmount = _order?.totalAmount ?? 0;

    return Scaffold(
      backgroundColor: VeriaColors.backgroundLight,
      appBar: AppBar(
        title: Text(
          'Metode Pembayaran',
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
            // Total Amount Highlight Box
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: VeriaColors.surfaceLight,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: VeriaColors.border, width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Pembayaran',
                    style: VeriaTextStyles.bodySmall.copyWith(
                      color: VeriaColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    CurrencyFormatter.formatRupiah(totalAmount),
                    style: VeriaTextStyles.heading2.copyWith(
                      color: VeriaColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Section: Transfer Bank
            Text(
              'Transfer Bank',
              style: VeriaTextStyles.heading3.copyWith(
                color: VeriaColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: VeriaColors.backgroundLight,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: VeriaColors.border, width: 1),
              ),
              child: Column(
                children: [
                  _buildPaymentTile(
                    id: 'BCA',
                    title: 'Bank BCA',
                    shortName: 'BCA',
                    color: const Color(0xFF003688),
                  ),
                  const Divider(height: 1, color: VeriaColors.border),
                  _buildPaymentTile(
                    id: 'BNI',
                    title: 'Bank BNI',
                    shortName: 'BNI',
                    color: const Color(0xFFE55300),
                  ),
                  const Divider(height: 1, color: VeriaColors.border),
                  _buildPaymentTile(
                    id: 'Mandiri',
                    title: 'Bank Mandiri',
                    shortName: 'MDR',
                    color: const Color(0xFF00387A),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Section: Dompet Digital
            Text(
              'Dompet Digital',
              style: VeriaTextStyles.heading3.copyWith(
                color: VeriaColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: VeriaColors.backgroundLight,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: VeriaColors.border, width: 1),
              ),
              child: Column(
                children: [
                  _buildPaymentTile(
                    id: 'GoPay',
                    title: 'GoPay',
                    shortName: 'GPY',
                    color: const Color(0xFF00AA13),
                  ),
                  const Divider(height: 1, color: VeriaColors.border),
                  _buildPaymentTile(
                    id: 'OVO',
                    title: 'OVO',
                    shortName: 'OVO',
                    color: const Color(0xFF4C3299),
                  ),
                  const Divider(height: 1, color: VeriaColors.border),
                  _buildPaymentTile(
                    id: 'DANA',
                    title: 'DANA',
                    shortName: 'DNA',
                    color: const Color(0xFF118EEA),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Tagihan',
                  style: VeriaTextStyles.bodyMedium.copyWith(
                    color: VeriaColors.textSecondary,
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
            const SizedBox(height: 12),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: (_selectedMethod != null && !_isLoading)
                    ? _onPayNow
                    : null,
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
                        'Bayar Sekarang',
                        style: VeriaTextStyles.label.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentTile({
    required String id,
    required String title,
    required String shortName,
    required Color color,
  }) {
    final isSelected = _selectedMethod == id;
    return InkWell(
      onTap: _isLoading ? null : () => _onSelectMethod(id),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 32,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: color.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                shortName,
                style: VeriaTextStyles.bodySmall.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: VeriaTextStyles.bodyLarge.copyWith(
                  color: VeriaColors.textPrimary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
            RadioGroup<String>(
              groupValue: _selectedMethod,
              onChanged: (val) {
                if (!_isLoading) {
                  _onSelectMethod(id);
                }
              },
              child: Radio<String>(
                value: id,
                activeColor: VeriaColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
