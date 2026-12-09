import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/theme/colors.dart';
import '../../../core/utils/date_formatter.dart';
import '../domain/ticket_model.dart';

class TicketShareHelper {
  TicketShareHelper._();

  /// Mengambil screenshot dari GlobalKey RepaintBoundary dan menyimpannya sebagai file PNG
  static Future<File?> captureTicketCard(GlobalKey key, String ticketCode) async {
    try {
      final boundary = key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return null;

      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return null;

      final pngBytes = byteData.buffer.asUint8List();
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/Veria_Ticket_$ticketCode.png');
      await file.writeAsBytes(pngBytes, flush: true);
      return file;
    } catch (_) {
      return null;
    }
  }

  /// Membagikan gambar E-Tiket ber-QR code ke aplikasi lain (WhatsApp, Telegram, dsb)
  static Future<void> shareTicketImage({
    required GlobalKey key,
    required Ticket ticket,
    required BuildContext context,
  }) async {
    final file = await captureTicketCard(key, ticket.ticketCode);
    if (file == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal menyiapkan gambar tiket.'),
            backgroundColor: VeriaColors.error,
          ),
        );
      }
      return;
    }

    final attendee = ticket.attendeeName ?? ticket.buyerInfo.name;
    final shareText = '''
🎫 E-Tiket Resmi Veria: ${ticket.eventTitle}
Kategori: ${ticket.ticketCategoryName}
Nama Peserta: $attendee
Pemesan: ${ticket.buyerInfo.name}
Kode Tiket: ${ticket.ticketCode}
Waktu: ${DateFormatter.formatDateTime(ticket.eventDate)}
Lokasi: ${ticket.venue}

Tunjukkan barcode QR pada gambar tiket ini kepada panitia saat check-in!
''';

    await SharePlus.instance.share(
      ShareParams(
        text: shareText,
        subject: 'E-Tiket ${ticket.eventTitle} - ${ticket.ticketCategoryName}',
        files: [XFile(file.path, mimeType: 'image/png')],
      ),
    );
  }
}

/// Widget Kartu E-Tiket yang elegan & beresolusi tinggi untuk dibagikan / disimpan
class TicketShareCard extends StatelessWidget {
  final Ticket ticket;

  const TicketShareCard({
    super.key,
    required this.ticket,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 340,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header Veria Brand Merah
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: const BoxDecoration(
              color: VeriaColors.primary,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.confirmation_number_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'VERIA PASS',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    ticket.ticketCategoryName.toUpperCase(),
                    style: const TextStyle(
                      color: VeriaColors.primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Event & Ticket Detail Info
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ticket.eventTitle,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: VeriaColors.textPrimary,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.calendar_today_rounded,
                      size: 15,
                      color: VeriaColors.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        DateFormatter.formatDateTime(ticket.eventDate),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: VeriaColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.location_on_rounded,
                      size: 15,
                      color: VeriaColors.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        ticket.venue,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: VeriaColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Garis Potong Tiket (Dotted Divider) dengan Notch di kiri & kanan
          Stack(
            alignment: Alignment.center,
            children: [
              Row(
                children: List.generate(
                  24,
                  (index) => Expanded(
                    child: Container(
                      color: index % 2 == 0 ? Colors.transparent : VeriaColors.border,
                      height: 2,
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 14,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.horizontal(right: Radius.circular(12)),
                    ),
                  ),
                  Container(
                    width: 14,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.horizontal(left: Radius.circular(12)),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Area Barcode QR Code Besar
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: VeriaColors.border),
                  ),
                  child: QrImageView(
                    data: ticket.ticketCode,
                    version: QrVersions.auto,
                    size: 170,
                    gapless: false,
                    backgroundColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  ticket.ticketCode,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 20,
                    letterSpacing: 2.5,
                    fontWeight: FontWeight.w800,
                    color: VeriaColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Nama Peserta: ${ticket.attendeeName ?? ticket.buyerInfo.name}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: VeriaColors.textPrimary,
                  ),
                ),
                if (ticket.attendeeName != null && ticket.attendeeName != ticket.buyerInfo.name) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Pemesan: ${ticket.buyerInfo.name}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      color: VeriaColors.textSecondary,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'Pindai barcode ini pada pintu gerbang masuk venue',
                    style: TextStyle(
                      fontSize: 10.5,
                      color: VeriaColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
