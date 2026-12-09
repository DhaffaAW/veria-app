import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/theme/colors.dart';
import '../../../app/theme/text_styles.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/status_badge.dart';

class MyTicketsScreen extends ConsumerWidget {
  const MyTicketsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ticketsAsync = ref.watch(userTicketsProvider);
    final isDesktop = MediaQuery.of(context).size.width >= 800;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          leading: isDesktop
              ? IconButton(
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: VeriaColors.textPrimary,
                  ),
                  tooltip: 'Kembali ke Home',
                  onPressed: () => context.go('/home'),
                )
              : null,
          title: const Text(
            'Tiket Saya',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: VeriaColors.textPrimary,
              letterSpacing: -0.5,
            ),
          ),
          centerTitle: false,
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: Colors.white,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(48),
            child: Container(
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: VeriaColors.border, width: 1),
                ),
              ),
              child: const TabBar(
                indicatorColor: VeriaColors.primary,
                indicatorWeight: 3,
                indicatorSize: TabBarIndicatorSize.tab,
                labelColor: VeriaColors.primary,
                unselectedLabelColor: VeriaColors.textSecondary,
                labelStyle: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
                unselectedLabelStyle: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                tabs: [
                  Tab(text: 'Tiket Aktif'),
                  Tab(text: 'Riwayat Tiket'),
                ],
              ),
            ),
          ),
        ),
        body: ticketsAsync.when(
          data: (tickets) {
            final now = DateTime.now();

            final upcomingTickets = tickets.where((ticket) {
              return ticket.eventDate.isAfter(now) &&
                  ticket.status == TicketStatus.active;
            }).toList()
              ..sort((a, b) => a.eventDate.compareTo(b.eventDate));

            final completedTickets = tickets.where((ticket) {
              return ticket.eventDate.isBefore(now) ||
                  ticket.status == TicketStatus.used;
            }).toList()
              ..sort((a, b) => b.eventDate.compareTo(a.eventDate));

            return Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: IgnorePointer(
                    child: Image.asset(
                      'assets/images/tickets_bg_illustration.jpg',
                      fit: BoxFit.fitWidth,
                      alignment: Alignment.bottomCenter,
                    ),
                  ),
                ),
                TabBarView(
                  children: [
                    _TicketListView(
                      tickets: upcomingTickets,
                      isUpcoming: true,
                    ),
                    _TicketListView(
                      tickets: completedTickets,
                      isUpcoming: false,
                    ),
                  ],
                ),
              ],
            );
          },
          loading: () => const Center(
            child: CircularProgressIndicator(
              color: VeriaColors.primary,
            ),
          ),
          error: (error, _) => Center(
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
                  const SizedBox(height: 12),
                  Text(
                    'Gagal memuat tiket',
                    style: VeriaTextStyles.heading3,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    error.toString(),
                    style: VeriaTextStyles.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TicketListView extends StatelessWidget {
  final List<Ticket> tickets;
  final bool isUpcoming;

  const _TicketListView({
    required this.tickets,
    required this.isUpcoming,
  });

  @override
  Widget build(BuildContext context) {
    if (tickets.isEmpty) {
      return _buildEmptyState(context);
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      itemCount: tickets.length,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final ticket = tickets[index];
        return TicketListCard(ticket: ticket);
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 8),
          // Ilustrasi Visual Empty State (Karakter / Tiket Berwarna Elegan)
          Center(
            child: Container(
              width: 132,
              height: 132,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0x66FEE2E2), // Soft Pinkish Red (0.4 alpha)
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 98,
                    height: 98,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFFFEE2E2),
                    ),
                  ),
                  Transform.rotate(
                    angle: -0.15,
                    child: Container(
                      width: 60,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFFCA5A5), width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.confirmation_number_rounded,
                            color: VeriaColors.primary,
                            size: 26,
                          ),
                          const SizedBox(height: 5),
                          Container(
                            width: 28,
                            height: 4,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE5E7EB),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    right: 20,
                    bottom: 20,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: VeriaColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.search_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Headline
          Text(
            isUpcoming
                ? 'Belum ada tiket aktif'
                : 'Belum ada riwayat tiket',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: VeriaColors.textPrimary,
              letterSpacing: -0.3,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),

          // Deskripsi singkat
          Text(
            isUpcoming
                ? 'Semua tiket event dari Veria akan tampil di sini. Yuk, amankan tiket event favoritmu!'
                : 'Riwayat tiket event yang sudah selesai akan muncul di sini.',
            style: const TextStyle(
              fontSize: 13.5,
              color: VeriaColors.textSecondary,
              height: 1.45,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 28),

          // Tombol Cari Event Seru
          if (isUpcoming) ...[
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () => context.go('/explore'),
                icon: const Icon(Icons.explore_rounded, size: 18),
                label: const Text('Jelajahi Event Seru'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: VeriaColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }
}

class TicketListCard extends StatelessWidget {
  final Ticket ticket;

  const TicketListCard({
    super.key,
    required this.ticket,
  });

  @override
  Widget build(BuildContext context) {
    final attendee = (ticket.attendeeName != null && ticket.attendeeName!.isNotEmpty)
        ? ticket.attendeeName!
        : ticket.buyerInfo.name;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: VeriaColors.border, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.push('/my-tickets/${ticket.id}'),
          borderRadius: BorderRadius.circular(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Bagian Atas Tiket
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Category Chip
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                          decoration: BoxDecoration(
                            color: VeriaColors.surfaceLight,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: VeriaColors.border),
                          ),
                          child: Text(
                            ticket.ticketCategoryName,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: VeriaColors.primary,
                            ),
                          ),
                        ),
                        const Spacer(),
                        _buildStatusBadge(ticket.status),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Judul Event
                    Text(
                      ticket.eventTitle,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: VeriaColors.textPrimary,
                        height: 1.25,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),

                    // Tanggal & Waktu
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_rounded,
                          size: 13,
                          color: VeriaColors.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            DateFormatter.formatDateTime(ticket.eventDate),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: VeriaColors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),

                    // Lokasi Venue
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          size: 13,
                          color: VeriaColors.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            ticket.venue,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: VeriaColors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Separator Boarding Pass (Notch kiri & kanan + Garis putus-putus)
              Stack(
                alignment: Alignment.center,
                children: [
                  Row(
                    children: List.generate(
                      25,
                      (index) => Expanded(
                        child: Container(
                          color: index.isEven ? VeriaColors.border : Colors.transparent,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 10,
                        height: 20,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF8F9FA), // Sama dengan background screen
                          borderRadius: BorderRadius.horizontal(right: Radius.circular(10)),
                          border: Border(
                            top: BorderSide(color: VeriaColors.border),
                            right: BorderSide(color: VeriaColors.border),
                            bottom: BorderSide(color: VeriaColors.border),
                          ),
                        ),
                      ),
                      Container(
                        width: 10,
                        height: 20,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF8F9FA),
                          borderRadius: BorderRadius.horizontal(left: Radius.circular(10)),
                          border: Border(
                            top: BorderSide(color: VeriaColors.border),
                            left: BorderSide(color: VeriaColors.border),
                            bottom: BorderSide(color: VeriaColors.border),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              // Bagian Bawah Tiket (Nama Peserta & Kode Tiket + Barcode Hint)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'NAMA PESERTA',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: VeriaColors.textSecondary,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            attendee,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: VeriaColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          'KODE TIKET',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: VeriaColors.textSecondary,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(
                              Icons.qr_code_rounded,
                              size: 14,
                              color: VeriaColors.primary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              ticket.ticketCode,
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: VeriaColors.primary,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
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

  Widget _buildStatusBadge(TicketStatus status) {
    switch (status) {
      case TicketStatus.active:
        return const StatusBadge.active();
      case TicketStatus.used:
        return const StatusBadge.used();
      case TicketStatus.cancelled:
        return const StatusBadge.cancelled();
    }
  }
}
