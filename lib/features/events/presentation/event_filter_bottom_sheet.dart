import 'package:flutter/material.dart';
import '../../../app/theme/colors.dart';
import '../../../app/theme/text_styles.dart';

class EventFilterBottomSheet extends StatefulWidget {
  final String initialFormat;
  final String initialCategory;
  final String initialCity;
  final DateTime? initialDate;
  final String initialDateFilterMode;
  final List<String> categories;
  final List<String> cities;
  final void Function(String format, String category, String city, DateTime? date, String dateFilterMode) onApply;
  final VoidCallback onReset;
  const EventFilterBottomSheet({
    super.key,
    required this.initialFormat,
    required this.initialCategory,
    required this.initialCity,
    this.initialDate,
    this.initialDateFilterMode = 'Semua Tanggal',
    required this.categories,
    required this.cities,
    required this.onApply,
    required this.onReset,
  });

  @override
  State<EventFilterBottomSheet> createState() => _EventFilterBottomSheetState();
}

class _EventFilterBottomSheetState extends State<EventFilterBottomSheet> {
  late String _selectedFormat;
  late String _selectedCategory;
  late String _selectedCity;
  DateTime? _selectedDate;
  late String _dateFilterMode;
  @override
  void initState() {
    super.initState();
    _selectedFormat = widget.initialFormat;
    _selectedCategory = widget.initialCategory;
    _selectedCity = widget.initialCity;
    _selectedDate = widget.initialDate;
    _dateFilterMode = widget.initialDateFilterMode;
  }

  void _resetLocal() {
    setState(() {
      _selectedFormat = 'Semua';
      _selectedCategory = 'Semua';
      _selectedCity = 'Semua Kota';
      _selectedDate = null;
      _dateFilterMode = 'Semua Tanggal';
    });
  }

  int get _activeCount {
    int count = 0;
    if (_selectedFormat != 'Semua') count++;
    if (_selectedCategory != 'Semua') count++;
    if (_selectedCity != 'Semua Kota') count++;
    if (_selectedDate != null || _dateFilterMode != 'Semua Tanggal') count++;
    return count;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 10, bottom: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: VeriaColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Header: Judul & Tombol Reset
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        'Filter Event',
                        style: VeriaTextStyles.heading2.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (_activeCount > 0) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: VeriaColors.primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$_activeCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  TextButton(
                    onPressed: _resetLocal,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(50, 30),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Reset',
                      style: VeriaTextStyles.bodyMedium.copyWith(
                        color: VeriaColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: VeriaColors.border),

            // Content Scrollable
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Section 1: Format Pelaksanaan
                    _buildSectionHeader(
                      title: 'Format Event',
                      subtitle: 'Pilih offline atau daring',
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _buildFormatOption(
                          label: 'Semua',
                          icon: Icons.grid_view_rounded,
                          formatKey: 'Semua',
                        ),
                        const SizedBox(width: 8),
                        _buildFormatOption(
                          label: 'Offline',
                          icon: Icons.place_rounded,
                          formatKey: 'Offline',
                        ),
                        const SizedBox(width: 8),
                        _buildFormatOption(
                          label: 'Online',
                          icon: Icons.videocam_rounded,
                          formatKey: 'Online',
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Section 2: Kategori Event
                    _buildSectionHeader(
                      title: 'Kategori Event',
                      subtitle: 'Sesuai minat kegiatanmu',
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: widget.categories.map((category) {
                        final isSelected = _selectedCategory == category;
                        return ChoiceChip(
                          label: Text(category),
                          selected: isSelected,
                          onSelected: (_) {
                            setState(() => _selectedCategory = category);
                          },
                          labelStyle: VeriaTextStyles.bodySmall.copyWith(
                            color: isSelected ? Colors.white : VeriaColors.textPrimary,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                          ),
                          backgroundColor: Colors.white,
                          selectedColor: VeriaColors.primary,
                          showCheckmark: false,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(
                              color: isSelected ? VeriaColors.primary : VeriaColors.border,
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),

                    // Section 3: Kota / Lokasi (Jika bukan online only)
                    if (_selectedFormat != 'Online') ...[
                      _buildSectionHeader(
                        title: 'Lokasi Kota',
                        subtitle: 'Kota penyelenggaraan di Indonesia',
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: widget.cities.map((city) {
                          final isSelected = _selectedCity == city;
                          return FilterChip(
                            avatar: city == 'Semua Kota'
                                ? null
                                : Icon(
                                    Icons.location_on_rounded,
                                    size: 13,
                                    color: isSelected ? Colors.white : VeriaColors.textSecondary,
                                  ),
                            label: Text(city),
                            selected: isSelected,
                            onSelected: (_) {
                              setState(() => _selectedCity = city);
                            },
                            labelStyle: VeriaTextStyles.bodySmall.copyWith(
                              fontSize: 12,
                              color: isSelected ? Colors.white : VeriaColors.textPrimary,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                            ),
                            backgroundColor: Colors.white,
                            selectedColor: const Color(0xFF1E293B),
                            showCheckmark: false,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                              side: BorderSide(
                                color: isSelected ? const Color(0xFF1E293B) : VeriaColors.border,
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          );
                        }).toList(),
                      ),
                    ],
                    const SizedBox(height: 20),

                    // Section 4: Waktu & Tanggal Acara
                    _buildSectionHeader(
                      title: 'Waktu Pelaksanaan',
                      subtitle: 'Saring berdasarkan jadwal berlangsung event',
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        'Semua Tanggal',
                        'Bulan Ini',
                        'Bulan Depan',
                      ].map((mode) {
                        final isSelected = _dateFilterMode == mode && _selectedDate == null;
                        return ChoiceChip(
                          label: Text(mode),
                          selected: isSelected,
                          onSelected: (_) {
                            setState(() {
                              _dateFilterMode = mode;
                              _selectedDate = null;
                            });
                          },
                          labelStyle: VeriaTextStyles.bodySmall.copyWith(
                            color: isSelected ? Colors.white : VeriaColors.textPrimary,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                          ),
                          backgroundColor: Colors.white,
                          selectedColor: VeriaColors.primary,
                          showCheckmark: false,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(
                              color: isSelected ? VeriaColors.primary : VeriaColors.border,
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        );
                      }).toList(),
                    ),
                    if (_selectedDate != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: VeriaColors.primaryLight,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: VeriaColors.primary.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.event_rounded, size: 16, color: VeriaColors.primary),
                            const SizedBox(width: 8),
                            Text(
                              'Tanggal spesifik: ${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: VeriaColors.primary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedDate = null;
                                  _dateFilterMode = 'Semua Tanggal';
                                });
                              },
                              child: const Icon(Icons.close_rounded, size: 16, color: VeriaColors.primary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Footer Button: Terapkan Filter
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: VeriaColors.border)),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    widget.onApply(
                      _selectedFormat,
                      _selectedCategory,
                      _selectedCity,
                      _selectedDate,
                      _dateFilterMode,
                    );
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: VeriaColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    _activeCount > 0
                        ? 'Terapkan Filter ($_activeCount)'
                        : 'Terapkan Filter',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required String subtitle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: VeriaTextStyles.heading3.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: VeriaTextStyles.bodySmall.copyWith(
            fontSize: 12,
            color: VeriaColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildFormatOption({
    required String label,
    required IconData icon,
    required String formatKey,
  }) {
    final isSelected = _selectedFormat == formatKey;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedFormat = formatKey;
            // Jika memilih Online, reset kota ke Semua Kota agar konsisten
            if (formatKey == 'Online') {
              _selectedCity = 'Semua Kota';
            }
          });
        },
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? VeriaColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? VeriaColors.primary : VeriaColors.border,
              width: 1.2,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected ? Colors.white : VeriaColors.textSecondary,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: VeriaTextStyles.bodySmall.copyWith(
                  color: isSelected ? Colors.white : VeriaColors.textPrimary,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
