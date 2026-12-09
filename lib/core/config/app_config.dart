/// Konfigurasi kredensial eksternal Veria (Supabase & Gemini AI API).
///
/// Bisa diisi via `--dart-define=SUPABASE_URL=...` saat build/run,
/// atau langsung tempel nilai default di bawah sebelum build APK & Web.
class AppConfig {
  AppConfig._();

  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://qmcloygvsrznvjvrtmid.supabase.co',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_fk2fw_t_ThlaSPAEvMVFrg_QfcgwEjZ',
  );

  static const String geminiApiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: '',
  );

  static bool get isSupabaseConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  static bool get isGeminiConfigured => geminiApiKey.isNotEmpty;
}
