import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/providers.dart';
import '../../../app/theme/colors.dart';
import '../../../app/theme/text_styles.dart';
import '../../../core/utils/currency_formatter.dart';
import 'event_filter_bottom_sheet.dart';
/// Halaman Khusus Eksplorasi Event ("Lihat Semua")
/// Desain mewah bergaya katalog eksplorasi tiket & festival sesuai referensi
class EventDiscoveryScreen extends ConsumerStatefulWidget {
  final String title;
  final String? initialCategory;
  final String? initialCity;
  final String? initialFormat;
  final bool showBackButton;

  const EventDiscoveryScreen({
    super.key,
    required this.title,
    this.initialCategory,
    this.initialCity,
    this.initialFormat,
    this.showBackButton = true,
  });

  @override
  ConsumerState<EventDiscoveryScreen> createState() => _EventDiscoveryScreenState();
}

class _EventDiscoveryScreenState extends ConsumerState<EventDiscoveryScreen> {
  final TextEditingController _searchController = TextEditingController();
  late String _selectedCategory;
  late String _selectedCity;
  late String _selectedFormat;
  DateTime? _selectedDate;
  String _dateFilterMode = 'Semua Tanggal';
  final List<String> _categories = [
    'Semua',
    'Musik',
    'Olahraga',
    'Seminar',
    'Seni',
    'Lainnya',
  ];

  final List<String> _cities = [
    'Semua Kota',
    'Jakarta',
    'Bandung',
    'Surabaya',
    'Yogyakarta',
    'Semarang',
    'Medan',
    'Palembang',
    'Banda Aceh',
    'Bali',
    'Lombok',
    'Kupang',
    'Balikpapan',
    'Pontianak',
    'Banjarmasin',
    'IKN Nusantara',
    'Makassar',
    'Manado',
    'Ambon',
    'Jayapura',
  ];

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory ?? 'Semua';
    _selectedCity = widget.initialCity ?? 'Semua Kota';
    _selectedFormat = widget.initialFormat ?? 'Semua';
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Event> _getFilteredEvents(List<Event> allEvents) {
    return allEvents.where((e) {
      if (!e.isActive) return false;

      // Filter teks pencarian
      final query = _searchController.text.trim().toLowerCase();
      if (query.isNotEmpty) {
        final matchTitle = e.title.toLowerCase().contains(query);
        final matchCity = e.city.toLowerCase().contains(query);
        final matchVenue = e.venue.toLowerCase().contains(query);
        final matchCategory = e.category.toLowerCase().contains(query);
        final matchOrganizer = e.organizerName.toLowerCase().contains(query);
        if (!matchTitle && !matchCity && !matchVenue && !matchCategory && !matchOrganizer) {
          return false;
        }
      }

      // Filter Kategori
      if (_selectedCategory != 'Semua' && e.category != _selectedCategory) {
        return false;
      }

      // Filter Kota
      if (_selectedCity != 'Semua Kota' && e.city != _selectedCity) {
        return false;
      }

      // Filter Format
      if (_selectedFormat == 'Online' && !e.isOnline) return false;
      if (_selectedFormat == 'Offline' && e.isOnline) return false;

      // Filter Tanggal
      if (_dateFilterMode == 'Bulan Ini') {
        final now = DateTime.now();
        if (e.eventDate.year != now.year || e.eventDate.month != now.month) {
          return false;
        }
      } else if (_dateFilterMode == 'Bulan Depan') {
        final now = DateTime.now();
        final nextMonth = now.month == 12 ? 1 : now.month + 1;
        final nextYear = now.month == 12 ? now.year + 1 : now.year;
        if (e.eventDate.year != nextYear || e.eventDate.month != nextMonth) {
          return false;
        }
      } else if (_selectedDate != null) {
        final isSameDate = e.eventDate.year == _selectedDate!.year &&
            e.eventDate.month == _selectedDate!.month &&
            e.eventDate.day == _selectedDate!.day;
        if (!isSameDate) return false;
      }

      return true;
    }).toList();
  }

  void _showFilterModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => EventFilterBottomSheet(
        initialFormat: _selectedFormat,
        initialCategory: _selectedCategory,
        initialCity: _selectedCity,
        initialDate: _selectedDate,
        initialDateFilterMode: _dateFilterMode,
        categories: _categories,
        cities: _cities,
        onApply: (format, cat, city, date, dateMode) {
          setState(() {
            _selectedFormat = format;
            _selectedCategory = cat;
            _selectedCity = city;
            _selectedDate = date;
            _dateFilterMode = dateMode;
          });
        },
        onReset: _resetFilters,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allEvents = ref.watch(eventsProvider);
    final displayedEvents = _getFilteredEvents(allEvents);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: widget.showBackButton,
        leading: (widget.showBackButton || MediaQuery.of(context).size.width >= 800)
            ? IconButton(
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 20,
                  color: VeriaColors.textPrimary,
                ),
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/home');
                  }
                },
              )
            : null,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.title,
              style: VeriaTextStyles.heading2.copyWith(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: VeriaColors.textPrimary,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              'Temukan Keseruan & Amankan Tiketmu',
              style: VeriaTextStyles.bodySmall.copyWith(
                fontSize: 11.5,
                color: VeriaColors.textSecondary,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded, color: VeriaColors.primary),
            tooltip: 'Filter Lanjutan',
            onPressed: _showFilterModal,
          ),
          const SizedBox(width: 4),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: VeriaColors.border.withValues(alpha: 0.6),
            height: 1,
          ),
        ),
      ),
      body: Column(
        children: [
          // Search & Filter Action Bar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            child: Column(
              children: [
                // Search Input Box
                Container(
                  height: 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color(0xFFE2E8F0),
                      width: 1,
                    ),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    style: VeriaTextStyles.bodyMedium.copyWith(
                      color: VeriaColors.textPrimary,
                      fontSize: 13.5,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Cari event, artis, atau lokasi...',
                      hintStyle: VeriaTextStyles.bodySmall.copyWith(
                        color: VeriaColors.textDisabled,
                        fontSize: 13,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        size: 20,
                        color: VeriaColors.textSecondary,
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? GestureDetector(
                              onTap: () {
                                _searchController.clear();
                                setState(() {});
                              },
                              child: const Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: VeriaColors.textSecondary,
                              ),
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Filter Button + Ringkasan Filter Aktif (hanya tampilan, tidak bisa diklik)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterBadgeButton(),
                      const SizedBox(width: 8),
                      _buildReadOnlyFilterChip(
                        label: 'Kategori: $_selectedCategory',
                        isActive: _selectedCategory != 'Semua',
                      ),
                      const SizedBox(width: 8),
                      _buildReadOnlyFilterChip(
                        label: 'Lokasi: $_selectedCity',
                        isActive: _selectedCity != 'Semua Kota',
                      ),
                      const SizedBox(width: 8),
                      _buildReadOnlyFilterChip(
                        label: 'Tanggal: ${_formatDateSummary()}',
                        isActive: _selectedDate != null ||
                            _dateFilterMode != 'Semua Tanggal',
                      ),
                      const SizedBox(width: 8),
                      _buildReadOnlyFilterChip(
                        label: 'Format: $_selectedFormat',
                        isActive: _selectedFormat != 'Semua',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Total Result Info Header
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Menampilkan ${displayedEvents.length} event',
                  style: VeriaTextStyles.bodySmall.copyWith(
                    fontWeight: FontWeight.w700,
                    color: VeriaColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                if (_hasActiveFilters())
                  GestureDetector(
                    onTap: _resetFilters,
                    child: Text(
                      'Reset Filter',
                      style: VeriaTextStyles.bodySmall.copyWith(
                        fontWeight: FontWeight.w700,
                        color: VeriaColors.primary,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Event Discovery Grid (responsif: 2 kolom mobile, 3-4 kolom web/desktop)
          Expanded(
            child: displayedEvents.isEmpty
                ? _buildEmptyState()
                : Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1280),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          int crossAxisCount = 2;
                          double childAspectRatio = 0.72;
                          if (constraints.maxWidth >= 1100) {
                            crossAxisCount = 4;
                            childAspectRatio = 0.78;
                          } else if (constraints.maxWidth >= 750) {
                            crossAxisCount = 3;
                            childAspectRatio = 0.76;
                          }

                          return GridView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                            itemCount: displayedEvents.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              crossAxisSpacing: 14,
                              mainAxisSpacing: 14,
                              childAspectRatio: childAspectRatio,
                            ),
                            itemBuilder: (context, index) {
                              final event = displayedEvents[index];
                              return _buildGridEventCard(event);
                            },
                          );
                        },
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  bool _hasActiveFilters() {
    return _selectedCategory != 'Semua' ||
        _selectedCity != 'Semua Kota' ||
        _selectedFormat != 'Semua' ||
        _selectedDate != null ||
        _dateFilterMode != 'Semua Tanggal' ||
        _searchController.text.isNotEmpty;
  }

  void _resetFilters() {
    setState(() {
      _selectedCategory = 'Semua';
      _selectedCity = 'Semua Kota';
      _selectedFormat = 'Semua';
      _selectedDate = null;
      _dateFilterMode = 'Semua Tanggal';
      _searchController.clear();
    });
  }

  Widget _buildFilterBadgeButton() {
    final activeCount = (_selectedCategory != 'Semua' ? 1 : 0) +
        (_selectedCity != 'Semua Kota' ? 1 : 0) +
        (_selectedFormat != 'Semua' ? 1 : 0) +
        (_selectedDate != null || _dateFilterMode != 'Semua Tanggal' ? 1 : 0);

    return InkWell(
      onTap: _showFilterModal,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: activeCount > 0 ? const Color(0xFFF1F5F9) : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: activeCount > 0 ? const Color(0xFF0F172A) : const Color(0xFFCBD5E1),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.tune_rounded,
              size: 15,
              color: activeCount > 0 ? const Color(0xFF0F172A) : VeriaColors.textPrimary,
            ),
            const SizedBox(width: 5),
            Text(
              'Filter',
              style: TextStyle(
                fontSize: 12,
                fontWeight: activeCount > 0 ? FontWeight.w700 : FontWeight.w600,
                color: activeCount > 0 ? const Color(0xFF0F172A) : VeriaColors.textPrimary,
              ),
            ),
            if (activeCount > 0) ...[
              const SizedBox(width: 5),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$activeCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatDateSummary() {
    if (_selectedDate != null) {
      return DateFormat('d MMM yyyy', 'id_ID').format(_selectedDate!);
    }
    return _dateFilterMode;
  }

  /// Chip ringkasan filter yang hanya menampilkan status filter aktif (tidak bisa diklik).
  Widget _buildReadOnlyFilterChip({
    required String label,
    required bool isActive,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isActive ? const Color(0xFF0F172A) : const Color(0xFFE2E8F0),
          width: 1,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
          color: isActive ? Colors.white : VeriaColors.textSecondary,
        ),
      ),
    );
  }

  /// Kartu event 2 kolom bergaya katalog ringkas (gambar, judul, tanggal, lokasi, harga).
  Widget _buildGridEventCard(Event event) {
    final lowestPrice = event.minPrice;
    final dateFormatted = DateFormat('d MMM yyyy', 'id_ID').format(event.eventDate);
    final formattedPrice = lowestPrice > 0
        ? CurrencyFormatter.formatRupiah(lowestPrice)
        : 'Gratis';

    return InkWell(
      onTap: () => context.push('/events/${event.id}'),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE2E8F0)),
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
              child: Image.network(
                event.thumbnailUrl,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(color: VeriaColors.surfaceLight);
                },
                errorBuilder: (_, __, ___) => Container(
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
                        color: VeriaColors.textPrimary,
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
                            dateFormatted,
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
                        Icon(
                          event.isOnline
                              ? Icons.laptop_chromebook_rounded
                              : Icons.location_on_outlined,
                          size: 12,
                          color: VeriaColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            event.isOnline ? 'Online' : event.city,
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
                    if (event.isSoldOut)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Tiket habis',
                          style: VeriaTextStyles.bodySmall.copyWith(
                            color: VeriaColors.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                        ),
                      )
                    else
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

  Widget _buildEmptyState() {
    final isDateFilterOnly = (_selectedDate != null || _dateFilterMode != 'Semua Tanggal') &&
        _selectedCategory == 'Semua' &&
        _selectedCity == 'Semua Kota' &&
        _selectedFormat == 'Semua' &&
        _searchController.text.isEmpty;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: isDateFilterOnly ? const Color(0xFFEFF6FF) : const Color(0xFFF1F5F9),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isDateFilterOnly ? Icons.event_busy_rounded : Icons.search_off_rounded,
                size: 52,
                color: isDateFilterOnly ? VeriaColors.primary : VeriaColors.textDisabled,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isDateFilterOnly ? 'Tidak Ada Event di Tanggal Ini' : 'Tidak ada event ditemukan',
              style: VeriaTextStyles.heading3.copyWith(
                color: VeriaColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              isDateFilterOnly
                  ? 'Belum ada jadwal acara pada tanggal yang dipilih. Kamu bisa menjelajahi tanggal event lainnya atau reset filter tanggal.'
                  : 'Coba ubah kata kunci atau sesuaikan filter lokasi, tanggal & kategori.',
              style: VeriaTextStyles.bodySmall.copyWith(
                color: VeriaColors.textSecondary,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_selectedDate != null || _dateFilterMode != 'Semua Tanggal') ...[
                  OutlinedButton.icon(
                    onPressed: () {
                      setState(() {
                        _selectedDate = null;
                        _dateFilterMode = 'Semua Tanggal';
                      });
                    },
                    icon: const Icon(Icons.date_range_rounded, size: 16),
                    label: const Text('Semua Tanggal'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: VeriaColors.primary,
                      side: const BorderSide(color: VeriaColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                ElevatedButton(
                  onPressed: _resetFilters,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: VeriaColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                  child: const Text('Reset Filter'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
