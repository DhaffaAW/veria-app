import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../app/theme/colors.dart';
import '../../../app/theme/text_styles.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../domain/event_model.dart';

class EventSectionHorizontalList extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData? icon;
  final Color? iconColor;
  final Color? backgroundColor;
  final Color? borderColor;
  final Widget? trailingBadge;
  final List<Event> events;
  final void Function(Event event) onEventTap;
  final VoidCallback? onSeeAllTap;
  const EventSectionHorizontalList({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.iconColor,
    this.backgroundColor,
    this.borderColor,
    this.trailingBadge,
    required this.events,
    required this.onEventTap,
    this.onSeeAllTap,
  });

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) return const SizedBox.shrink();

    final hasCustomBg = backgroundColor != null;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 20,
                  color: iconColor ?? VeriaColors.primary,
                ),
                const SizedBox(width: 8),
              ] else ...[
                Container(
                  width: 3.5,
                  height: 16,
                  decoration: BoxDecoration(
                    color: VeriaColors.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: VeriaTextStyles.heading3.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: VeriaColors.textPrimary,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: VeriaTextStyles.bodySmall.copyWith(
                          fontSize: 12,
                          color: VeriaColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailingBadge != null) trailingBadge!,
            ],
          ),
        ),

        // Horizontal List
        SizedBox(
          height: 215,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: events.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final event = events[index];
              return _buildCompactCard(event);
            },
          ),
        ),

        // Tombol / Aksi "Lihat Semua" di bawah horizontal list (hanya tampil jika onSeeAllTap disediakan)
        if (onSeeAllTap != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: InkWell(
              onTap: onSeeAllTap,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: hasCustomBg
                      ? Colors.white.withValues(alpha: 0.85)
                      : VeriaColors.surfaceLight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: (borderColor ?? VeriaColors.border)
                        .withValues(alpha: 0.6),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Lihat Semua (${events.length})',
                      style: VeriaTextStyles.bodySmall.copyWith(
                        color: iconColor ?? VeriaColors.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 11,
                      color: iconColor ?? VeriaColors.primary,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );

    if (!hasCustomBg) {
      return content;
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      padding: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: borderColor ?? Colors.transparent,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: (borderColor ?? Colors.black).withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: content,
    );
  }

  Widget _buildCompactCard(Event event) {
    final lowestPrice = event.minPrice;
    final formattedPrice = lowestPrice > 0
        ? CurrencyFormatter.formatRupiah(lowestPrice)
        : 'Gratis';

    return InkWell(
      onTap: () => onEventTap(event),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 165,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: VeriaColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thumbnail Image
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              child: SizedBox(
                height: 100,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CachedNetworkImage(
                      imageUrl: event.thumbnailUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: VeriaColors.surfaceLight,
                        child: const Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: VeriaColors.primary,
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: VeriaColors.surfaceLight,
                        child: const Icon(
                          Icons.broken_image_rounded,
                          color: VeriaColors.textDisabled,
                          size: 24,
                        ),
                      ),
                    ),
                    // Badge Online / Category
                    Positioned(
                      top: 6,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
                        decoration: BoxDecoration(
                          color: event.isOnline
                              ? const Color(0xFF0284C7)
                              : Colors.black.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          event.isOnline ? 'ONLINE' : event.category.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Card Body Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Tanggal
                        Text(
                          DateFormatter.formatShortDate(event.eventDate),
                          style: const TextStyle(
                            fontSize: 11,
                            color: VeriaColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                        ),
                        const SizedBox(height: 2),
                        // Judul
                        Text(
                          event.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: VeriaColors.textPrimary,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),

                    // Lokasi & Harga
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              event.isOnline
                                  ? Icons.videocam_outlined
                                  : Icons.location_on_outlined,
                              size: 11,
                              color: VeriaColors.textSecondary,
                            ),
                            const SizedBox(width: 3),
                            Expanded(
                              child: Text(
                                event.isOnline
                                    ? (event.onlinePlatform ?? 'Platform Digital')
                                    : event.city,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: VeriaColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          formattedPrice,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: VeriaColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
