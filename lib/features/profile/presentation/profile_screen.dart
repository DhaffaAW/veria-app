import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/theme/colors.dart';
import '../../../app/theme/text_styles.dart';



class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authUser = ref.watch(authStateProvider).valueOrNull;
    final profileAsync = ref.watch(currentUserProfileProvider);
    final isPanitiaMode = ref.watch(isPanitiaModeProvider);

    final profile = profileAsync.valueOrNull;
    final displayName = profile?.displayName.isNotEmpty == true
        ? profile!.displayName
        : (authUser?.displayName?.isNotEmpty == true
            ? authUser!.displayName!
            : 'Pengguna Veria');
    final email = profile?.email.isNotEmpty == true
        ? profile!.email
        : (authUser?.email ?? '');
    final photoUrl = profile?.photoUrl ?? authUser?.photoURL;
    // Only show panitia mode if user's verified role is panitia, or panitia session is explicitly verified
    final isPanitia = (profile?.isPanitia ?? false) || isPanitiaMode;
    final isDesktop = MediaQuery.of(context).size.width >= 800;
    return Scaffold(
      backgroundColor: VeriaColors.backgroundLight,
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
        title: Text(
          'Profil',
          style: VeriaTextStyles.heading2,
        ),
        centerTitle: false,
        elevation: 0,
        backgroundColor: VeriaColors.backgroundLight,
        foregroundColor: VeriaColors.textPrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Column(
          children: [
            // Avatar + Name + Email
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 44,
                    backgroundColor: VeriaColors.surfaceLight,
                    child: photoUrl != null && photoUrl.isNotEmpty
                        ? ClipOval(
                            child: CachedNetworkImage(
                              imageUrl: photoUrl,
                              width: 88,
                              height: 88,
                              fit: BoxFit.cover,
                              placeholder: (_, __) => const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: VeriaColors.primary,
                              ),
                              errorWidget: (_, __, ___) => _buildInitialAvatar(displayName),
                            ),
                          )
                        : _buildInitialAvatar(displayName),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    displayName,
                    style: VeriaTextStyles.heading2,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    email,
                    style: VeriaTextStyles.bodyMedium.copyWith(
                      color: VeriaColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (isPanitia) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: VeriaColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: VeriaColors.primaryLight,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        'Panitia Event',
                        style: VeriaTextStyles.label.copyWith(
                          color: VeriaColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Card wrapper for list items
            Container(
              decoration: BoxDecoration(
                color: VeriaColors.backgroundLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: VeriaColors.border,
                  width: 1,
                ),
              ),
              child: Column(
                children: [
                  // Tiket Saya
                  ListTile(
                    leading: const Icon(
                      Icons.confirmation_number_outlined,
                      color: VeriaColors.textPrimary,
                    ),
                    title: Text(
                      'Tiket Saya',
                      style: VeriaTextStyles.label.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.chevron_right_rounded,
                      color: VeriaColors.textSecondary,
                    ),
                    onTap: () => context.go('/my-tickets'),
                  ),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: VeriaColors.border,
                  ),

                  // Panel Panitia (Hanya muncul jika akun memang terdaftar sebagai Panitia)
                  if (isPanitia) ...[
                    ListTile(
                      leading: const Icon(
                        Icons.qr_code_scanner_rounded,
                        color: VeriaColors.primary,
                      ),
                      title: Text(
                        'Portal Validasi Tiket Panitia',
                        style: VeriaTextStyles.label.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: VeriaColors.primary,
                        ),
                      ),
                      subtitle: Text(
                        'Buka scanner kamera untuk cek validasi tiket pengunjung.',
                        style: VeriaTextStyles.bodySmall,
                      ),
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: VeriaColors.primary,
                      ),
                      onTap: () => context.push('/validator'),
                    ),
                    ListTile(
                      leading: const Icon(
                        Icons.lock_open_rounded,
                        color: VeriaColors.warning,
                      ),
                      title: Text(
                        'Keluar Mode Staf Panitia',
                        style: VeriaTextStyles.label.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: VeriaColors.warning,
                        ),
                      ),
                      subtitle: Text(
                        'Kunci kembali akses portal staf dan kembali ke mode customer.',
                        style: VeriaTextStyles.bodySmall,
                      ),
                      trailing: const Icon(
                        Icons.check_circle_outline_rounded,
                        color: VeriaColors.warning,
                      ),
                      onTap: () {
                        ref.read(isPanitiaModeProvider.notifier).state = false;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Berhasil keluar dari Mode Staf Panitia.'),
                            backgroundColor: VeriaColors.textPrimary,
                          ),
                        );
                      },
                    ),
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: VeriaColors.border,
                    ),
                  ],

                  // Keluar
                  ListTile(
                    leading: const Icon(
                      Icons.logout_rounded,
                      color: VeriaColors.error,
                    ),
                    title: Text(
                      'Keluar',
                      style: VeriaTextStyles.label.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: VeriaColors.error,
                      ),
                    ),
                    onTap: () => _showLogoutDialog(context, ref),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInitialAvatar(String name) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';
    return Container(
      width: 88,
      height: 88,
      decoration: const BoxDecoration(
        color: VeriaColors.surfaceLight,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          initial,
          style: VeriaTextStyles.heading1.copyWith(
            color: VeriaColors.primary,
          ),
        ),
      ),
    );
  }

  Future<void> _showLogoutDialog(BuildContext context, WidgetRef ref) async {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Text(
            'Yakin ingin keluar?',
            style: VeriaTextStyles.heading3,
          ),
          content: Text(
            'Kamu harus masuk kembali untuk melihat tiket dan riwayat pesanan.',
            style: VeriaTextStyles.bodyMedium,
          ),
          actionsPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              style: TextButton.styleFrom(
                foregroundColor: VeriaColors.textSecondary,
                textStyle: VeriaTextStyles.label,
              ),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                try {
                  ref.read(guestUserProvider.notifier).state = null;
                  ref.read(isPanitiaModeProvider.notifier).state = false;
                  await ref.read(authServiceProvider).signOut();
                  if (context.mounted) {
                    context.go('/login');
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Gagal keluar: $e'),
                        backgroundColor: VeriaColors.error,
                      ),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: VeriaColors.error,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );
  }
}
