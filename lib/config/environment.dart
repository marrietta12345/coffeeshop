import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Environment configuration loader
/// Loads sensitive credentials from .env file instead of hardcoding them
class AppEnvironment {
  /// Initialize environment variables from .env file
  static Future<void> init() async {
    // On web, .env file loading may fail, so we use try-catch
    // and fall back to default/hardcoded values
    try {
      if (!kIsWeb) {
        await dotenv.load(fileName: '.env');
      } else {
        // Web platform: .env files don't work the same way
        // For development, we'll use the hardcoded values
        // For production, these should be set via environment variables
        print('Running on web - using default configuration');
      }
    } catch (e) {
      print('Warning: Could not load .env file: $e');
      print('Using default configuration values');
    }
  }

  /// Supabase Configuration
  static String get supabaseUrl {
    if (kIsWeb) {
      return 'https://mltdmmpyjdnjxfdxsmyg.supabase.co';
    }
    return dotenv.env['SUPABASE_URL'] ?? 'https://mltdmmpyjdnjxfdxsmyg.supabase.co';
  }

  static String get supabaseAnonKey {
    if (kIsWeb) {
      return 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im1sdGRtbXB5amRuanhmZHhzbXlnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODczNjk2NTEsImV4cCI6MjEwMjk0NTY1MX0.HURPu68Oki2wvcuoOeQDYwv2kzBmgt9VjMXvUuWAKnc';
    }
    return dotenv.env['SUPABASE_ANON_KEY'] ?? '';
  }

  /// Firebase Configuration
  static String get firebaseProjectId {
    if (kIsWeb) {
      return 'kafelo-mobile-application';
    }
    return dotenv.env['FIREBASE_PROJECT_ID'] ?? 'kafelo-mobile-application';
  }

  static String get firebaseMessagingSenderId {
    if (kIsWeb) {
      return '362857030405';
    }
    return dotenv.env['FIREBASE_MESSAGING_SENDER_ID'] ?? '362857030405';
  }

  /// App Environment
  static String get appEnv {
    if (kIsWeb) {
      return 'development';
    }
    return dotenv.env['APP_ENV'] ?? 'development';
  }

  static bool get isDevelopment => appEnv == 'development';
  static bool get isStaging => appEnv == 'staging';
  static bool get isProduction => appEnv == 'production';

  /// Debug Mode
  static bool get debugMode {
    if (kIsWeb) {
      return true;
    }
    final debug = dotenv.env['DEBUG_MODE'];
    return debug == 'true' || debug == '1';
  }

  /// Validate required environment variables
  static bool validateRequired() {
    // On web, we always use hardcoded values for now
    if (kIsWeb) {
      return true;
    }

    final required = [
      'SUPABASE_URL',
      'SUPABASE_ANON_KEY',
    ];

    for (final key in required) {
      if (!dotenv.env.containsKey(key) || dotenv.env[key]!.isEmpty) {
        print('ERROR: Missing required environment variable: $key');
        return false;
      }
    }

    return true;
  }
}

