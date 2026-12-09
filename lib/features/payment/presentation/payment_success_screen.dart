import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/providers.dart';
import '../../../app/theme/colors.dart';
import '../../../app/theme/text_styles.dart';
import '../../../core/utils/date_formatter.dart';
class PaymentSuccessScreen extends ConsumerStatefulWidget {
  final String orderId;

  const PaymentSuccessScreen({super.key, required this.orderId});

  @override
  ConsumerState<PaymentSuccessScreen> createState() =>
      _PaymentSuccessScreenState();
}

class _PaymentSuccessScreenState extends ConsumerState<PaymentSuccessScreen> {
  Order? _order;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchOrder();
  }

  Future<void> _fetchOrder() async {
    // Check if available in booking state
    final bookingOrder = ref.read(bookingProvider).pendingOrder;
    if (bookingOrder != null && bookingOrder.id == widget.orderId) {
      setState(() {
        _order = bookingOrder;
        _isLoading = false;
      });
      return;
    }

    try {
      final fetched =
          await ref.read(orderServiceProvider).getOrderById(widget.orderId);
      if (mounted) {
        setState(() {
          _order = fetched;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _onViewTickets() {
    ref.read(bookingProvider.notifier).reset();
    context.go('/my-tickets');
  }

  void _onBackHome() {
    ref.read(bookingProvider.notifier).reset();
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: VeriaColors.backgroundLight,
        body: SafeArea(
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: VeriaColors.primary),
                )
              : Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 32,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Success checkmark icon circle (80x80)
                        Container(
                          width: 80,
                          height: 80,
                          decoration: const BoxDecoration(
                            color: VeriaColors.successBg,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.check_circle_rounded,
                            size: 40,
                            color: VeriaColors.success,
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Title
                        Text(
                          'Pembayaran Berhasil',
                          textAlign: TextAlign.center,
                          style: VeriaTextStyles.heading1.copyWith(
                            color: VeriaColors.textPrimary,
                          ),
                        ),

                        const SizedBox(height: 8),

                        // Subtitle
                        Text(
                          'Tiket Anda telah diterbitkan.',
                          textAlign: TextAlign.center,
                          style: VeriaTextStyles.bodyMedium.copyWith(
                            color: VeriaColors.textSecondary,
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Order details card
                        if (_order != null)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: VeriaColors.backgroundLight,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: VeriaColors.border,
                                width: 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Order code
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Kode Pesanan',
                                      style:
                                          VeriaTextStyles.bodySmall.copyWith(
                                        color: VeriaColors.textSecondary,
                                      ),
                                    ),
                                    Text(
                                      _order!.id,
                                      style: VeriaTextStyles.mono.copyWith(
                                        color: VeriaColors.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                const Divider(
                                  height: 1,
                                  color: VeriaColors.border,
                                ),
                                const SizedBox(height: 12),

                                // Event title
                                Text(
                                  _order!.eventTitle,
                                  style: VeriaTextStyles.heading3.copyWith(
                                    color: VeriaColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 6),

                                // Event date
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.calendar_today_outlined,
                                      size: 14,
                                      color: VeriaColors.textSecondary,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        (() {
                                          try {
                                            return DateFormatter.formatEventDate(
                                                DateTime.parse(_order!.eventDate));
                                          } catch (_) {
                                            return _order!.eventDate;
                                          }
                                        })(),
                                        style:
                                            VeriaTextStyles.bodySmall.copyWith(
                                          color: VeriaColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),

                                // Venue
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.location_on_outlined,
                                      size: 14,
                                      color: VeriaColors.textSecondary,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        _order!.venue,
                                        style:
                                            VeriaTextStyles.bodySmall.copyWith(
                                          color: VeriaColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                const Divider(
                                  height: 1,
                                  color: VeriaColors.border,
                                ),
                                const SizedBox(height: 12),

                                // Ticket category & quantity
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _order!.ticketCategoryName,
                                      style:
                                          VeriaTextStyles.bodyMedium.copyWith(
                                        color: VeriaColors.textPrimary,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Text(
                                      '${_order!.quantity} Tiket',
                                      style:
                                          VeriaTextStyles.bodyMedium.copyWith(
                                        color: VeriaColors.textPrimary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                        const SizedBox(height: 32),

                        // 'Lihat Tiket' button
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: _onViewTickets,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: VeriaColors.primary,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              'Lihat Tiket',
                              style: VeriaTextStyles.label.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // 'Kembali ke Beranda' button
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: OutlinedButton(
                            onPressed: _onBackHome,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: VeriaColors.primary,
                              side: const BorderSide(
                                color: VeriaColors.primary,
                                width: 1.5,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              'Kembali ke Beranda',
                              style: VeriaTextStyles.label.copyWith(
                                color: VeriaColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
