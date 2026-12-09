import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/colors.dart';
import '../../../app/theme/text_styles.dart';
import '../domain/event_model.dart';
import 'widgets/seat_map_widget.dart';

/// Layar penuh peta tempat duduk yang terbuka sebagai modal bottom sheet
/// atau route push dari EventDetailScreen.
class SeatMapScreen extends StatefulWidget {
  final Event event;

  const SeatMapScreen({super.key, required this.event});

  @override
  State<SeatMapScreen> createState() => _SeatMapScreenState();
}

class _SeatMapScreenState extends State<SeatMapScreen> {
  String? _highlightedZone;

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final hasMap = event.seatMapZones.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: CustomScrollView(
        slivers: [
          // Header
          SliverAppBar(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            pinned: true,
            expandedHeight: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded,
                  color: VeriaColors.textPrimary),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Maps Seat',
                  style: VeriaTextStyles.label.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: VeriaColors.textPrimary,
                  ),
                ),
                Text(
                  event.title,
                  style: VeriaTextStyles.bodySmall.copyWith(
                    color: VeriaColors.textSecondary,
                    fontSize: 11,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(
                height: 1,
                color: VeriaColors.border,
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Venue info chip
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: VeriaColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          size: 16,
                          color: VeriaColors.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            event.venue,
                            style: VeriaTextStyles.bodyMedium.copyWith(
                              fontWeight: FontWeight.w600,
                              color: VeriaColors.textPrimary,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Map canvas
                  if (hasMap) ...[
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 680),
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: VeriaColors.border),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(12),
                          child: SizedBox(
                            height: 360,
                            child: InteractiveViewer(
                              minScale: 0.8,
                              maxScale: 4.0,
                              child: SeatMapWidget(
                                zones: event.seatMapZones,
                                layout: event.seatMapLayout,
                                highlightZoneName: _highlightedZone,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.pinch_rounded,
                              size: 13,
                              color: VeriaColors.textSecondary),
                          const SizedBox(width: 4),
                          Text(
                            'Cubit untuk zoom',
                            style: VeriaTextStyles.bodySmall.copyWith(
                              fontSize: 11,
                              color: VeriaColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ] else ...[
                    _NoMapPlaceholder(venueName: event.venue),
                    const SizedBox(height: 20),
                  ],

                  // Kategori tiket
                  Text(
                    'Kategori Tiket',
                    style: VeriaTextStyles.heading3.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...event.ticketCategories.map((cat) {
                    final zone = hasMap
                        ? event.seatMapZones
                            .where((z) =>
                                z.name.toLowerCase() ==
                                cat.name.toLowerCase())
                            .firstOrNull
                        : null;
                    final isHighlighted = _highlightedZone == cat.name;

                    return _TicketCategoryTile(
                      category: cat,
                      zoneColor: zone?.color,
                      isHighlighted: isHighlighted,
                      onTap: hasMap
                          ? () {
                              HapticFeedback.selectionClick();
                              setState(() {
                                _highlightedZone =
                                    isHighlighted ? null : cat.name;
                              });
                            }
                          : null,
                    );
                  }),
                  const SizedBox(height: 24),

                  // Keterangan
                  if (hasMap)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: VeriaColors.primary.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: VeriaColors.primary.withValues(alpha: 0.15)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.info_outline_rounded,
                              size: 16, color: VeriaColors.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Ketuk salah satu kategori tiket untuk menyoroti zona di peta.',
                              style: VeriaTextStyles.bodySmall.copyWith(
                                fontSize: 12,
                                color: VeriaColors.primary.withValues(alpha: 0.85),
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Sub-widgets ─────────────────────────────────────────────────────────────

class _TicketCategoryTile extends StatelessWidget {
  final TicketCategory category;
  final Color? zoneColor;
  final bool isHighlighted;
  final VoidCallback? onTap;

  const _TicketCategoryTile({
    required this.category,
    this.zoneColor,
    required this.isHighlighted,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = zoneColor ?? VeriaColors.primary;
    final remaining = category.remainingStock;
    final isSoldOut = category.isSoldOut;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isHighlighted
              ? color.withValues(alpha: 0.08)
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isHighlighted ? color : VeriaColors.border,
            width: isHighlighted ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Color dot
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name,
                    style: VeriaTextStyles.label.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: VeriaColors.textPrimary,
                    ),
                  ),
                  if (category.description != null &&
                      category.description!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      category.description!,
                      style: VeriaTextStyles.bodySmall.copyWith(
                        fontSize: 11,
                        color: VeriaColors.textSecondary,
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),

            // Price + stock
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  category.price == 0
                      ? 'Gratis'
                      : 'Rp ${_fmt(category.price)}',
                  style: VeriaTextStyles.label.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: VeriaColors.primary,
                  ),
                ),
                const SizedBox(height: 3),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: isSoldOut
                        ? const Color(0xFFFFEDED)
                        : remaining <= 20
                            ? const Color(0xFFFFF3CD)
                            : const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isSoldOut
                        ? 'Habis'
                        : 'Sisa $remaining',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: isSoldOut
                          ? const Color(0xFFDC2626)
                          : remaining <= 20
                              ? const Color(0xFF92400E)
                              : const Color(0xFF065F46),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _fmt(int price) => price
      .toString()
      .replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
}

class _NoMapPlaceholder extends StatelessWidget {
  final String venueName;

  const _NoMapPlaceholder({required this.venueName});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: VeriaColors.border),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.map_outlined,
              size: 48,
              color: VeriaColors.textSecondary,
            ),
            const SizedBox(height: 12),
            Text(
              'Peta belum tersedia',
              style: VeriaTextStyles.label.copyWith(
                fontWeight: FontWeight.w700,
                color: VeriaColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              venueName,
              style: VeriaTextStyles.bodySmall.copyWith(
                color: VeriaColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
