import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/theme/colors.dart';
import '../../../app/theme/text_styles.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/event_card.dart';
import '../../../core/widgets/shimmer_event_card.dart';
import '../../../core/widgets/veria_app_bar.dart';
import 'featured_event_carousel.dart';
import 'veria_ai_assistant_sheet.dart';
import 'veria_web_portal_view.dart';

class EventListScreen extends ConsumerStatefulWidget {
  const EventListScreen({super.key});

  @override
  ConsumerState<EventListScreen> createState() => _EventListScreenState();
}

class _EventListScreenState extends ConsumerState<EventListScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query.trim();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).size.width >= 800) {
      return const VeriaWebPortalView();
    }

    final allEvents = ref.watch(eventsProvider);
    final mlInsights = ref.watch(eventMlInsightsProvider);
    final trendingSorted = allEvents
        .where((e) => e.isActive && !e.isSoldOut)
        .toList()
      ..sort((a, b) => b.trendingScore.compareTo(a.trendingScore));
    final trendingSpotlight = trendingSorted.take(4).toList();
    final recommendedSorted = allEvents
        .where((e) => e.isActive && !e.isSoldOut)
        .toList()
      ..sort((a, b) {
        final scoreA = mlInsights[a.id]?.predictedDemandScore ?? 0.0;
        final scoreB = mlInsights[b.id]?.predictedDemandScore ?? 0.0;
        return scoreB.compareTo(scoreA);
      });
    final recommendedEvents = recommendedSorted.take(10).toList();
    final trendingNowEvents = trendingSorted.take(6).toList();
    final concertEvents = allEvents
        .where((e) => e.isActive && e.category == 'Musik')
        .take(6)
        .toList();
    final authUser = ref.watch(authStateProvider).valueOrNull;

    // Event terbaru diurutkan berdasarkan createdAt terbaru untuk auto-carousel
    final newestEvents = allEvents.where((e) => e.isActive).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final carouselEvents = newestEvents.take(6).toList();

    final searchResults = _searchQuery.isEmpty
        ? const <Event>[]
        : allEvents.where((e) {
            if (!e.isActive) return false;
            final q = _searchQuery.toLowerCase();
            return e.title.toLowerCase().contains(q) ||
                e.venue.toLowerCase().contains(q) ||
                e.city.toLowerCase().contains(q) ||
                e.category.toLowerCase().contains(q) ||
                (e.onlinePlatform?.toLowerCase().contains(q) ?? false);
          }).toList();

    return Scaffold(
      backgroundColor: VeriaColors.backgroundLight,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => VeriaAiAssistantSheet.show(context),
        backgroundColor: VeriaColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.auto_awesome_rounded, size: 18),
        label: const Text(
          'Tanya AI',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      appBar: VeriaAppBar.brand(
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: () => context.go('/profile'),
              child: authUser?.photoURL != null
                  ? CircleAvatar(
                      radius: 16,
                      backgroundImage: NetworkImage(authUser!.photoURL!),
                      backgroundColor: VeriaColors.surfaceLight,
                    )
                  : CircleAvatar(
                      radius: 16,
                      backgroundColor: VeriaColors.primaryLight,
                      child: Text(
                        (authUser?.displayName?.isNotEmpty == true)
                            ? authUser!.displayName![0].toUpperCase()
                            : 'V',
                        style: VeriaTextStyles.bodySmall.copyWith(
                          color: VeriaColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search Bar saja (tanpa tombol filter — filter dipindah ke menu Jelajahi)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Container(
                height: 46,
                decoration: BoxDecoration(
                  color: VeriaColors.surfaceLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: VeriaColors.border),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  textInputAction: TextInputAction.search,
                  style: VeriaTextStyles.bodyMedium,
                  decoration: InputDecoration(
                    hintText: 'Cari event, artis, atau lokasi...',
                    hintStyle: VeriaTextStyles.bodyMedium.copyWith(
                      color: VeriaColors.textDisabled,
                      fontSize: 13.5,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: VeriaColors.textSecondary,
                      size: 20,
                    ),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(
                              Icons.clear,
                              color: VeriaColors.textSecondary,
                              size: 18,
                            ),
                            onPressed: () {
                              _searchController.clear();
                              _onSearchChanged('');
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
            ),

            if (_isLoading)
              _buildShimmerLoading()
            else if (_searchQuery.isNotEmpty)
              _buildSearchResults(searchResults)
            else ...[
              // Carousel Event (otomatis geser sendiri, tanpa header teks)
              FeaturedEventCarousel(
                title: '',
                events: carouselEvents,
                onEventTap: (event) {
                  context.push('/events/${event.id}');
                },
              ),

              const SizedBox(height: 18),

              // Section SPOTLIGHT (2 kolom ringkas ala referensi)
              if (trendingSpotlight.isNotEmpty) ...[
                Center(
                  child: Text(
                    'SPOTLIGHT',
                    style: VeriaTextStyles.heading2.copyWith(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3.5,
                      color: VeriaColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: trendingSpotlight.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.72,
                    ),
                    itemBuilder: (context, index) {
                      final event = trendingSpotlight[index];
                      return _SpotlightCard(
                        event: event,
                        onTap: () => context.push('/events/${event.id}'),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Section Rekomendasi Untukmu (10 event horizontal + tombol Lihat Semua Event)
              if (recommendedEvents.isNotEmpty) ...[
                _buildHorizontalSection(
                  context: context,
                  title: 'Rekomendasi Untukmu',
                  icon: Icons.campaign_outlined,
                  iconMotion: _SectionIconMotion.tilt,
                  events: recommendedEvents,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  child: InkWell(
                    onTap: () => context.go('/explore'),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 13,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: VeriaColors.primary),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Lihat Semua Event',
                            style: VeriaTextStyles.bodyMedium.copyWith(
                              color: VeriaColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                            color: VeriaColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],

              // Section Lagi Trending Sekarang (6 event horizontal, tanpa Lihat Semua)
              if (trendingNowEvents.isNotEmpty) ...[
                _buildHorizontalSection(
                  context: context,
                  title: 'Lagi Trending Sekarang',
                  icon: Icons.trending_up_rounded,
                  iconMotion: _SectionIconMotion.rise,
                  events: trendingNowEvents,
                ),
                const SizedBox(height: 24),
              ],

              // Section Konser Spesial Untukmu (6 event konser saja, tanpa Lihat Semua)
              if (concertEvents.isNotEmpty) ...[
                _buildHorizontalSection(
                  context: context,
                  title: 'Konser Spesial Untukmu',
                  icon: Icons.music_note_rounded,
                  iconMotion: _SectionIconMotion.bounce,
                  events: concertEvents,
                ),
                const SizedBox(height: 28),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHorizontalSection({
    required BuildContext context,
    required String title,
    required IconData icon,
    required _SectionIconMotion iconMotion,
    required List<Event> events,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Row(
            children: [
              Container(
                width: 3.5,
                height: 16,
                decoration: BoxDecoration(
                  color: VeriaColors.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              _AnimatedSectionIcon(
                icon: icon,
                motion: iconMotion,
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: VeriaTextStyles.heading3.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: VeriaColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 238,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: events.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final event = events[index];
              return SizedBox(
                width: 186,
                child: _SpotlightCard(
                  event: event,
                  onTap: () => context.push('/events/${event.id}'),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildShimmerLoading() {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: 3,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (_, __) => const ShimmerEventCard(),
    );
  }

  Widget _buildSearchResults(List<Event> events) {
    if (events.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.event_busy,
                size: 64,
                color: VeriaColors.textDisabled,
              ),
              const SizedBox(height: 16),
              Text(
                'Tidak ada event ditemukan',
                style: VeriaTextStyles.heading3.copyWith(
                  color: VeriaColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Coba kata kunci lain atau buka menu Jelajahi di bawah.',
                style: VeriaTextStyles.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
          child: Text(
            'Hasil Pencarian (${events.length} Event)',
            style: VeriaTextStyles.heading3.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: VeriaColors.textPrimary,
            ),
          ),
        ),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          itemCount: events.length,
          separatorBuilder: (_, __) => const SizedBox(height: 14),
          itemBuilder: (context, index) {
            final event = events[index];
            return EventCard(
              event: event,
              onTap: () => context.push('/events/${event.id}'),
            );
          },
        ),
      ],
    );
  }
}

class _SpotlightCard extends StatelessWidget {
  final Event event;
  final VoidCallback onTap;

  const _SpotlightCard({
    required this.event,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final lowestPrice = event.minPrice;
    final formattedPrice = lowestPrice > 0
        ? CurrencyFormatter.formatRupiah(lowestPrice)
        : 'Gratis';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: VeriaColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 10,
              child: CachedNetworkImage(
                imageUrl: event.thumbnailUrl,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                  color: VeriaColors.surfaceLight,
                ),
                errorWidget: (_, __, ___) => Container(
                  color: VeriaColors.surfaceLight,
                  child: const Icon(
                    Icons.event,
                    color: VeriaColors.textDisabled,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: VeriaTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        height: 1.25,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 12,
                          color: VeriaColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            DateFormatter.formatShortDate(event.eventDate),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: VeriaTextStyles.bodySmall.copyWith(
                              fontSize: 11.5,
                              color: VeriaColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 12,
                          color: VeriaColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            event.city,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: VeriaTextStyles.bodySmall.copyWith(
                              fontSize: 11.5,
                              color: VeriaColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      formattedPrice,
                      style: VeriaTextStyles.bodyMedium.copyWith(
                        color: VeriaColors.primary,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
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

enum _SectionIconMotion { tilt, rise, bounce }

class _AnimatedSectionIcon extends StatefulWidget {
  final IconData icon;
  final _SectionIconMotion motion;

  const _AnimatedSectionIcon({
    required this.icon,
    required this.motion,
  });

  @override
  State<_AnimatedSectionIcon> createState() => _AnimatedSectionIconState();
}

class _AnimatedSectionIconState extends State<_AnimatedSectionIcon>
    with SingleTickerProviderStateMixin {
  static const Color _iconColor = Color(0xFF0F172A);
  late final AnimationController _controller;
  bool _isBoosted = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _triggerInteractiveBoost() {
    if (!mounted) return;
    setState(() => _isBoosted = true);
    _controller.forward(from: 0).then((_) {
      if (mounted) {
        _controller.repeat();
        setState(() => _isBoosted = false);
      }
    });
  }

  /// Evaluates keyframe curve (0..1) matching:
  /// 0%, 55%, 100%: (0, 0), scale 1.0
  /// 20%: (3, -3), scale 1.1
  /// 35%: (1, -1), scale 1.03
  /// 45%: (3, -3), scale 1.08
  ({double dx, double dy, double scale}) _evalTrendPulse(double t) {
    if (t < 0.20) {
      final p = Curves.easeInOut.transform(t / 0.20);
      return (dx: 3.0 * p, dy: -3.0 * p, scale: 1.0 + 0.10 * p);
    } else if (t < 0.35) {
      final p = Curves.easeInOut.transform((t - 0.20) / 0.15);
      return (
        dx: 3.0 - 2.0 * p,
        dy: -3.0 + 2.0 * p,
        scale: 1.10 - 0.07 * p,
      );
    } else if (t < 0.45) {
      final p = Curves.easeInOut.transform((t - 0.35) / 0.10);
      return (
        dx: 1.0 + 2.0 * p,
        dy: -1.0 - 2.0 * p,
        scale: 1.03 + 0.05 * p,
      );
    } else if (t < 0.55) {
      final p = Curves.easeInOut.transform((t - 0.45) / 0.10);
      return (
        dx: 3.0 * (1.0 - p),
        dy: -3.0 * (1.0 - p),
        scale: 1.08 - 0.08 * p,
      );
    }
    return (dx: 0.0, dy: 0.0, scale: 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _triggerInteractiveBoost,
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        scale: _isBoosted ? 1.2 : 1.0,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutBack,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = _controller.value;

            if (widget.motion == _SectionIconMotion.rise) {
              final pulse = _evalTrendPulse(t);
              final drawProgress = t < 0.30
                  ? Curves.easeOut.transform(t / 0.30)
                  : 1.0;

              return Transform.translate(
                offset: Offset(pulse.dx, pulse.dy),
                child: Transform.scale(
                  scale: pulse.scale,
                  child: CustomPaint(
                    size: const Size(22, 22),
                    painter: _TrendingUpSvgPainter(
                      color: _iconColor,
                      drawProgress: drawProgress,
                    ),
                  ),
                ),
              );
            }

            // Smooth active phase (0..0.55) + comfortable rest (0.55..1.0)
            final activeWave = t < 0.55
                ? Curves.easeInOut.transform(
                    t < 0.275 ? t / 0.275 : (0.55 - t) / 0.275,
                  )
                : 0.0;

            final double dy = widget.motion == _SectionIconMotion.bounce
                ? -3.0 * activeWave
                : 0.0;
            final double angle = widget.motion == _SectionIconMotion.tilt
                ? -0.22 * activeWave
                : (widget.motion == _SectionIconMotion.bounce
                    ? 0.12 * activeWave
                    : 0.0);
            final double scale = 1.0 + 0.08 * activeWave;

            return Transform.translate(
              offset: Offset(0, dy),
              child: Transform.rotate(
                angle: angle,
                child: Transform.scale(
                  scale: scale,
                  child: Icon(
                    widget.icon,
                    size: 21,
                    color: _iconColor,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TrendingUpSvgPainter extends CustomPainter {
  final Color color;
  final double drawProgress;

  const _TrendingUpSvgPainter({
    required this.color,
    required this.drawProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 24.0;
    final sy = size.height / 24.0;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5 * sx
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Zig-zag naik: dari (2,17) -> (8.5,10.5) -> (13.5,15.5) -> (22,7)
    final zigZagPath = Path()
      ..moveTo(2 * sx, 17 * sy)
      ..lineTo(8.5 * sx, 10.5 * sy)
      ..lineTo(13.5 * sx, 15.5 * sy)
      ..lineTo(22 * sx, 7 * sy);

    for (final metric in zigZagPath.computeMetrics()) {
      final extract = metric.extractPath(0, metric.length * drawProgress);
      canvas.drawPath(extract, paint);
    }

    // Kepala panah kanan atas: (16,7) -> (22,7) -> (22,13)
    if (drawProgress > 0.65) {
      final headProgress = ((drawProgress - 0.65) / 0.35).clamp(0.0, 1.0);
      final headPath = Path()
        ..moveTo(16 * sx, 7 * sy)
        ..lineTo(22 * sx, 7 * sy)
        ..lineTo(22 * sx, 13 * sy);

      for (final metric in headPath.computeMetrics()) {
        final extract = metric.extractPath(0, metric.length * headProgress);
        canvas.drawPath(extract, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TrendingUpSvgPainter oldDelegate) {
    return oldDelegate.drawProgress != drawProgress ||
        oldDelegate.color != color;
  }
}
