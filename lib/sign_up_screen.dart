// ignore: deprecated_member_use -- Flutter 3.50 deprecates the umbrella import during staged Material UI migration.
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'skillbridge_route_names.dart';
import 'features/authentication/data/local_auth_repository.dart';
import 'features/backend/auth_service.dart';

/// Local demo sign-up screen. Submission advances through the prototype only.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key, this.authService});
  final AuthService? authService;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _auth = const LocalAuthRepository();
  String? _error;
  final _name = TextEditingController(text: 'Nadia Putri');
  final _email = TextEditingController(text: 'nadia.putri@example.com');
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.authService != null) {
      _name.clear();
      _email.clear();
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF5F8FE),
    body: Column(
      children: [
        SizedBox(
          height: 56,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                IconButton(
                  onPressed: () {
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    } else {
                      Navigator.of(
                        context,
                      ).pushReplacementNamed(SkillBridgeRouteNames.onboarding);
                    }
                  },
                  tooltip: 'Kembali',
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFFFFFFFF),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: SvgPicture.asset(
                    'assets/figma/back_icon.svg',
                    width: 20,
                    height: 20,
                  ),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Akun',
                    style: TextStyle(
                      fontFamily: 'SourceSans3',
                      fontSize: 16,
                      color: Color(0xFF102349),
                    ),
                  ),
                ),
                const Text(
                  'SKILLBRIDGE AI',
                  style: TextStyle(
                    fontFamily: 'SourceSans3',
                    fontSize: 12,
                    letterSpacing: .65,
                    color: Color(0xFF164ABA),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      '02 / AKUN',
                      style: TextStyle(
                        fontFamily: 'SourceSans3',
                        fontSize: 14,
                        color: Color(0xFF164ABA),
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Buat akun.',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 39,
                        color: Color(0xFF102349),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Simpan peta kariermu dan lanjutkan dari langkah terakhir.',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 16,
                        height: 1.4,
                        color: Color(0xFF405576),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _field('Nama lengkap', _name),
                    _field(
                      'Email',
                      _email,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    _field('Kata sandi', _password, obscureText: true),
                    _field(
                      'Konfirmasi kata sandi',
                      _confirm,
                      obscureText: true,
                    ),
                    const SizedBox(height: 12),
                    if (widget.authService == null)
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE7F0FF),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'MODE DEMO',
                              style: TextStyle(
                                fontFamily: 'SourceSans3',
                                fontSize: 14,
                                color: Color(0xFF123887),
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Contoh ini hanya untuk simulasi. Pastikan nama, email, dan kata sandi sudah sesuai.',
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 16,
                                height: 1.4,
                                color: Color(0xFF405576),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 14),
                    if (_error != null) ...[
                      Text(
                        _error!,
                        style: const TextStyle(color: Color(0xFF9C3838)),
                      ),
                      const SizedBox(height: 8),
                    ],
                    TextButton(
                      onPressed: () =>
                          Navigator.of(context)
                              .pushNamed(SkillBridgeRouteNames.login),
                      child: const Text('Sudah punya akun? Masuk'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: () async {
                final error = _auth.validateRegistration(
                  name: _name.text,
                  email: _email.text,
                  password: _password.text,
                  confirmation: _confirm.text,
                );
                setState(() => _error = error);
                if (error == null) {
                  try {
                    if (widget.authService != null) {
                      await widget.authService!.signUp(
                        name: _name.text,
                        email: _email.text,
                        password: _password.text,
                      );
                    }
                    if (!context.mounted) return;
                    Navigator.of(context).pushNamed(
                      SkillBridgeRouteNames.emailVerification,
                      arguments: _email.text.trim(),
                    );
                  } catch (_) {
                    setState(
                      () => _error = 'Pendaftaran tidak berhasil. Periksa koneksi atau email yang sudah terdaftar.',
                    );
                  }
                }
              },
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF164ABA),
              ),
              child: const Text(
                'Daftar & lanjut',
                style: TextStyle(fontFamily: 'SourceSans3', fontSize: 16),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _field(
    String label,
    TextEditingController controller, {
    bool obscureText = false,
    TextInputType? keyboardType,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'SourceSans3',
            fontSize: 16,
            color: Color(0xFF102349),
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          style: const TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 16),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ],
    ),
  );
}
