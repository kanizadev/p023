import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  AppConfig._();

  static Future<void> load() async {
    await dotenv.load(fileName: '.env');
  }

  static String get supabaseUrl => dotenv.env['SUPABASE_URL'] ?? '';
  static String get supabaseAnonKey => dotenv.env['SUPABASE_ANON_KEY'] ?? '';

  static bool get isSupabaseConfigured =>
      supabaseUrl.isNotEmpty &&
      supabaseAnonKey.isNotEmpty &&
      !supabaseUrl.contains('your-project');

  static String get fatSecretClientId =>
      dotenv.env['FATSECRET_CLIENT_ID'] ?? '';
  static String get fatSecretClientSecret =>
      dotenv.env['FATSECRET_CLIENT_SECRET'] ?? '';

  static bool get isFatSecretConfigured =>
      fatSecretClientId.isNotEmpty &&
      fatSecretClientSecret.isNotEmpty &&
      !fatSecretClientId.contains('your_') &&
      !fatSecretClientSecret.contains('your_');

  @Deprecated('Use isSupabaseConfigured')
  static bool get isConfigured => isSupabaseConfigured;
}
