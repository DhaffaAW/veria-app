import 'package:flutter/material.dart';

import '../../domain/event_model.dart';

/// Venue seat map yang menampilkan layout zona tiket menggunakan [CustomPaint].
/// Ukuran logis canvas internal: 340 × 420 unit.
class SeatMapWidget extends StatelessWidget {
  final List<SeatMapZone> zones;
  final SeatMapLayout layout;
  final String? highlightZoneName;

  const SeatMapWidget({
    super.key,
    required this.zones,
    required this.layout,
    this.highlightZoneName,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 340 / 420,
      child: CustomPaint(
        painter: _SeatMapPainter(
          zones: zones,
          layout: layout,
          highlightZoneName: highlightZoneName,
        ),
      ),
    );
  }
}

class _SeatMapPainter extends CustomPainter {
  final List<SeatMapZone> zones;
  final SeatMapLayout layout;
  final String? highlightZoneName;

  const _SeatMapPainter({
    required this.zones,
    required this.layout,
    this.highlightZoneName,
  });

  static const double _cw = 340;
  static const double _ch = 420;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / _cw;
    final sy = size.height / _ch;

    canvas.save();
    canvas.scale(sx, sy);

    _drawBackground(canvas);
    _drawZones(canvas);
    _drawStage(canvas);
    _drawFoh(canvas);
    _drawZoneLabels(canvas);

    canvas.restore();
  }

  void _drawBackground(Canvas canvas) {
    final paint = Paint()..color = const Color(0xFFF1F5F9);
    final rrect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(0, 0, _cw, _ch),
      const Radius.circular(16),
    );
    canvas.drawRRect(rrect, paint);

    // Grid dots
    final dotPaint = Paint()..color = const Color(0xFFCBD5E1);
    for (double x = 20; x < _cw; x += 20) {
      for (double y = 20; y < _ch; y += 20) {
        canvas.drawCircle(Offset(x, y), 1.0, dotPaint);
      }
    }
  }

  void _drawStage(Canvas canvas) {
    const stageRect = Rect.fromLTWH(80, 18, 180, 38);
    final fill = Paint()..color = const Color(0xFF334155);
    final rrect = RRect.fromRectAndRadius(stageRect, const Radius.circular(8));
    canvas.drawRRect(rrect, fill);

    // Stage label
    _drawText(
      canvas,
      'PANGGUNG',
      const Offset(80 + 90, 18 + 19),
      const TextStyle(
        color: Color(0xFFFFFFFF),
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.5,
      ),
      maxWidth: 180,
    );
  }

  void _drawFoh(Canvas canvas) {
    // FOH box di pusat bawah
    const fohRect = Rect.fromLTWH(138, 358, 64, 28);
    final fill = Paint()..color = const Color(0xFF475569);
    final rrect =
        RRect.fromRectAndRadius(fohRect, const Radius.circular(6));
    canvas.drawRRect(rrect, fill);
    _drawText(
      canvas,
      'FOH',
      const Offset(138 + 32, 358 + 14),
      const TextStyle(
        color: Color(0xFFFFFFFF),
        fontSize: 9,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.5,
      ),
      maxWidth: 64,
    );
  }

  void _drawZones(Canvas canvas) {
    for (final zone in zones) {
      final rect = Rect.fromLTWH(
        zone.left * _cw,
        zone.top * _ch,
        zone.width * _cw,
        zone.height * _ch,
      );
      final isHighlighted = highlightZoneName != null &&
          zone.name.toLowerCase() == highlightZoneName!.toLowerCase();

      final fillColor = isHighlighted
          ? zone.color
          : zone.color.withValues(alpha: 0.72);

      final fill = Paint()..color = fillColor;
      final stroke = Paint()
        ..color = isHighlighted
            ? zone.color.withValues(alpha: 0.9)
            : zone.color.withValues(alpha: 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isHighlighted ? 3.0 : 1.5;

      final rrect =
          RRect.fromRectAndRadius(rect, const Radius.circular(8));
      canvas.drawRRect(rrect, fill);
      canvas.drawRRect(rrect, stroke);

      // Seated row lines
      if (zone.isSeated) {
        final linePaint = Paint()
          ..color = Colors.white.withValues(alpha: 0.25)
          ..strokeWidth = 1.0;
        double y = rect.top + 16;
        while (y < rect.bottom - 8) {
          canvas.drawLine(
            Offset(rect.left + 6, y),
            Offset(rect.right - 6, y),
            linePaint,
          );
          y += 10;
        }
      }

      // Highlight glow ring
      if (isHighlighted) {
        final glowPaint = Paint()
          ..color = zone.color.withValues(alpha: 0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6.0
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
        canvas.drawRRect(rrect, glowPaint);
      }
    }
  }

  void _drawZoneLabels(Canvas canvas) {
    for (final zone in zones) {
      final cx = (zone.left + zone.width / 2) * _cw;
      final cy = (zone.top + zone.height / 2) * _ch;
      _drawText(
        canvas,
        zone.name.toUpperCase(),
        Offset(cx, cy),
        TextStyle(
          color: Colors.white.withValues(alpha: 0.95),
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
          shadows: const [
            Shadow(
              color: Color(0x80000000),
              blurRadius: 3,
              offset: Offset(0, 1),
            ),
          ],
        ),
        maxWidth: zone.width * _cw - 8,
      );
    }
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset center,
    TextStyle style, {
    double maxWidth = 200,
  }) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout(maxWidth: maxWidth);
    tp.paint(
      canvas,
      center - Offset(tp.width / 2, tp.height / 2),
    );
  }

  @override
  bool shouldRepaint(_SeatMapPainter old) =>
      old.highlightZoneName != highlightZoneName ||
      old.zones != zones;
}
