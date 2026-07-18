/// Supabase client wrapper
library;

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Wrapper class for Supabase client initialization and access
class SupabaseClientWrapper {
  static SupabaseClient? _client;

  /// Initialize Supabase client
  /// Must be called before accessing [client]
  static Future<void> initialize() async {
    final supabaseUrl = dotenv.env['SUPABASE_URL'];
    final supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'];

    if (supabaseUrl == null || supabaseAnonKey == null) {
      throw Exception(
        'Supabase credentials not found. '
        'Please configure SUPABASE_URL and SUPABASE_ANON_KEY in .env file.',
      );
    }

    await Supabase.initialize(
      url: supabaseUrl,
      publishableKey: supabaseAnonKey,
    );
    _client = Supabase.instance.client;
  }

  /// Get the Supabase client instance
  /// Throws if [initialize] has not been called
  static SupabaseClient get client {
    if (_client == null) {
      throw Exception(
        'SupabaseClientWrapper not initialized. Call initialize() first.',
      );
    }
    return _client!;
  }

  /// Check if the client is initialized
  static bool get isInitialized => _client != null;
}
