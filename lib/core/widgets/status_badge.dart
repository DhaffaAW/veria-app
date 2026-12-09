import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/colors.dart';

/// Status badge indicator used for ticket statuses, payment statuses, etc.
class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  final Color bgColor;

  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    required this.bgColor,
  });

  /// Active ticket badge: green background, green text
  const StatusBadge.active({
    super.key,
    this.label = 'Aktif',
    this.color = VeriaColors.success,
    this.bgColor = VeriaColors.successBg,
  });

  /// Used ticket badge: grey background, secondary text
  const StatusBadge.used({
    super.key,
    this.label = 'Sudah Digunakan',
    this.color = VeriaColors.textSecondary,
    this.bgColor = VeriaColors.surfaceLight,
  });

  /// Sold out badge: red background, red text
  const StatusBadge.soldOut({
    super.key,
    this.label = 'Habis Terjual',
    this.color = VeriaColors.error,
    this.bgColor = VeriaColors.errorBg,
  });

  /// Pending payment badge: orange background, orange text
  const StatusBadge.pending({
    super.key,
    this.label = 'Menunggu Pembayaran',
    this.color = VeriaColors.warning,
    this.bgColor = VeriaColors.warningBg,
  });

  /// Paid status badge: green background, green text
  const StatusBadge.paid({
    super.key,
    this.label = 'Sudah Dibayar',
    this.color = VeriaColors.success,
    this.bgColor = VeriaColors.successBg,
  });

  /// Cancelled status badge: red/grey
  const StatusBadge.cancelled({
    super.key,
    this.label = 'Dibatalkan',
    this.color = VeriaColors.error,
    this.bgColor = VeriaColors.errorBg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
          height: 1.2,
        ),
      ),
    );
  }
}
