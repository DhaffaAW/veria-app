import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/text_styles.dart';
import '../../features/events/domain/event_model.dart';
import '../utils/currency_formatter.dart';
import '../utils/date_formatter.dart';
import 'status_badge.dart';

/// Clean, flat event card widget matching Loket.com style.
class EventCard extends StatelessWidget {
  final Event event;
  final VoidCallback onTap;

  const EventCard({
    super.key,
    required this.event,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: VeriaColors.backgroundLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: VeriaColors.border,
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // 16:9 Image with top corners rounded + Online badge overlay
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(11),
                    ),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: CachedNetworkImage(
                        imageUrl: event.thumbnailUrl,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: VeriaColors.surfaceLight,
                          child: const Center(
                            child: SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  VeriaColors.border,
                                ),
                              ),
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: VeriaColors.surfaceLight,
                          child: const Center(
                            child: Icon(
                              Icons.image_not_supported_outlined,
                              color: VeriaColors.textDisabled,
                              size: 32,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (event.isOnline)
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0284C7), // Vibrant sky blue
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 4,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.videocam_rounded, size: 12, color: Colors.white),
                            SizedBox(width: 4),
                            Text(
                              'ONLINE',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              // Content below image
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Category & Online badge mini row
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: VeriaColors.surfaceLight,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: VeriaColors.border,
                              width: 1,
                            ),
                          ),
                          child: Text(
                            event.category,
                            style: VeriaTextStyles.bodySmall.copyWith(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: VeriaColors.primary,
                            ),
                          ),
                        ),
                        const Spacer(),
                        if (event.isSoldOut)
                          const StatusBadge.soldOut()
                        else if (event.totalRemainingStock <= 50)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: VeriaColors.warning.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'Sisa ${event.totalRemainingStock}',
                              style: VeriaTextStyles.bodySmall.copyWith(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w600,
                                color: VeriaColors.warning,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    // Title: heading3, 2 lines max
                    Text(
                      event.title,
                      style: VeriaTextStyles.heading3.copyWith(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                        color: VeriaColors.textPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),

                    // Calendar icon + date
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.calendar_today_rounded,
                          size: 14,
                          color: VeriaColors.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            DateFormatter.formatEventDate(event.eventDate),
                            style: VeriaTextStyles.bodySmall.copyWith(
                              fontSize: 12.5,
                              color: VeriaColors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),

                    // Location / Platform info
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(
                          event.isOnline
                              ? Icons.videocam_rounded
                              : Icons.location_on_rounded,
                          size: 14,
                          color: event.isOnline
                              ? const Color(0xFF0284C7)
                              : VeriaColors.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            event.isOnline
                                ? (event.onlinePlatform ?? 'Online / Daring')
                                : '${event.venue}, ${event.city}',
                            style: VeriaTextStyles.bodySmall.copyWith(
                              fontSize: 12.5,
                              color: event.isOnline
                                  ? const Color(0xFF0284C7)
                                  : VeriaColors.textSecondary,
                              fontWeight: event.isOnline ? FontWeight.w600 : FontWeight.w400,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Price info row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          event.isSoldOut
                              ? 'Habis Terjual'
                              : 'Mulai ${CurrencyFormatter.formatRupiah(event.minPrice)}',
                          style: VeriaTextStyles.bodySmall.copyWith(
                            color: event.isSoldOut
                                ? VeriaColors.textDisabled
                                : VeriaColors.primary,
                            fontWeight: FontWeight.w800,
                            fontSize: 14.5,
                          ),
                        ),
                        Text(
                          'per tiket',
                          style: VeriaTextStyles.bodySmall.copyWith(
                            fontSize: 11,
                            color: VeriaColors.textDisabled,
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
      ),
    );
  }
}
