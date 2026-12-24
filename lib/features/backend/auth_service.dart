import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  const AuthService(this._client);
  final SupabaseClient _client;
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
      emailRedirectTo: redirectTo,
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

  Future<void> resendVerification(String email) =>
      _client.auth.resend(type: OtpType.signup, email: email.trim());

  Future<void> requestPasswordReset(String email, {String? redirectTo}) =>
      _client.auth.resetPasswordForEmail(email.trim(), redirectTo: redirectTo);

  Future<void> updatePassword(String password) =>
      _client.auth.updateUser(UserAttributes(password: password));

  Future<void> signOut() => _client.auth.signOut();
}
