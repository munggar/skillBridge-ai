// ignore: deprecated_member_use -- Flutter 3.50 deprecates the umbrella import during staged Material UI migration.
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'skillbridge_route_names.dart';
import 'features/authentication/data/local_auth_repository.dart';
import 'features/backend/auth_service.dart';
import 'features/shared/design_tokens.dart';

/// Registration uses Supabase whenever an auth service is supplied.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key, this.authService});
  final AuthService? authService;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _auth = const LocalAuthRepository();
  String? _error;
  bool _submitting = false;
  bool _reveal = false;
  TextEditingController? _invalid;
  final _keys = List.generate(4, (_) => GlobalKey());
  late final _fields = [_name, _email, _password, _confirm];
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
    backgroundColor: const Color(0xFFF4F7FB),
    body: Column(
      children: [
        SizedBox(
          height: 56,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: SbSpacing.pageHorizontalOf(context),
            ),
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
            padding: SbSpacing.pagePadding(
              context,
              top: SbSpacing.lg,
              bottom: SbSpacing.xxl,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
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
                        fontSize: 32,
                        color: Color(0xFF102349),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Verifikasi email untuk menyimpan progresmu.',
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
                              'Data hanya berlaku untuk simulasi.',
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
                    if (_error != null && _invalid == null) ...[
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
                      child: const Text(
                        'Sudah punya akun? Masuk',
                        style: TextStyle(
                          fontFamily: 'SourceSans3',
                          color: Color(0xFF164ABA),
                          fontSize: 16,
                        ),
                      ),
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
              onPressed: _submitting
                  ? null
                  : () async {
                      final error = _auth.validateRegistration(
                        name: _name.text,
                        email: _email.text,
                        password: _password.text,
                        confirmation: _confirm.text,
                      );
                      setState(() {
                        _error = error;
                        _invalid = error == null
                            ? null
                            : _name.text.trim().isEmpty
                            ? _name
                            : !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                                  .hasMatch(_email.text.trim())
                            ? _email
                            : _password.text.length < 8
                            ? _password
                            : _confirm;
                        _submitting = error == null;
                      });
                      if (_invalid != null) {
                        final key = _keys[_fields.indexOf(_invalid!)];
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (mounted && key.currentContext != null) {
                            Scrollable.ensureVisible(
                              key.currentContext!,
                              alignment: .35,
                            );
                          }
                        });
                      }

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
                        } catch (e) {
                          if (!mounted) return;
                          setState(
                            () => _error = AuthService.errorMessage(
                              e,
                              'Pendaftaran tidak berhasil. Periksa koneksi atau coba masuk jika sudah punya akun.',
                            ),
                          );
                        } finally {
                          if (mounted) {
                            setState(() => _submitting = false);
                          }
                        }
                      }
                    },
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF4168C8),
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: _submitting
                    ? const Row(
                        key: ValueKey('creating-account'),
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 17,
                            height: 17,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: 10),
                          Text('Membuat akun…'),
                        ],
                      )
                    : const Text(
                        'Daftar & lanjut',
                        key: ValueKey('signup-ready'),
                        style: TextStyle(
                          fontFamily: 'SourceSans3',
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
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
          key: _keys[_fields.indexOf(controller)],
          enabled: !_submitting,
          obscureText: obscureText && !_reveal,
          enableSuggestions: !obscureText,
          autocorrect: !obscureText,
          textInputAction: controller == _confirm
              ? TextInputAction.done
              : TextInputAction.next,
          onChanged: (_) {
            if (_invalid == controller || _invalid == null && _error != null) {
              setState(() {
                _invalid = null;
                _error = null;
              });
            }
          },
          keyboardType: keyboardType,
          style: const TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 15, fontWeight: FontWeight.w700),
          decoration: InputDecoration(
            errorText: _invalid == controller ? _error : null,
            errorMaxLines: 3,
            hintText: controller == _email
                ? 'nama@kampus.ac.id'
                : controller == _password
                ? 'Minimal 8 karakter'
                : controller == _confirm
                ? 'Ulangi kata sandi'
                : null,
            suffixIcon: controller == _password
                ? IconButton(
                    tooltip: _reveal
                        ? 'Sembunyikan kata sandi'
                        : 'Lihat kata sandi',
                    onPressed: () => setState(() => _reveal = !_reveal),
                    icon: Icon(
                      _reveal ? Icons.visibility_off : Icons.visibility,
                    ),
                  )
                : null,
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
