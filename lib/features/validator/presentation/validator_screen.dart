import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'manual_input_tab.dart';
import 'scan_qr_tab.dart';
import 'validator_provider.dart';
import '../../../app/providers.dart' hide validatorProvider;
class ValidatorScreen extends ConsumerStatefulWidget {
  const ValidatorScreen({
    super.key,
    required this.eventId,
    this.eventName,
    this.panitiaUid = 'demo_panitia',
  });

  final String eventId;
  final String? eventName;
  final String panitiaUid;

  @override
  ConsumerState<ValidatorScreen> createState() => _ValidatorScreenState();
}

class _ValidatorScreenState extends ConsumerState<ValidatorScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  static const Color primary = Color(0xFFE8352A);
  static const Color textPrimary = Color(0xFF111111);
  static const Color textSecondary = Color(0xFF666666);
  static const Color border = Color(0xFFE0E0E0);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(validatorProvider.notifier).selectEvent(widget.eventId);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final customerEvents = ref.watch(eventsProvider);
    final currentEvent = customerEvents.where((e) => e.id == widget.eventId).firstOrNull;
    final title = widget.eventName ?? currentEvent?.title ?? 'Validasi Event';
    final isOnline = currentEvent?.isOnline ?? false;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: textPrimary),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (isOnline) ...[
                  Container(
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0F2FE),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: const Color(0xFF38BDF8), width: 0.8),
                    ),
                    child: const Text(
                      'ONLINE',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0284C7),
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                ],
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            Text(
              isOnline
                  ? 'Presensi Daring • ${currentEvent?.onlinePlatform ?? 'Platform Digital'}'
                  : 'Validasi Tiket Pintu Masuk',
              style: const TextStyle(
                fontSize: 12,
                color: textSecondary,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(49),
          child: Column(
            children: [
              TabBar(
                controller: _tabController,
                indicatorColor: primary,
                indicatorWeight: 2.5,
                labelColor: primary,
                unselectedLabelColor: textSecondary,
                labelStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.normal,
                ),
                tabs: const [
                  Tab(text: 'Scan QR Code'),
                  Tab(text: 'Input Manual'),
                ],
              ),
              const Divider(height: 1, thickness: 1, color: border),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          if (isOnline)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: const Color(0xFFF0F9FF),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded, size: 16, color: Color(0xFF0284C7)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Event daring: Input kode tiket peserta dari chat room ${currentEvent?.onlinePlatform ?? 'webinar'} atau scan QR kamera webcam.',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF0369A1),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                ScanQrTab(panitiaUid: widget.panitiaUid),
                ManualInputTab(panitiaUid: widget.panitiaUid),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
