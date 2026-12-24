import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Browser/mobile-safe Supabase configuration. Only the publishable/anon key
/// belongs here; service-role credentials are accepted nowhere in the app.
abstract final class BackendConfig {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  static bool get isConfigured =>
      supabaseUrl.startsWith('https://') && supabasePublishableKey.isNotEmpty;
}

class BackendRuntime {
  const BackendRuntime._(this.client);

  final SupabaseClient? client;
  bool get isConfigured => client != null;

  static Future<BackendRuntime> initialize() async {
    if (!BackendConfig.isConfigured) {
      if (BackendConfig.supabaseUrl.isNotEmpty ||
          BackendConfig.supabasePublishableKey.isNotEmpty ||
          const bool.fromEnvironment('REQUIRE_BACKEND')) {
        throw StateError('Konfigurasi Supabase belum lengkap.');
      }
      return const BackendRuntime._(null);
    }
    if (BackendConfig.supabasePublishableKey.startsWith('sb_secret_')) {
      throw StateError('Gunakan publishable key pada aplikasi.');
    }
    if (kIsWeb && Uri.base.scheme != 'http' && Uri.base.scheme != 'https') {
      throw StateError(
        'Supabase authentication requires an http(s) web origin.',
      );
    }
    await Supabase.initialize(
      url: BackendConfig.supabaseUrl,
      publishableKey: BackendConfig.supabasePublishableKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
      ),
    );
    return BackendRuntime._(Supabase.instance.client);
  }
}
