class LocalAuthRepository {
  const LocalAuthRepository();

  static const demoEmail = 'nadia.putri@example.com';
  static const demoPassword = 'skillbridge';
  static const demoCode = '482915';

  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    if (!_validEmail(email)) return 'Masukkan alamat email yang valid.';
    if (password.isEmpty) return 'Kata sandi wajib diisi.';
    if (email.trim().toLowerCase() != demoEmail || password != demoPassword) {
      return 'Email atau kata sandi demo tidak cocok.';
    }
    return null;
  }

  String? validateRegistration({
    required String name,
    required String email,
    required String password,
    required String confirmation,
  }) {
    if (name.trim().isEmpty) return 'Nama lengkap wajib diisi.';
    if (!_validEmail(email)) return 'Masukkan alamat email yang valid.';
    if (password.length < 8) return 'Kata sandi minimal delapan karakter.';
    if (password != confirmation) return 'Konfirmasi kata sandi belum sama.';
    return null;
  }

  bool verifyEmailCode(String code) => code.trim() == demoCode;

  bool _validEmail(String value) =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value.trim());
}
