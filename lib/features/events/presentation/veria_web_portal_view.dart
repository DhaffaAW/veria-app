import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/providers.dart';
import '../../../app/theme/colors.dart';
import 'veria_ai_assistant_sheet.dart';
import 'widgets/veria_web_event_card.dart';
import 'widgets/veria_web_footer.dart';
import 'widgets/veria_web_navbar.dart';
/// Halaman Portal Web Veria untuk Layar Lebar (Desktop / Laptop / Tablet).
/// Mengadopsi tata letak interaktif modern ala Loket.com & Yesplis.com,
/// tetap selaras dengan identitas warna brand Veria (Merah #E8352A, Charcoal #0F172A).
class VeriaWebPortalView extends ConsumerStatefulWidget {
  const VeriaWebPortalView({super.key});

  @override
  ConsumerState<VeriaWebPortalView> createState() => _VeriaWebPortalViewState();
}

class _VeriaWebPortalViewState extends ConsumerState<VeriaWebPortalView> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'Semua';
  String _selectedCity = 'Semua Kota';
  String _selectedFormat = 'Semua'; // 'Semua', 'Offline', 'Online'

  final List<String> _categories = [
    'Semua',
    'Musik',
    'Festival',
    'Olahraga',
    'Seni',
    'Seminar',
  ];

  final List<String> _cities = [
    'Semua Kota',
    'Jakarta',
    'Bandung',
    'Surabaya',
    'Yogyakarta',
    'Bali',
    'Medan',
    'Semarang',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Event> _filterEvents(List<Event> events) {
    return events.where((event) {
      if (!event.isActive) return false;

      // Filter Pencarian Judul, Venue, Kota, Organizer
      if (_searchController.text.trim().isNotEmpty) {
        final query = _searchController.text.toLowerCase().trim();
        final match = event.title.toLowerCase().contains(query) ||
            event.venue.toLowerCase().contains(query) ||
            event.city.toLowerCase().contains(query) ||
            event.organizerName.toLowerCase().contains(query) ||
            event.category.toLowerCase().contains(query);
        if (!match) return false;
      }

      // Filter Kategori
      if (_selectedCategory != 'Semua' &&
          event.category.toLowerCase() != _selectedCategory.toLowerCase()) {
        return false;
      }

      // Filter Kota
      if (_selectedCity != 'Semua Kota' &&
          !event.city.toLowerCase().contains(_selectedCity.toLowerCase())) {
        return false;
      }

      // Filter Format
      if (_selectedFormat == 'Online' && !event.isOnline) return false;
      if (_selectedFormat == 'Offline' && event.isOnline) return false;

      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final allEvents = ref.watch(eventsProvider);
    final filteredEvents = _filterEvents(allEvents);

    // Ambil 3-4 event unggulan untuk Hero Carousel / Showcase
    final featuredEvents = allEvents.take(4).toList();
    final mlInsights = ref.watch(eventMlInsightsProvider);
    final trendingSorted = allEvents
        .where((e) => e.isActive && !e.isSoldOut)
        .toList()
      ..sort((a, b) => b.trendingScore.compareTo(a.trendingScore));
    final spotlightEvents = trendingSorted.take(4).toList();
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

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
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
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 1. TOP NAVBAR WEB
            VeriaWebNavbar(
              searchController: _searchController,
              onSearchChanged: (val) => setState(() {}),
              onClearSearch: () => setState(() => _searchController.clear()),
            ),

            // 2. HERO SHOWCASE SECTION (Wide Cinematic Promo Banner)
            _buildHeroBanner(featuredEvents),

            // 3. CATEGORY & FILTER TOOLBAR (Horizontal Pill Bar)
            _buildFilterToolbar(),

            // 4. MAIN CONTENT CONTAINER (Grid Event Catalog - Yesplis Style)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 36),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1280),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!_hasActiveFilters()) ...[
                        if (spotlightEvents.isNotEmpty) ...[
                          _buildWebSectionHeader('SPOTLIGHT', isAccent: true),
                          const SizedBox(height: 16),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: spotlightEvents.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 4,
                              crossAxisSpacing: 20,
                              mainAxisSpacing: 20,
                              childAspectRatio: 0.78,
                            ),
                            itemBuilder: (context, index) => VeriaWebEventCard(
                              event: spotlightEvents[index],
                            ),
                          ),
                          const SizedBox(height: 36),
                        ],
                        if (recommendedEvents.isNotEmpty) ...[
                          _buildWebHorizontalSection(
                            title: 'Rekomendasi Untukmu',
                            events: recommendedEvents,
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: 240,
                            child: OutlinedButton.icon(
                              onPressed: () => context.go('/explore'),
                              icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                              label: const Text('Lihat Semua Event'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: VeriaColors.primary,
                                side: const BorderSide(color: VeriaColors.primary),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 36),
                        ],
                        if (trendingNowEvents.isNotEmpty) ...[
                          _buildWebHorizontalSection(
                            title: 'Lagi Trending Sekarang',
                            events: trendingNowEvents,
                          ),
                          const SizedBox(height: 36),
                        ],
                        if (concertEvents.isNotEmpty) ...[
                          _buildWebHorizontalSection(
                            title: 'Konser Spesial Untukmu',
                            events: concertEvents,
                          ),
                          const SizedBox(height: 40),
                        ],
                      ],

                      if (_hasActiveFilters()) ...[
                        // Section Header (Hasil Filter / Pencarian)
                        Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 4,
                                    height: 22,
                                    decoration: BoxDecoration(
                                      color: VeriaColors.primary,
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    _selectedCategory == 'Semua'
                                        ? 'Semua Event & Festival Pilihan'
                                        : 'Katalog Event $_selectedCategory',
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF0F172A),
                                      letterSpacing: -0.3,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Menampilkan ${filteredEvents.length} event resmi siap pesan',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),

                          // Tombol Reset Filter jika aktif
                          if (_hasActiveFilters())
                            TextButton.icon(
                              onPressed: _resetFilters,
                              icon: const Icon(Icons.refresh_rounded, size: 16),
                              label: const Text('Reset Filter'),
                              style: TextButton.styleFrom(
                                foregroundColor: VeriaColors.primary,
                                textStyle: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),

                      const SizedBox(height: 28),

                      // EVENT GRID (Yesplis Multi-Column Grid 3-4 Kolom)
                      if (filteredEvents.isEmpty)
                        _buildEmptyWebState()
                      else
                        LayoutBuilder(
                          builder: (context, constraints) {
                            // Hitung jumlah kolom responsif:
                            // >= 1150px: 4 kolom
                            // >= 840px: 3 kolom
                            // < 840px: 2 kolom
                            int crossAxisCount = 4;
                            if (constraints.maxWidth < 840) {
                              crossAxisCount = 2;
                            } else if (constraints.maxWidth < 1150) {
                              crossAxisCount = 3;
                            }

                            return GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                crossAxisSpacing: 24,
                                mainAxisSpacing: 28,
                                childAspectRatio: 0.72, // Proporsi kartu Yesplis
                              ),
                              itemCount: filteredEvents.length,
                              itemBuilder: (context, index) {
                                final event = filteredEvents[index];
                                return VeriaWebEventCard(event: event);
                              },
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 40),

            // 5. FOOTER RESMI VERIA
            const VeriaWebFooter(),
          ],
        ),
      ),
    );
  }

  /// Banner Promo Megah & Sinematik di bagian atas
  Widget _buildHeroBanner(List<Event> featured) {
    if (featured.isEmpty) return const SizedBox.shrink();
    final leadEvent = featured.first;

    return Container(
      width: double.infinity,
      color: const Color(0xFF0F172A),
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 36),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Container(
            height: 340,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              image: DecorationImage(
                image: NetworkImage(leadEvent.thumbnailUrl),
                fit: BoxFit.cover,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 25,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Gradient Dramatis Hitam/Merah
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      begin: Alignment.centerRight,
                      end: Alignment.centerLeft,
                      colors: [
                        Colors.transparent,
                        const Color(0xFF0F172A).withValues(alpha: 0.75),
                        const Color(0xFF0F172A).withValues(alpha: 0.96),
                      ],
                    ),
                  ),
                ),

                // Konten Hero
                Padding(
                  padding: const EdgeInsets.all(40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: VeriaColors.primary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.local_fire_department_rounded,
                                color: Colors.white, size: 14),
                            SizedBox(width: 6),
                            Text(
                              'EVENT TERPOPULER BULAN INI',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 620),
                        child: Text(
                          leadEvent.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            height: 1.2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 20,
                        runSpacing: 6,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.place_rounded,
                                  size: 16, color: Color(0xFF94A3B8)),
                              const SizedBox(width: 6),
                              Text(
                                '${leadEvent.venue}, ${leadEvent.city}',
                                style: const TextStyle(
                                  color: Color(0xFFE2E8F0),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.calendar_month_rounded,
                                  size: 16, color: Color(0xFF94A3B8)),
                              const SizedBox(width: 6),
                              Text(
                                '${leadEvent.eventDate.day}/${leadEvent.eventDate.month}/${leadEvent.eventDate.year}',
                                style: const TextStyle(
                                  color: Color(0xFFE2E8F0),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () {
                          context.push('/events/${leadEvent.id}');
                        },
                        icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                        label: const Text('Beli Tiket Sekarang'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: VeriaColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 0,
                          textStyle: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Toolbar Filter Mendatar (Kategori, Kota, Format)
  Widget _buildFilterToolbar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Row(
            children: [
              // Kategori Chips
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _categories.map((cat) {
                      final isSelected = _selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(cat),
                          selected: isSelected,
                          onSelected: (val) {
                            setState(() {
                              _selectedCategory = cat;
                            });
                          },
                          labelStyle: TextStyle(
                            fontSize: 12.5,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF475569),
                          ),
                          selectedColor: const Color(0xFF0F172A),
                          backgroundColor: const Color(0xFFF1F5F9),
                          side: BorderSide(
                            color: isSelected
                                ? const Color(0xFF0F172A)
                                : const Color(0xFFE2E8F0),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),

              const SizedBox(width: 24),

              // Dropdown Filter Lokasi Kota
              Container(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFCBD5E1)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedCity,
                    icon: const Icon(Icons.keyboard_arrow_down_rounded,
                        size: 18, color: Color(0xFF64748B)),
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0F172A),
                    ),
                    items: _cities.map((city) {
                      return DropdownMenuItem(
                        value: city,
                        child: Text(city),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedCity = val);
                    },
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // Format Selector (Semua / Offline / Online)
              Container(
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    _formatTabItem('Semua'),
                    _formatTabItem('Offline'),
                    _formatTabItem('Online'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _formatTabItem(String format) {
    final isSelected = _selectedFormat == format;
    return InkWell(
      onTap: () => setState(() => _selectedFormat = format),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                  ),
                ]
              : null,
        ),
        child: Text(
          format,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? VeriaColors.primary
                : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }

  bool _hasActiveFilters() {
    return _selectedCategory != 'Semua' ||
        _selectedCity != 'Semua Kota' ||
        _selectedFormat != 'Semua' ||
        _searchController.text.isNotEmpty;
  }

  void _resetFilters() {
    setState(() {
      _selectedCategory = 'Semua';
      _selectedCity = 'Semua Kota';
      _selectedFormat = 'Semua';
      _searchController.clear();
    });
  }

  Widget _buildWebSectionHeader(String title, {bool isAccent = false}) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 22,
          decoration: BoxDecoration(
            color: VeriaColors.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: isAccent ? VeriaColors.primary : const Color(0xFF0F172A),
            letterSpacing: isAccent ? 2.0 : -0.3,
          ),
        ),
      ],
    );
  }

  Widget _buildWebHorizontalSection({
    required String title,
    required List<Event> events,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildWebSectionHeader(title),
        const SizedBox(height: 16),
        SizedBox(
          height: 365,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: events.length,
            separatorBuilder: (_, __) => const SizedBox(width: 20),
            itemBuilder: (context, index) => SizedBox(
              width: 280,
              child: VeriaWebEventCard(
                event: events[index],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyWebState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 60),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.event_busy_rounded,
            size: 64,
            color: Color(0xFF94A3B8),
          ),
          const SizedBox(height: 16),
          const Text(
            'Tidak ada event yang sesuai dengan filter',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Coba ubah kata kunci pencarian, kategori, atau pilihan lokasi kota.',
            style: TextStyle(
              fontSize: 13,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _resetFilters,
            style: ElevatedButton.styleFrom(
              backgroundColor: VeriaColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Tampilkan Semua Event'),
          ),
        ],
      ),
    );
  }
}
