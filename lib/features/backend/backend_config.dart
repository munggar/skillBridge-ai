import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Browser/mobile-safe Supabase configuration. Only the publishable key
/// belongs here; service-role credentials are accepted nowhere in the app.
abstract final class BackendConfig {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  static const requireBackend = bool.fromEnvironment(
    'REQUIRE_BACKEND',
    defaultValue: kReleaseMode,
  );
  static bool validPublicConfig(String url, String key) {
    final uri = Uri.tryParse(url);
    return uri != null &&
        uri.scheme == 'https' &&
        uri.host.isNotEmpty &&
        uri.userInfo.isEmpty &&
        !uri.hasQuery &&
        !uri.hasFragment &&
        (uri.path.isEmpty || uri.path == '/') &&
        RegExp(r'^sb_publishable_[A-Za-z0-9_-]+$').hasMatch(key);
  }

  static bool get isConfigured =>
      validPublicConfig(supabaseUrl, supabasePublishableKey);
}

class BackendRuntime {
  const BackendRuntime._(this.client);

  final SupabaseClient? client;
  bool get isConfigured => client != null;

  static Future<BackendRuntime> initialize() async {
    if (!BackendConfig.isConfigured) {
      if (BackendConfig.supabaseUrl.isNotEmpty ||
          BackendConfig.supabasePublishableKey.isNotEmpty ||
          BackendConfig.requireBackend) {
        throw StateError('Konfigurasi Supabase belum lengkap.');
      }
      return const BackendRuntime._(null);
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
