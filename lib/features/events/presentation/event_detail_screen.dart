import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/theme/colors.dart';
import '../../../features/ml/veria_ml_engine.dart';
import '../../../app/theme/text_styles.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../core/widgets/veria_button.dart';
import 'seat_map_screen.dart';
import 'widgets/seat_map_widget.dart';

class EventDetailScreen extends ConsumerStatefulWidget {
  final String eventId;

  const EventDetailScreen({
    super.key,
    required this.eventId,
  });

  @override
  ConsumerState<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends ConsumerState<EventDetailScreen> {
  Event? _event;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadEvent();
  }

  Future<void> _loadEvent() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final eventService = ref.read(eventServiceProvider);
      final event = await eventService.getEventById(widget.eventId);
      if (mounted) {
        setState(() {
          _event = event;
          _isLoading = false;
          if (event == null) {
            _errorMessage = 'Event tidak ditemukan';
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Gagal memuat event: ${e.toString()}';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final events = ref.watch(eventsProvider);
    final liveEvent = events.where((e) => e.id == widget.eventId).firstOrNull ?? _event;

    if (_isLoading && liveEvent == null) {
      return const Scaffold(
        backgroundColor: VeriaColors.backgroundLight,
        body: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(VeriaColors.primary),
          ),
        ),
      );
    }

    if (liveEvent == null) {
      return Scaffold(
        backgroundColor: VeriaColors.backgroundLight,
        appBar: AppBar(
          backgroundColor: VeriaColors.backgroundLight,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: VeriaColors.textPrimary),
            onPressed: () => context.pop(),
          ),
        ),
        body: Center(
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
                const SizedBox(height: 16),
                Text(
                  _errorMessage ?? 'Event tidak ditemukan',
                  style: VeriaTextStyles.heading3,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                VeriaButton(
                  text: 'Kembali',
                  onPressed: () => context.pop(),
                  fullWidth: false,
                ),
              ],
            ),
          ),
        ),
      );
    }
    final event = liveEvent;
    return Scaffold(
      backgroundColor: VeriaColors.backgroundLight,
      body: CustomScrollView(
        slivers: [
          // SliverAppBar with 220 height and hero thumbnail
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: VeriaColors.backgroundLight,
            elevation: 0,
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircleAvatar(
                backgroundColor: Colors.black.withValues(alpha: 0.5),
                child: IconButton(
                  icon: const Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: 20,
                  ),
                  onPressed: () => context.pop(),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'event-thumb-${event.id}',
                child: CachedNetworkImage(
                  imageUrl: event.thumbnailUrl,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: VeriaColors.surfaceLight,
                    child: const Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          VeriaColors.primary,
                        ),
                      ),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: VeriaColors.surfaceLight,
                    child: const Icon(
                      Icons.image_not_supported_outlined,
                      color: VeriaColors.textDisabled,
                      size: 48,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Body Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Event Title
                  Text(
                    event.title,
                    style: VeriaTextStyles.heading1,
                  ),
                  const SizedBox(height: 4),

                  // Organizer
                  Text(
                    'Diselenggarakan oleh ${event.organizerName}',
                    style: VeriaTextStyles.bodySmall.copyWith(
                      color: VeriaColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Date & Time
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 18,
                        color: VeriaColors.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          DateFormatter.formatEventDate(event.eventDate),
                          style: VeriaTextStyles.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Venue & City / Platform Online
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        event.isOnline
                            ? Icons.videocam_rounded
                            : Icons.location_on_outlined,
                        size: 18,
                        color: event.isOnline
                            ? const Color(0xFF0284C7)
                            : VeriaColors.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          event.isOnline
                              ? '${event.onlinePlatform ?? 'Platform Online'} (Event Daring / Online)'
                              : '${event.venue}, ${event.city}',
                          style: VeriaTextStyles.bodyMedium.copyWith(
                            color: event.isOnline
                                ? const Color(0xFF0284C7)
                                : VeriaColors.textPrimary,
                            fontWeight: event.isOnline
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Category Badge & Format Badge
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: VeriaColors.surfaceLight,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: VeriaColors.border),
                        ),
                        child: Text(
                          event.category,
                          style: VeriaTextStyles.bodySmall.copyWith(
                            color: VeriaColors.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: event.isOnline
                              ? const Color(0xFFE0F2FE)
                              : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: event.isOnline
                                ? const Color(0xFF38BDF8)
                                : VeriaColors.border,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              event.isOnline
                                  ? Icons.videocam_rounded
                                  : Icons.place_rounded,
                              size: 13,
                              color: event.isOnline
                                  ? const Color(0xFF0284C7)
                                  : VeriaColors.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              event.isOnline ? 'Online / Daring' : 'Offline',
                              style: VeriaTextStyles.bodySmall.copyWith(
                                color: event.isOnline
                                    ? const Color(0xFF0284C7)
                                    : VeriaColors.textSecondary,
                                fontWeight: FontWeight.w600,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Divider
                  const Divider(color: VeriaColors.border, height: 1),
                  const SizedBox(height: 16),

                  // Description
                  Text(
                    'Deskripsi',
                    style: VeriaTextStyles.heading3,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    event.description,
                    style: VeriaTextStyles.bodyMedium.copyWith(
                      height: 1.6,
                      color: VeriaColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildMlInsightCard(ref, event.id),
                  const SizedBox(height: 16),
                  // Divider
                  const Divider(color: VeriaColors.border, height: 1),
                  const SizedBox(height: 16),

                  // Tampilkan Seat Map HANYA jika event OFFLINE (Tatap Muka)
                  // Bila event ONLINE: ganti dengan Banner Info Akses Streaming Daring
                  if (!event.isOnline) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 3.5,
                              height: 16,
                              decoration: BoxDecoration(
                                color: VeriaColors.primary,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Maps Seat',
                              style: VeriaTextStyles.heading3.copyWith(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                        InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => SeatMapScreen(event: event),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(6),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                            child: Row(
                              children: [
                                Text(
                                  'Lihat Penuh',
                                  style: VeriaTextStyles.bodySmall.copyWith(
                                    color: VeriaColors.primary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(width: 2),
                                const Icon(
                                  Icons.open_in_full_rounded,
                                  size: 13,
                                  color: VeriaColors.primary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Mini Preview Card Seat Map
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => SeatMapScreen(event: event),
                          ),
                        );
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: VeriaColors.border),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            Container(
                              width: double.infinity,
                              color: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Center(
                                child: ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 420),
                                  child: SizedBox(
                                    height: 190,
                                    width: double.infinity,
                                    child: IgnorePointer(
                                      child: SeatMapWidget(
                                        zones: event.seatMapZones,
                                        layout: event.seatMapLayout,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              color: const Color(0xFFF8F9FA),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.touch_app_outlined,
                                    size: 14,
                                    color: VeriaColors.textSecondary,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      'Ketuk untuk perbesar & lihat detail zona',
                                      style: VeriaTextStyles.bodySmall.copyWith(
                                        fontSize: 11,
                                        color: VeriaColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.chevron_right_rounded,
                                    size: 18,
                                    color: VeriaColors.textSecondary,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ] else ...[
                    // Banner Info Event Online / Tanpa Seat Map
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F9FF),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFBAE6FD)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0284C7).withValues(alpha: 0.12),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.devices_rounded,
                                  color: Color(0xFF0284C7),
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Event Daring (Online)',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                        color: Color(0xFF0369A1),
                                      ),
                                    ),
                                    Text(
                                      'Melalui ${event.onlinePlatform ?? 'Platform Digital'}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF0284C7),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Tidak memerlukan peta tempat duduk fisik. Tautan siaran langsung atau ruang konferensi webinar akan diberikan langsung di e-tiket Anda setelah pemesanan dikonfirmasi.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF0C4A6E),
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Divider
                  const Divider(color: VeriaColors.border, height: 1),
                  const SizedBox(height: 16),

                  // Ticket Category Header
                  Text(
                    'Kategori Tiket',
                    style: VeriaTextStyles.heading3,
                  ),
                  const SizedBox(height: 12),

                  // Ticket Categories List
                  ...event.ticketCategories.map((cat) {
                    final zone = event.seatMapZones
                        .where((z) =>
                            z.name.toLowerCase() == cat.name.toLowerCase())
                        .firstOrNull;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: VeriaColors.backgroundLight,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: VeriaColors.border),
                      ),
                      child: Row(
                        children: [
                          if (zone != null) ...[
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: zone.color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 10),
                          ],
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  cat.name,
                                  style: VeriaTextStyles.bodyLarge.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  CurrencyFormatter.formatRupiah(cat.price),
                                  style: VeriaTextStyles.bodyMedium.copyWith(
                                    color: VeriaColors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (cat.description != null &&
                                    cat.description!.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    cat.description!,
                                    style: VeriaTextStyles.bodySmall.copyWith(
                                      color: VeriaColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          _buildStockBadge(cat),
                        ],
                      ),
                    );
                  }),

                  // Bottom spacer for fixed CTA button
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(
          16,
          12,
          16,
          MediaQuery.of(context).padding.bottom + 12,
        ),
        decoration: const BoxDecoration(
          color: VeriaColors.backgroundLight,
          border: Border(
            top: BorderSide(color: VeriaColors.border),
          ),
        ),
        child: VeriaButton(
          text: event.isSoldOut ? 'Tiket Habis' : 'Pesan Tiket',
          onPressed: event.isSoldOut
              ? null
              : () {
                  context.push('/booking/${event.id}/ticket');
                },
        ),
      ),
    );
  }

  Widget _buildStockBadge(TicketCategory cat) {
    if (cat.isSoldOut) {
      return const StatusBadge.soldOut();
    }
    if (cat.remainingStock <= 20) {
      return StatusBadge(
        label: 'Sisa ${cat.remainingStock}/${cat.totalStock}',
        color: VeriaColors.warning,
        bgColor: VeriaColors.warningBg,
      );
    }
    return StatusBadge(
      label: 'Sisa ${cat.remainingStock}/${cat.totalStock}',
      color: VeriaColors.success,
      bgColor: VeriaColors.successBg,
    );
  }

  Widget _buildMlInsightCard(WidgetRef ref, String eventId) {
    final insight = ref.watch(eventMlInsightsProvider)[eventId];
    if (insight == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.analytics_outlined,
                size: 18,
                color: VeriaColors.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'Analisis Permintaan (Machine Learning)',
                style: VeriaTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w700,
                  color: VeriaColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Segmen K-Means: ${insight.cluster.label}',
            style: VeriaTextStyles.bodySmall.copyWith(
              color: VeriaColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Prediksi Permintaan (Regresi): ${insight.demandPercent}% • Estimasi habis ~${insight.estimatedDaysToSellOut} hari',
            style: VeriaTextStyles.bodySmall.copyWith(
              color: VeriaColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
