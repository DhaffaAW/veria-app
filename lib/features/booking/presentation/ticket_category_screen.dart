import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/theme/colors.dart';
import '../../../app/theme/text_styles.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/currency_formatter.dart';
class TicketCategoryScreen extends ConsumerStatefulWidget {
  final String eventId;

  const TicketCategoryScreen({super.key, required this.eventId});

  @override
  ConsumerState<TicketCategoryScreen> createState() =>
      _TicketCategoryScreenState();
}

class _TicketCategoryScreenState extends ConsumerState<TicketCategoryScreen> {
  late Future<Event?> _eventFuture;
  final Map<String, int> _quantities = {};

  @override
  void initState() {
    super.initState();
    _eventFuture =
        ref.read(eventServiceProvider).getEventById(widget.eventId);

    // Muat state pemesanan sebelumnya jika ada
    final booking = ref.read(bookingProvider);
    if (booking.event?.id == widget.eventId && booking.selectedQuantities.isNotEmpty) {
      _quantities.addAll(booking.selectedQuantities);
    }
  }

  int get _totalSelectedQuantity {
    return _quantities.values.fold(0, (sum, q) => sum + q);
  }

  int _getExistingTicketCount(String eventId) {
    final myTickets = ref.read(userTicketsProvider).valueOrNull ?? [];
    return myTickets.where((t) => t.eventId == eventId && t.status != TicketStatus.cancelled).length;
  }

  int _calculateSubtotal(List<TicketCategory> categories) {
    int sum = 0;
    for (final entry in _quantities.entries) {
      if (entry.value <= 0) continue;
      final cat = categories.firstWhere(
        (c) => c.id == entry.key,
        orElse: () => categories.first,
      );
      sum += cat.price * entry.value;
    }
    return sum;
  }

  void _increment(TicketCategory cat, int existingCount) {
    final current = _quantities[cat.id] ?? 0;
    final totalSelected = _totalSelectedQuantity;
    final maxAllowedNew = AppConstants.maxTicketsPerAccountPerEvent - existingCount;

    if (totalSelected >= maxAllowedNew) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            existingCount > 0
                ? 'Anda sudah memiliki $existingCount tiket untuk event ini. Maksimal ${AppConstants.maxTicketsPerAccountPerEvent} tiket per akun.'
                : 'Maksimal pembelian ${AppConstants.maxTicketsPerAccountPerEvent} tiket per akun untuk event ini.',
          ),
          backgroundColor: VeriaColors.warning,
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    if (current >= cat.remainingStock) return;

    setState(() {
      _quantities[cat.id] = current + 1;
    });
  }

  void _decrement(TicketCategory cat) {
    final current = _quantities[cat.id] ?? 0;
    if (current <= 0) return;

    setState(() {
      if (current == 1) {
        _quantities.remove(cat.id);
      } else {
        _quantities[cat.id] = current - 1;
      }
    });
  }

  void _onContinue(Event event, int existingCount) {
    if (_totalSelectedQuantity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih minimal 1 tiket untuk melanjutkan.'),
          backgroundColor: VeriaColors.error,
        ),
      );
      return;
    }

    final totalAfterPurchase = existingCount + _totalSelectedQuantity;
    if (totalAfterPurchase > AppConstants.maxTicketsPerAccountPerEvent) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Total tiket melebihi batas maksimal ${AppConstants.maxTicketsPerAccountPerEvent} tiket per akun.',
          ),
          backgroundColor: VeriaColors.error,
        ),
      );
      return;
    }
    // Update booking provider with multi-category map
    final notifier = ref.read(bookingProvider.notifier);
    notifier.setEvent(event);
    notifier.setSelectedQuantities(_quantities);

    context.push('/booking/${widget.eventId}/form');
  }

  @override
  Widget build(BuildContext context) {
    final events = ref.watch(eventsProvider);
    final liveEvent = events.where((e) => e.id == widget.eventId).firstOrNull;

    if (liveEvent != null) {
      return _buildContent(liveEvent);
    }

    return FutureBuilder<Event?>(
      future: _eventFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            backgroundColor: VeriaColors.backgroundLight,
            appBar: AppBar(
              title: const Text('Pilih Tiket'),
              backgroundColor: VeriaColors.backgroundLight,
              elevation: 0,
            ),
            body: const Center(
              child: CircularProgressIndicator(color: VeriaColors.primary),
            ),
          );
        }

        if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
          return Scaffold(
            backgroundColor: VeriaColors.backgroundLight,
            appBar: AppBar(
              title: const Text('Pilih Tiket'),
              backgroundColor: VeriaColors.backgroundLight,
              elevation: 0,
            ),
            body: Center(
              child: Text(
                'Event tidak ditemukan',
                style: VeriaTextStyles.bodyMedium.copyWith(
                  color: VeriaColors.textSecondary,
                ),
              ),
            ),
          );
        }

        return _buildContent(snapshot.data!);
      },
    );
  }

  Widget _buildContent(Event event) {
    final subtotal = _calculateSubtotal(event.ticketCategories);

    return Scaffold(
          backgroundColor: VeriaColors.backgroundLight,
          appBar: AppBar(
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
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pilih Tiket',
                  style: VeriaTextStyles.heading3.copyWith(
                    color: VeriaColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  event.title,
                  style: VeriaTextStyles.bodySmall.copyWith(
                    color: VeriaColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          body: Builder(
            builder: (context) {
              final existingCount = _getExistingTicketCount(event.id);
              final maxAllowedNew = (AppConstants.maxTicketsPerAccountPerEvent - existingCount).clamp(0, AppConstants.maxTicketsPerAccountPerEvent);
              final isLimitReached = existingCount >= AppConstants.maxTicketsPerAccountPerEvent;

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Info Banner Batas Tiket Per Akun
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isLimitReached
                          ? VeriaColors.errorBg
                          : const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isLimitReached
                            ? VeriaColors.error.withValues(alpha: 0.3)
                            : const Color(0xFFF59E0B).withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          isLimitReached ? Icons.error_outline : Icons.info_outline,
                          size: 18,
                          color: isLimitReached ? VeriaColors.error : const Color(0xFFD97706),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            isLimitReached
                                ? 'Akun ini telah mencapai batas maksimum ${AppConstants.maxTicketsPerAccountPerEvent} tiket untuk event ini.'
                                : existingCount > 0
                                    ? 'Anda sudah memiliki $existingCount tiket. Sisa kuota pemesanan: $maxAllowedNew tiket (Maks. ${AppConstants.maxTicketsPerAccountPerEvent} tiket per akun).'
                                    : 'Batas pemesanan maksimal ${AppConstants.maxTicketsPerAccountPerEvent} tiket per akun untuk event ini (bebas kombinasi kategori).',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: isLimitReached ? VeriaColors.error : const Color(0xFF92400E),
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  ...event.ticketCategories.map((cat) {
                    final isSoldOut = cat.remainingStock <= 0;
                    final qty = _quantities[cat.id] ?? 0;
                    final canAddMore = !isSoldOut &&
                        !isLimitReached &&
                        (_totalSelectedQuantity < maxAllowedNew) &&
                        (qty < cat.remainingStock);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: (isSoldOut || isLimitReached)
                            ? VeriaColors.surfaceLight
                            : VeriaColors.backgroundLight,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: qty > 0 ? VeriaColors.primary : VeriaColors.border,
                          width: qty > 0 ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  cat.name,
                                  style: VeriaTextStyles.heading3.copyWith(
                                    color: (isSoldOut || isLimitReached)
                                        ? VeriaColors.textDisabled
                                        : VeriaColors.textPrimary,
                                  ),
                                ),
                                if (cat.description != null && cat.description!.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    cat.description!,
                                    style: VeriaTextStyles.bodySmall.copyWith(
                                      color: (isSoldOut || isLimitReached)
                                          ? VeriaColors.textDisabled
                                          : VeriaColors.textSecondary,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 8),
                                if (isSoldOut)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: VeriaColors.errorBg,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      'Habis',
                                      style: VeriaTextStyles.bodySmall.copyWith(
                                        color: VeriaColors.error,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  )
                                else
                                  Row(
                                    children: [
                                      Text(
                                        CurrencyFormatter.formatRupiah(cat.price),
                                        style: VeriaTextStyles.bodyMedium.copyWith(
                                          color: VeriaColors.primary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: cat.remainingStock <= 20
                                              ? VeriaColors.warningBg
                                              : VeriaColors.surfaceLight,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          'Sisa ${cat.remainingStock}/${cat.totalStock}',
                                          style: VeriaTextStyles.bodySmall.copyWith(
                                            fontSize: 11,
                                            color: cat.remainingStock <= 20
                                                ? VeriaColors.warning
                                                : VeriaColors.textSecondary,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          if (!isSoldOut)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _buildStepperButton(
                                  icon: Icons.remove,
                                  onPressed: qty > 0 ? () => _decrement(cat) : null,
                                ),
                                Container(
                                  width: 36,
                                  alignment: Alignment.center,
                                  child: Text(
                                    '$qty',
                                    style: VeriaTextStyles.bodyMedium.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: VeriaColors.textPrimary,
                                    ),
                                  ),
                                ),
                                _buildStepperButton(
                                  icon: Icons.add,
                                  onPressed: canAddMore ? () => _increment(cat, existingCount) : null,
                                ),
                              ],
                            ),
                        ],
                      ),
                    );
                  }),
                ],
              );
            },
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
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Pesanan',
                          style: VeriaTextStyles.bodyMedium.copyWith(
                            color: VeriaColors.textSecondary,
                          ),
                        ),
                        Text(
                          '$_totalSelectedQuantity Tiket Terpilih',
                          style: VeriaTextStyles.bodySmall.copyWith(
                            color: VeriaColors.textDisabled,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      CurrencyFormatter.formatRupiah(subtotal),
                      style: VeriaTextStyles.heading3.copyWith(
                        color: VeriaColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: 52,
                  child: Builder(
                    builder: (context) {
                      final existingCount = _getExistingTicketCount(event.id);
                      final isLimitReached = existingCount >= AppConstants.maxTicketsPerAccountPerEvent;

                      return ElevatedButton(
                        onPressed: (_totalSelectedQuantity > 0 && !isLimitReached)
                            ? () => _onContinue(event, existingCount)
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
                        child: Text(
                          isLimitReached ? 'Batas Tiket Tercapai' : 'Lanjutkan',
                          style: VeriaTextStyles.label.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
    );
  }

  Widget _buildStepperButton({
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    final isEnabled = onPressed != null;
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isEnabled ? VeriaColors.primary : VeriaColors.border,
            width: 1,
          ),
        ),
        alignment: Alignment.center,
        child: Icon(
          icon,
          size: 16,
          color: isEnabled ? VeriaColors.primary : VeriaColors.textDisabled,
        ),
      ),
    );
  }
}
