import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/theme/colors.dart';
import '../../../app/theme/text_styles.dart';

enum _AuthViewMode { landing, login, register }

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  static const String _panitiaSecret = '123';
  static final Map<String, String> _localRegisteredAccounts = {};

  _AuthViewMode _viewMode = _AuthViewMode.landing;
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String _mapAuthError(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'invalid-email':
          return 'Format email tidak valid.';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Email atau password salah.';
        case 'email-already-in-use':
          return 'Email sudah terdaftar. Silakan masuk.';
        case 'weak-password':
          return 'Password terlalu lemah (minimal 6 karakter).';
        case 'too-many-requests':
          return 'Terlalu banyak percobaan. Coba lagi nanti.';
        case 'network-request-failed':
          return 'Koneksi internet bermasalah.';
        case 'operation-not-allowed':
          return 'Metode login email belum diaktifkan di Firebase Console.';
        case 'ERROR_ABORTED_BY_USER':
          return 'Login Google dibatalkan.';
      }
    }
    return e.toString();
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: VeriaColors.error,
      ),
    );
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() => _isLoading = true);
    try {
      final authService = ref.read(authServiceProvider);
      await authService.signInWithGoogle();
      if (!mounted) return;
      ref.read(isPanitiaModeProvider.notifier).state = false;
      context.go('/home');
    } catch (e) {
      _showError('Gagal masuk: ${_mapAuthError(e)}');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleEmailAuth() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (email.isEmpty || !email.contains('@')) {
      _showError('Masukkan alamat email yang valid.');
      return;
    }
    if (password.length < 6) {
      _showError('Password minimal 6 karakter.');
      return;
    }
    if (_viewMode == _AuthViewMode.register && password != confirmPassword) {
      _showError('Konfirmasi password tidak cocok.');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final authService = ref.read(authServiceProvider);
      if (_viewMode == _AuthViewMode.register) {
        try {
          await authService.registerWithEmailPassword(
            email: email,
            password: password,
          );
          await authService.signOut();
        } on FirebaseAuthException catch (e) {
          if (e.code != 'operation-not-allowed') rethrow;
          _localRegisteredAccounts[email.toLowerCase()] = password;
        }
        if (!mounted) return;
        _passwordController.clear();
        _confirmPasswordController.clear();
        _switchMode(_AuthViewMode.login);
        return;
      }

      final normalizedEmail = email.toLowerCase();
      if (_localRegisteredAccounts.containsKey(normalizedEmail)) {
        if (_localRegisteredAccounts[normalizedEmail] != password) {
          _showError('Email atau password salah.');
          return;
        }
        if (!mounted) return;
        ref.read(isPanitiaModeProvider.notifier).state = false;
        ref.read(guestUserProvider.notifier).state = UserProfile(
          uid: 'email_${DateTime.now().millisecondsSinceEpoch}',
          displayName: email.split('@').first,
          email: email,
          role: UserRole.buyer,
          createdAt: DateTime.now(),
        );
        context.go('/home');
        return;
      }

      await authService.signInWithEmailPassword(
        email: email,
        password: password,
      );
      if (!mounted) return;
      ref.read(isPanitiaModeProvider.notifier).state = false;
      context.go('/home');
    } catch (e) {
      _showError(_mapAuthError(e));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _showForgotPasswordDialog() async {
    String resetEmail = _emailController.text.trim();
    String? errorText;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Lupa Password',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Masukkan email terdaftar untuk menerima tautan reset password.',
                style: TextStyle(
                  fontSize: 13,
                  color: VeriaColors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: resetEmail,
                keyboardType: TextInputType.emailAddress,
                onChanged: (value) => resetEmail = value,
                decoration: InputDecoration(
                  hintText: 'Alamat email',
                  errorText: errorText,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                final email = resetEmail.trim();
                if (email.isEmpty || !email.contains('@')) {
                  setDialogState(() => errorText = 'Email tidak valid.');
                  return;
                }
                try {
                  await ref
                      .read(authServiceProvider)
                      .sendPasswordResetEmail(email);
                  if (!ctx.mounted) return;
                  Navigator.of(ctx).pop();
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Tautan reset password telah dikirim ke emailmu.'),
                      backgroundColor: VeriaColors.success,
                    ),
                  );
                } catch (e) {
                  setDialogState(() => errorText = _mapAuthError(e));
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: VeriaColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Kirim'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showPanitiaPasswordDialog() async {
    String pinInput = '';
    bool obscurePin = true;
    String? errorText;

    final verified = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: VeriaColors.backgroundLight,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Text(
            'Akses Staf Panitia',
            style: VeriaTextStyles.heading3,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Masukkan PIN otoritas panitia untuk membuka portal scanner tiket.',
                style: VeriaTextStyles.bodySmall.copyWith(
                  color: VeriaColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                obscureText: obscurePin,
                autofocus: true,
                keyboardType: TextInputType.number,
                onChanged: (value) => pinInput = value,
                decoration: InputDecoration(
                  hintText: 'PIN Panitia',
                  errorText: errorText,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: VeriaColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide:
                        const BorderSide(color: VeriaColors.primary, width: 2),
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      obscurePin
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () {
                      setDialogState(() => obscurePin = !obscurePin);
                    },
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                if (pinInput.trim() == _panitiaSecret) {
                  Navigator.of(ctx).pop(true);
                } else {
                  setDialogState(() =>
                      errorText = 'PIN salah! Hanya staf panitia yang memiliki akses.');
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: VeriaColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Masuk'),
            ),
          ],
        ),
      ),
    );

    if (verified == true && mounted) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      if (!mounted) return;
      ref.read(isPanitiaModeProvider.notifier).state = true;
      ref.read(guestUserProvider.notifier).state = UserProfile(
        uid: 'panitia_${DateTime.now().millisecondsSinceEpoch}',
        displayName: 'Panitia Veria',
        email: 'panitia@veria.id',
        role: UserRole.panitia,
        createdAt: DateTime.now(),
      );
      context.go('/validator');
    }
  }

  void _switchMode(_AuthViewMode mode) {
    setState(() {
      _viewMode = mode;
      _obscurePassword = true;
      _obscureConfirmPassword = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_viewMode != _AuthViewMode.landing) {
      return _buildEmailAuthView();
    }

    return Scaffold(
      backgroundColor: VeriaColors.backgroundLight,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Spacer(flex: 2),
              const _LogoWidget(size: 100),
              const SizedBox(height: 24),
              Text(
                'Veria',
                style: VeriaTextStyles.heading1,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Pesan tiket. Hadiri event.',
                style: VeriaTextStyles.bodyLarge.copyWith(
                  color: VeriaColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const Spacer(flex: 3),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed:
                      _isLoading ? null : () => _switchMode(_AuthViewMode.login),
                  icon: const Icon(Icons.email_outlined, size: 20),
                  label: const Text('Masuk dengan Email'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: VeriaColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: VeriaTextStyles.bodyLarge.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  onPressed: _isLoading ? null : _handleGoogleSignIn,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: VeriaColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _GoogleIcon(),
                            const SizedBox(width: 12),
                            Text(
                              'Lanjutkan dengan Google',
                              style: VeriaTextStyles.bodyLarge.copyWith(
                                color: VeriaColors.textPrimary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: TextButton(
                  onPressed: _isLoading ? null : _showPanitiaPasswordDialog,
                  style: TextButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Masuk sebagai Panitia',
                    style: VeriaTextStyles.bodyMedium.copyWith(
                      color: VeriaColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Dengan login, Anda menyetujui Syarat dan Ketentuan kami.',
                style: VeriaTextStyles.bodySmall.copyWith(
                  color: VeriaColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmailAuthView() {
    final isRegister = _viewMode == _AuthViewMode.register;
    final canSubmit = _emailController.text.trim().isNotEmpty &&
        _passwordController.text.isNotEmpty &&
        (!isRegister || _confirmPasswordController.text.isNotEmpty);

    return Scaffold(
      backgroundColor: VeriaColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: VeriaColors.backgroundLight,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: VeriaColors.textPrimary,
          ),
          onPressed: _isLoading
              ? null
              : () => _switchMode(_AuthViewMode.landing),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isRegister ? 'Daftar' : 'Masuk',
                style: VeriaTextStyles.heading1.copyWith(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                isRegister
                    ? 'Silahkan buat akun Veria, atau klik Masuk sekarang untuk masuk ke akun Veria kamu'
                    : 'Silahkan masuk ke akun Veria kamu, atau klik Daftar Sekarang untuk mendaftar di Veria',
                style: VeriaTextStyles.bodyMedium.copyWith(
                  color: VeriaColors.textSecondary,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 24),

              // Email
              Text(
                'Email',
                style: VeriaTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w700,
                  color: VeriaColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Alamat email',
                  hintStyle: const TextStyle(color: VeriaColors.textDisabled),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: VeriaColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: VeriaColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: VeriaColors.primary,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Password
              Text(
                'Password',
                style: VeriaTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w700,
                  color: VeriaColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Password',
                  hintStyle: const TextStyle(color: VeriaColors.textDisabled),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: VeriaColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: VeriaColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: VeriaColors.primary,
                      width: 1.5,
                    ),
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: VeriaColors.textSecondary,
                    ),
                    onPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                  ),
                ),
              ),

              if (isRegister) ...[
                const SizedBox(height: 16),
                Text(
                  'Konfirmasi Password',
                  style: VeriaTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: VeriaColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _confirmPasswordController,
                  obscureText: _obscureConfirmPassword,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Masukan kembali Password',
                    hintStyle: const TextStyle(color: VeriaColors.textDisabled),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: VeriaColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: VeriaColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: VeriaColors.primary,
                        width: 1.5,
                      ),
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureConfirmPassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: VeriaColors.textSecondary,
                      ),
                      onPressed: () {
                        setState(() =>
                            _obscureConfirmPassword = !_obscureConfirmPassword);
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Dengan menekan tombol "Lanjutkan" saya setuju dengan Syarat dan Ketentuan serta Kebijakan Privasi milik Veria.',
                  style: VeriaTextStyles.bodySmall.copyWith(
                    color: VeriaColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],

              const SizedBox(height: 22),

              // Tombol Lanjutkan
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: (_isLoading || !canSubmit) ? null : _handleEmailAuth,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: canSubmit
                        ? VeriaColors.primary
                        : const Color(0xFFF1F5F9),
                    disabledBackgroundColor: const Color(0xFFF1F5F9),
                    foregroundColor: Colors.white,
                    disabledForegroundColor: VeriaColors.textDisabled,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'Lanjutkan',
                          style: VeriaTextStyles.bodyLarge.copyWith(
                            fontWeight: FontWeight.w700,
                            color: canSubmit
                                ? Colors.white
                                : VeriaColors.textDisabled,
                          ),
                        ),
                ),
              ),

              if (!isRegister) ...[
                const SizedBox(height: 10),
                TextButton(
                  onPressed: _isLoading ? null : _showForgotPasswordDialog,
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 36),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'Lupa Password?',
                    style: VeriaTextStyles.bodyMedium.copyWith(
                      color: VeriaColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 20),

              // Divider "atau"
              Row(
                children: [
                  const Expanded(child: Divider(color: VeriaColors.border)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Text(
                      'atau',
                      style: VeriaTextStyles.bodySmall.copyWith(
                        color: VeriaColors.textSecondary,
                      ),
                    ),
                  ),
                  const Expanded(child: Divider(color: VeriaColors.border)),
                ],
              ),
              const SizedBox(height: 18),

              // Tombol Google
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  onPressed: _isLoading ? null : _handleGoogleSignIn,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: const Color(0xFFF8FAFC),
                    side: const BorderSide(color: VeriaColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _GoogleIcon(),
                      const SizedBox(width: 10),
                      Text(
                        'Google',
                        style: VeriaTextStyles.bodyMedium.copyWith(
                          color: VeriaColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // Footer switch Masuk <-> Daftar
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    isRegister
                        ? 'Sudah punya akun? '
                        : 'Belum punya akun? ',
                    style: VeriaTextStyles.bodyMedium.copyWith(
                      color: VeriaColors.textSecondary,
                    ),
                  ),
                  GestureDetector(
                    onTap: _isLoading
                        ? null
                        : () => _switchMode(
                              isRegister
                                  ? _AuthViewMode.login
                                  : _AuthViewMode.register,
                            ),
                    child: Text(
                      isRegister ? 'Masuk sekarang' : 'Daftar Sekarang',
                      style: VeriaTextStyles.bodyMedium.copyWith(
                        color: VeriaColors.primary,
                        fontWeight: FontWeight.w700,
                        decoration: TextDecoration.underline,
                        decorationColor: VeriaColors.primary,
                      ),
                    ),
                  ),
                ],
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

class _LogoWidget extends StatelessWidget {
  final double size;
  const _LogoWidget({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: VeriaColors.primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Text(
          'V',
          style: VeriaTextStyles.heading1.copyWith(
            color: Colors.white,
            fontSize: size * 0.45,
          ),
        ),
      ),
    );
  }
}

class _GoogleIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 22,
      height: 22,
      child: CustomPaint(
        painter: _GoogleGPainter(),
      ),
    );
  }
}

class _GoogleGPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final paintRed = Paint()..color = const Color(0xFFEA4335);
    final paintBlue = Paint()..color = const Color(0xFF4285F4);
    final paintGreen = Paint()..color = const Color(0xFF34A853);
    final paintYellow = Paint()..color = const Color(0xFFFBBC05);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -1.5708,
      1.5708,
      true,
      paintBlue,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      0,
      1.5708,
      true,
      paintGreen,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      1.5708,
      1.5708,
      true,
      paintYellow,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      3.14159,
      1.5708,
      true,
      paintRed,
    );

    canvas.drawCircle(center, radius * 0.58, Paint()..color = Colors.white);

    final barPaint = Paint()..color = paintBlue.color;
    final barRect = Rect.fromLTRB(
      center.dx,
      center.dy - radius * 0.18,
      center.dx + radius,
      center.dy + radius * 0.18,
    );
    canvas.drawRect(barRect, barPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
