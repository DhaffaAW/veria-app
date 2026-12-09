import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'scan_result_overlay.dart';
import 'validator_provider.dart';

class ScanQrTab extends ConsumerStatefulWidget {
  const ScanQrTab({super.key, required this.panitiaUid});

  final String panitiaUid;

  @override
  ConsumerState<ScanQrTab> createState() => _ScanQrTabState();
}

class _ScanQrTabState extends ConsumerState<ScanQrTab> {
  late final MobileScannerController _controller;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
      facing: CameraFacing.back,
      torchEnabled: false,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;

    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final rawValue = barcodes.first.rawValue;
    if (rawValue == null || rawValue.trim().isEmpty) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      await _controller.stop();
    } catch (_) {}

    if (!mounted) return;

    try {
      final result = await ref
          .read(validatorProvider.notifier)
          .validateCode(rawValue.trim(), widget.panitiaUid);

      if (!mounted) return;

      await ScanResultOverlay.show(
        context,
        result: result,
        onNext: () async {
          ref.read(validatorProvider.notifier).clearResult();
          if (mounted) {
            setState(() {
              _isProcessing = false;
            });
            try {
              await _controller.start();
            } catch (_) {}
          }
        },
      );
    } catch (_) {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
        try {
          await _controller.start();
        } catch (_) {}
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(validatorProvider);
    final isLoading = state.isLoading || _isProcessing;

    return Stack(
      children: [
        MobileScanner(
          controller: _controller,
          onDetect: _onDetect,
        ),
        // Overlay cutout and frame
        Positioned.fill(
          child: CustomPaint(
            painter: _ScannerOverlayPainter(),
          ),
        ),
        // Bottom hint text
        Align(
          alignment: const Alignment(0, 0.75),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Arahkan kamera ke QR Code tiket',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        // Loading indicator
        if (isLoading)
          Container(
            color: Colors.black.withValues(alpha: 0.5),
            child: const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFE8352A),
              ),
            ),
          ),
      ],
    );
  }
}

class _ScannerOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double scanBoxSize = size.width * 0.70;
    final double left = (size.width - scanBoxSize) / 2;
    final double top = (size.height - scanBoxSize) / 2 - 40;
    final Rect scanRect = Rect.fromLTWH(left, top, scanBoxSize, scanBoxSize);

    // Dim background
    final backgroundPaint = Paint()..color = Colors.black.withValues(alpha: 0.5);
    final backgroundPath = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addRRect(RRect.fromRectAndRadius(scanRect, const Radius.circular(16)))
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(backgroundPath, backgroundPaint);
    // Box border
    final borderPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRRect(
      RRect.fromRectAndRadius(scanRect, const Radius.circular(16)),
      borderPaint,
    );

    // Highlighted corners
    final cornerPaint = Paint()
      ..color = const Color(0xFFE8352A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;

    const double cornerLen = 28.0;
    const double radius = 16.0;

    // Top-left corner
    final topLeft = Path()
      ..moveTo(left, top + cornerLen)
      ..lineTo(left, top + radius)
      ..quadraticBezierTo(left, top, left + radius, top)
      ..lineTo(left + cornerLen, top);
    canvas.drawPath(topLeft, cornerPaint);

    // Top-right corner
    final topRight = Path()
      ..moveTo(left + scanBoxSize - cornerLen, top)
      ..lineTo(left + scanBoxSize - radius, top)
      ..quadraticBezierTo(left + scanBoxSize, top, left + scanBoxSize, top + radius)
      ..lineTo(left + scanBoxSize, top + cornerLen);
    canvas.drawPath(topRight, cornerPaint);

    // Bottom-left corner
    final bottomLeft = Path()
      ..moveTo(left, top + scanBoxSize - cornerLen)
      ..lineTo(left, top + scanBoxSize - radius)
      ..quadraticBezierTo(left, top + scanBoxSize, left + radius, top + scanBoxSize)
      ..lineTo(left + cornerLen, top + scanBoxSize);
    canvas.drawPath(bottomLeft, cornerPaint);

    // Bottom-right corner
    final bottomRight = Path()
      ..moveTo(left + scanBoxSize - cornerLen, top + scanBoxSize)
      ..lineTo(left + scanBoxSize - radius, top + scanBoxSize)
      ..quadraticBezierTo(
          left + scanBoxSize, top + scanBoxSize, left + scanBoxSize, top + scanBoxSize - radius)
      ..lineTo(left + scanBoxSize, top + scanBoxSize - cornerLen);
    canvas.drawPath(bottomRight, cornerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
