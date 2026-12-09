import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../app/theme/colors.dart';

/// Shimmer skeleton matching [EventCard] layout and proportions.
class ShimmerEventCard extends StatelessWidget {
  const ShimmerEventCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: VeriaColors.backgroundLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: VeriaColors.border,
          width: 1.0,
        ),
      ),
      child: Shimmer.fromColors(
        baseColor: VeriaColors.border,
        highlightColor: VeriaColors.surfaceLight,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // 16:9 Image placeholder
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(7.5),
              ),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Container(
                  color: VeriaColors.border,
                ),
              ),
            ),

            // Content skeleton below image
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category chip skeleton
                  Container(
                    width: 48,
                    height: 14,
                    decoration: BoxDecoration(
                      color: VeriaColors.border,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Title line 1
                  Container(
                    width: double.infinity,
                    height: 13,
                    decoration: BoxDecoration(
                      color: VeriaColors.border,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 5),

                  // Title line 2 (partial)
                  Container(
                    width: 90,
                    height: 13,
                    decoration: BoxDecoration(
                      color: VeriaColors.border,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Date row skeleton
                  Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: VeriaColors.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Container(
                        width: 75,
                        height: 11,
                        decoration: BoxDecoration(
                          color: VeriaColors.border,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // Venue row skeleton
                  Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: VeriaColors.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Container(
                        width: 65,
                        height: 11,
                        decoration: BoxDecoration(
                          color: VeriaColors.border,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Price skeleton
                  Container(
                    width: 100,
                    height: 13,
                    decoration: BoxDecoration(
                      color: VeriaColors.border,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
