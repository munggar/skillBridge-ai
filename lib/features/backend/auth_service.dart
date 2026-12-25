import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  const AuthService(this._client);
  final SupabaseClient _client;
  String? get _callback =>
      kIsWeb && Uri.base.scheme == 'https' ? '${Uri.base.origin}/' : null;
  static bool validOtp(String code) => RegExp(r'^\d{8}$').hasMatch(code.trim());
  static String errorMessage(Object error, String fallback) {
    if (error is! AuthException) return fallback;
    if (error.statusCode == '429') {
      return 'Terlalu banyak permintaan. Tunggu sebentar sebelum mencoba lagi.';
    }
    return switch (error.code) {
      'over_email_send_rate_limit' || 'over_request_rate_limit' =>
        'Tunggu satu menit sebelum meminta email baru.',
      'email_address_not_authorized' || 'unexpected_failure' =>
        'Layanan email belum tersedia. Coba lagi nanti atau hubungi pengelola.',
      'email_not_confirmed' =>
        'Verifikasi email terlebih dahulu. Periksa juga folder spam.',
      'weak_password' =>
        'Gunakan kata sandi yang lebih kuat dan minimal 8 karakter.',
      'otp_expired' => 'Kode sudah tidak berlaku. Minta kode baru.',
      'same_password' => 'Gunakan kata sandi yang berbeda dari sebelumnya.',
      _ => fallback,
    };
  }

  SupabaseClient get client => _client;

  User? get currentUser => _client.auth.currentUser;
  Stream<AuthState> get onAuthStateChange => _client.auth.onAuthStateChange;

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    String? redirectTo,
  }) async {
    await _client.auth.signUp(
      email: email.trim(),
      password: password,
      emailRedirectTo: redirectTo ?? _callback,
      data: {'name': name.trim()},
    );
  }

  Future<void> signIn({required String email, required String password}) async {
    await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> verifyEmailCode({
    required String email,
    required String code,
  }) async {
    await _client.auth.verifyOTP(
      email: email.trim(),
      token: code.trim(),
      type: OtpType.signup,
    );
  }

  Future<void> resetPasswordWithCode({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    await _client.auth.verifyOTP(
      email: email.trim(),
      token: code.trim(),
      type: OtpType.recovery,
    );
    await updatePassword(newPassword);
  }

  Future<void> resendVerification(String email) => _client.auth.resend(
    type: OtpType.signup,
    email: email.trim(),
    emailRedirectTo: _callback,
  );

  Future<void> requestPasswordReset(String email, {String? redirectTo}) =>
      _client.auth.resetPasswordForEmail(
        email.trim(),
        redirectTo: redirectTo ?? _callback,
      );

  Future<void> updatePassword(String password) =>
      _client.auth.updateUser(UserAttributes(password: password));

  Future<void> signOut() => _client.auth.signOut();
}
