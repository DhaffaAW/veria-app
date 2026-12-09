import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../app/providers.dart';
import '../../../app/theme/colors.dart';
import '../../../app/theme/text_styles.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/order_detail_row.dart';
import '../../../core/widgets/status_badge.dart';
import 'ticket_share_card.dart';

final ticketDetailProvider =
    StreamProvider.family<Ticket?, String>((ref, ticketId) {
  return ref.watch(ticketServiceProvider).ticketStream(ticketId);
});

class TicketDetailScreen extends ConsumerStatefulWidget {
  final String ticketId;

  const TicketDetailScreen({
    super.key,
    required this.ticketId,
  });

  @override
  ConsumerState<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends ConsumerState<TicketDetailScreen> {
  final GlobalKey _shareCardKey = GlobalKey();
  bool _isSharing = false;

  Future<void> _handleShare(Ticket ticket) async {
    if (_isSharing) return;
    setState(() => _isSharing = true);
    try {
      await TicketShareHelper.shareTicketImage(
        key: _shareCardKey,
        ticket: ticket,
        context: context,
      );
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ticketAsync = ref.watch(ticketDetailProvider(widget.ticketId));

    return Scaffold(
      backgroundColor: VeriaColors.surfaceLight,
      appBar: AppBar(
        title: Text(
          'Tiket Digital',
          style: VeriaTextStyles.heading2,
        ),
        centerTitle: false,
        elevation: 0,
        backgroundColor: VeriaColors.backgroundLight,
        foregroundColor: VeriaColors.textPrimary,
        actions: [
          IconButton(
            icon: _isSharing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: VeriaColors.primary,
                    ),
                  )
                : const Icon(Icons.share_outlined),
            tooltip: 'Bagikan Gambar Tiket',
            onPressed: () {
              final ticket = ticketAsync.valueOrNull;
              if (ticket != null) {
                _handleShare(ticket);
              }
            },
          ),
        ],
      ),
      body: ticketAsync.when(
        data: (ticket) {
          if (ticket == null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.confirmation_number_outlined,
                    size: 64,
                    color: VeriaColors.textDisabled,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Tiket tidak ditemukan.',
                    style: VeriaTextStyles.heading3,
                  ),
                ],
              ),
            );
          }

          final events = ref.watch(eventsProvider);
          final event = events.where((e) => e.id == ticket.eventId).firstOrNull;
          final thumbnailUrl = event?.thumbnailUrl ??
              'https://picsum.photos/seed/${ticket.eventId}/200/200';

          return Stack(
            children: [
              // Hidden off-screen RepaintBoundary for high-res ticket card export
              Positioned(
                left: -9999,
                top: -9999,
                child: RepaintBoundary(
                  key: _shareCardKey,
                  child: TicketShareCard(ticket: ticket),
                ),
              ),
              SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Event header card
                    _buildEventHeaderCard(ticket, thumbnailUrl),
                    const SizedBox(height: 16),

                    // QR Code Section Card
                    _buildQrCodeCard(ticket),
                    const SizedBox(height: 16),

                    // Tombol Aksi: Bagikan Gambar Tiket ke WhatsApp / Teman
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: VeriaColors.backgroundLight,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: VeriaColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Ingin membagikan tiket ini ke teman?',
                            style: VeriaTextStyles.bodyMedium.copyWith(
                              fontWeight: FontWeight.w600,
                              color: VeriaColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Kirim gambar e-tiket lengkap dengan QR code beresolusi tinggi langsung ke WhatsApp atau media sosial teman Anda.',
                            style: VeriaTextStyles.bodySmall.copyWith(
                              color: VeriaColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            onPressed: _isSharing ? null : () => _handleShare(ticket),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: VeriaColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              elevation: 0,
                            ),
                            icon: _isSharing
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.share_rounded, size: 18),
                            label: Text(
                              _isSharing
                                  ? 'Menyiapkan Gambar...'
                                  : 'Bagikan Gambar E-Tiket (QR)',
                              style: VeriaTextStyles.label.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Ticket Info Card
                    _buildTicketInfoCard(ticket),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(
            color: VeriaColors.primary,
          ),
        ),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 48,
                  color: VeriaColors.error,
                ),
                const SizedBox(height: 12),
                Text(
                  'Gagal memuat detail tiket',
                  style: VeriaTextStyles.heading3,
                ),
                const SizedBox(height: 4),
                Text(
                  error.toString(),
                  style: VeriaTextStyles.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEventHeaderCard(Ticket ticket, String thumbnailUrl) {
    return Container(
      decoration: BoxDecoration(
        color: VeriaColors.backgroundLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: VeriaColors.border,
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              thumbnailUrl,
              width: 72,
              height: 72,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Container(
                  width: 72,
                  height: 72,
                  color: VeriaColors.surfaceLight,
                  child: const Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: VeriaColors.primary,
                    ),
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) => Container(
                width: 72,
                height: 72,
                color: VeriaColors.surfaceLight,
                child: const Icon(
                  Icons.image_not_supported_outlined,
                  color: VeriaColors.textDisabled,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ticket.eventTitle,
                  style: VeriaTextStyles.heading2.copyWith(fontSize: 18),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 14,
                      color: VeriaColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        DateFormatter.formatDateTime(ticket.eventDate),
                        style: VeriaTextStyles.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: VeriaColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        ticket.venue,
                        style: VeriaTextStyles.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQrCodeCard(Ticket ticket) {
    return Container(
      decoration: BoxDecoration(
        color: VeriaColors.backgroundLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: VeriaColors.border,
          width: 1,
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Status badge at top
          _buildStatusBadge(ticket.status),
          const SizedBox(height: 16),

          // QR Code widget
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: VeriaColors.border,
                width: 1,
              ),
            ),
            child: QrImageView(
              data: ticket.ticketCode,
              version: QrVersions.auto,
              size: 200,
              gapless: false,
              backgroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 16),

          // Selectable ticket code in mono style
          SelectableText(
            ticket.ticketCode,
            style: VeriaTextStyles.mono.copyWith(
              fontSize: 22,
              letterSpacing: 2.0,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: VeriaColors.surfaceLight,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: VeriaColors.border),
            ),
            child: Text(
              'Peserta: ${ticket.attendeeName ?? ticket.buyerInfo.name}',
              style: VeriaTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
                color: VeriaColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 8),

          // Secondary instructional text
          Text(
            'Tunjukkan barcode ini kepada panitia',
            style: VeriaTextStyles.bodySmall.copyWith(
              color: VeriaColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTicketInfoCard(Ticket ticket) {
    return Container(
      decoration: BoxDecoration(
        color: VeriaColors.backgroundLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: VeriaColors.border,
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Detail Tiket',
            style: VeriaTextStyles.heading3,
          ),
          const SizedBox(height: 12),
          OrderDetailRow(
            label: 'Nama Peserta',
            value: ticket.attendeeName ?? ticket.buyerInfo.name,
          ),
          OrderDetailRow(
            label: 'Pemesan',
            value: ticket.buyerInfo.name,
          ),
          OrderDetailRow(
            label: 'Email',
            value: ticket.buyerInfo.email,
          ),
          OrderDetailRow(
            label: 'Kategori',
            value: ticket.ticketCategoryName,
          ),
          OrderDetailRow(
            label: 'Nomor HP',
            value: ticket.buyerInfo.phone,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Status',
                  style: VeriaTextStyles.bodyMedium.copyWith(
                    color: VeriaColors.textSecondary,
                  ),
                ),
                _buildStatusBadge(ticket.status),
              ],
            ),
          ),
          OrderDetailRow(
            label: 'Diterbitkan',
            value: DateFormatter.formatDateTime(ticket.issuedAt),
          ),
          OrderDetailRow(
            label: 'Digunakan',
            value: ticket.usedAt != null
                ? DateFormatter.formatDateTime(ticket.usedAt!)
                : '-',
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(TicketStatus status) {
    switch (status) {
      case TicketStatus.active:
        return const StatusBadge.active();
      case TicketStatus.used:
        return const StatusBadge.used();
      case TicketStatus.cancelled:
        return const StatusBadge.cancelled();
    }
  }
}
