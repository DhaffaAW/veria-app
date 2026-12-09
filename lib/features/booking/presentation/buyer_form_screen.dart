import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/theme/colors.dart';
import '../../../app/theme/text_styles.dart';

class BuyerFormScreen extends ConsumerStatefulWidget {
  final String eventId;

  const BuyerFormScreen({super.key, required this.eventId});

  @override
  ConsumerState<BuyerFormScreen> createState() => _BuyerFormScreenState();
}

class _BuyerFormScreenState extends ConsumerState<BuyerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final List<TextEditingController> _attendeeControllers = [];
  bool _isAutoFilled = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isAutoFilled) {
      _prefillUserData();
      _isAutoFilled = true;
    }
  }

  void _prefillUserData() {
    // Check if buyer info already exists in booking state
    final booking = ref.read(bookingProvider);
    if (booking.buyerInfo != null) {
      _nameController.text = booking.buyerInfo!.name;
      _emailController.text = booking.buyerInfo!.email;
      final phone = booking.buyerInfo!.phone;
      _phoneController.text =
          phone.startsWith('+62') ? phone.substring(3).trim() : phone;
      return;
    }

    // Auto-fill from user profile
    final userProfile = ref.read(currentUserProfileProvider).valueOrNull;
    if (userProfile != null) {
      if (userProfile.displayName.isNotEmpty) {
        _nameController.text = userProfile.displayName;
      }
      if (userProfile.email.isNotEmpty) {
        _emailController.text = userProfile.email;
      }
    } else {
      // Fallback to FirebaseAuth user
      final authUser = ref.read(authStateProvider).valueOrNull;
      if (authUser != null) {
        if (authUser.displayName != null && authUser.displayName!.isNotEmpty) {
          _nameController.text = authUser.displayName!;
        }
        if (authUser.email != null && authUser.email!.isNotEmpty) {
          _emailController.text = authUser.email!;
        }
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    for (final c in _attendeeControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _onContinue() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final rawPhone = _phoneController.text.trim();
    // Normalize phone number with +62 prefix
    final cleanPhone = rawPhone.startsWith('0') ? rawPhone.substring(1) : rawPhone;
    final fullPhone = '+62$cleanPhone';

    final buyerName = _nameController.text.trim();
    final buyerInfo = BuyerInfo(
      name: buyerName,
      email: _emailController.text.trim(),
      phone: fullPhone,
    );

    final attendeeNames = _attendeeControllers.map((c) {
      final text = c.text.trim();
      return text.isNotEmpty ? text : buyerName;
    }).toList();

    final notifier = ref.read(bookingProvider.notifier);
    notifier.setBuyerInfo(buyerInfo, attendeeNames);

    context.push('/booking/${widget.eventId}/summary');
  }

  InputDecoration _inputDecoration({
    required String labelText,
    required String hintText,
    Widget? prefix,
    String? prefixText,
  }) {
    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      prefix: prefix,
      prefixText: prefixText,
      prefixStyle: VeriaTextStyles.bodyMedium.copyWith(
        color: VeriaColors.textPrimary,
        fontWeight: FontWeight.w500,
      ),
      labelStyle: VeriaTextStyles.bodyMedium.copyWith(
        color: VeriaColors.textSecondary,
      ),
      floatingLabelStyle: VeriaTextStyles.bodySmall.copyWith(
        color: VeriaColors.primary,
        fontWeight: FontWeight.w600,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: VeriaColors.border, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: VeriaColors.border, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: VeriaColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: VeriaColors.error, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: VeriaColors.error, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final booking = ref.watch(bookingProvider);
    final orderItems = booking.toOrderItems(booking.event);
    
    // Buat flat list tiket untuk mapping nama peserta: [Kategori A, Kategori A, Kategori B]
    final List<String> ticketCategoryLabels = [];
    for (final item in orderItems) {
      for (int i = 0; i < item.quantity; i++) {
        ticketCategoryLabels.add(item.ticketCategoryName);
      }
    }
    final totalTickets = ticketCategoryLabels.isNotEmpty ? ticketCategoryLabels.length : booking.totalQuantity;

    // Sinkronisasi controller peserta dengan jumlah tiket
    while (_attendeeControllers.length < totalTickets) {
      final index = _attendeeControllers.length;
      final savedName = index < booking.attendeeNames.length
          ? booking.attendeeNames[index]
          : (index == 0 ? _nameController.text : '');
      _attendeeControllers.add(TextEditingController(text: savedName));
    }
    while (_attendeeControllers.length > totalTickets) {
      _attendeeControllers.removeLast().dispose();
    }

    return Scaffold(
      backgroundColor: VeriaColors.surfaceLight,
      appBar: AppBar(
        title: Text(
          'Data Pemesan & Tiket',
          style: VeriaTextStyles.heading3.copyWith(
            color: VeriaColors.textPrimary,
          ),
        ),
        backgroundColor: VeriaColors.backgroundLight,
        elevation: 0,
        scrolledUnderElevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: VeriaColors.border,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Data Kontak Pemesan',
                style: VeriaTextStyles.heading2.copyWith(
                  color: VeriaColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'E-tiket akan dikirimkan ke email yang dicantumkan.',
                style: VeriaTextStyles.bodySmall.copyWith(
                  color: VeriaColors.textSecondary,
                ),
              ),
              const SizedBox(height: 20),
              // Nama Lengkap
              TextFormField(
                controller: _nameController,
                decoration: _inputDecoration(
                  labelText: 'Nama Lengkap',
                  hintText: 'Masukkan nama sesuai KTP/ID',
                ),
                style: VeriaTextStyles.bodyMedium.copyWith(
                  color: VeriaColors.textPrimary,
                ),
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama lengkap wajib diisi';
                  }
                  if (value.trim().length < 2) {
                    return 'Nama terlalu pendek';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Alamat Email
              TextFormField(
                controller: _emailController,
                decoration: _inputDecoration(
                  labelText: 'Alamat Email',
                  hintText: 'nama@email.com',
                ),
                style: VeriaTextStyles.bodyMedium.copyWith(
                  color: VeriaColors.textPrimary,
                ),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Alamat email wajib diisi';
                  }
                  final emailRegex = RegExp(
                    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
                  );
                  if (!emailRegex.hasMatch(value.trim())) {
                    return 'Format email tidak valid';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Nomor HP
              TextFormField(
                controller: _phoneController,
                decoration: _inputDecoration(
                  labelText: 'Nomor HP',
                  hintText: '81234567890',
                  prefixText: '+62 ',
                ),
                style: VeriaTextStyles.bodyMedium.copyWith(
                  color: VeriaColors.textPrimary,
                ),
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(13),
                ],
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nomor HP wajib diisi';
                  }
                  if (value.trim().length < 8) {
                    return 'Nomor HP minimal 8 digit';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              const Divider(color: VeriaColors.border, height: 1),
              const SizedBox(height: 20),

              // Bagian Nama Tiap Peserta / Tiket
              Row(
                children: [
                  const Icon(
                    Icons.badge_outlined,
                    size: 20,
                    color: VeriaColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Nama Peserta ($totalTickets Tiket)',
                    style: VeriaTextStyles.heading2.copyWith(
                      color: VeriaColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Nama peserta wajib diisi dan akan dicetak langsung pada e-tiket masing-masing untuk proses verifikasi di pintu masuk venue.',
                style: VeriaTextStyles.bodySmall.copyWith(
                  color: VeriaColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),

              ...List.generate(totalTickets, (i) {
                final categoryName = i < ticketCategoryLabels.length
                    ? ticketCategoryLabels[i]
                    : 'Tiket';
                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: VeriaColors.backgroundLight,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: VeriaColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Tiket ${i + 1}',
                            style: VeriaTextStyles.bodyMedium.copyWith(
                              fontWeight: FontWeight.w700,
                              color: VeriaColors.textPrimary,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: VeriaColors.surfaceLight,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: VeriaColors.border),
                            ),
                            child: Text(
                              categoryName,
                              style: VeriaTextStyles.bodySmall.copyWith(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: VeriaColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (i == 0) ...[
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: () {
                            if (_nameController.text.isNotEmpty) {
                              setState(() {
                                _attendeeControllers[0].text = _nameController.text;
                              });
                            }
                          },
                          child: Row(
                            children: [
                              const Icon(
                                Icons.copy_rounded,
                                size: 14,
                                color: VeriaColors.primary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Gunakan nama pemesan utama',
                                style: VeriaTextStyles.bodySmall.copyWith(
                                  color: VeriaColors.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _attendeeControllers[i],
                        decoration: _inputDecoration(
                          labelText: 'Nama Lengkap Peserta ${i + 1}',
                          hintText: 'Sesuai KTP / Paspor / Kartu Identitas',
                        ),
                        style: VeriaTextStyles.bodyMedium.copyWith(
                          color: VeriaColors.textPrimary,
                        ),
                        textInputAction: i < totalTickets - 1
                            ? TextInputAction.next
                            : TextInputAction.done,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Nama peserta tiket ${i + 1} wajib diisi';
                          }
                          if (value.trim().length < 2) {
                            return 'Nama peserta terlalu pendek';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        decoration: const BoxDecoration(
          color: VeriaColors.backgroundLight,
          border: Border(
            top: BorderSide(color: VeriaColors.border, width: 1),
          ),
        ),
        child: SizedBox(
          height: 52,
          child: ElevatedButton(
            onPressed: _onContinue,
            style: ElevatedButton.styleFrom(
              backgroundColor: VeriaColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Lanjutkan',
              style: VeriaTextStyles.label.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
