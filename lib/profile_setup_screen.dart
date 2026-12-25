import 'skillbridge_route_names.dart';

// ignore: deprecated_member_use -- Flutter 3.50 deprecates the umbrella import during staged Material UI migration.
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'initial_evidence_review_screen.dart';
import 'sign_up_screen.dart';
import 'features/backend/backend_services.dart';
import 'features/shared/design_tokens.dart';

/// Profile Setup (Figma 3:115), keeping the original content while allowing
/// text to wrap and the form to grow with the user's accessibility settings.
class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({
    super.key,
    this.profileService,
    this.evidenceReviewPage,
  });
  final ProfileService? profileService;
  final Widget? evidenceReviewPage;

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  static const paper = Color(0xFFF5F8FE);
  static const ink = Color(0xFF102349);
  static const muted = Color(0xFF405576);
  static const teal = Color(0xFF164ABA);
  static const indigo = Color(0xFF123887);
  static const paleIndigo = Color(0xFFE7F0FF);
  static const paleGreen = Color(0xFFE7F0FF);
  static const line = Color(0xFFD1DEEF);

  final _nameController = TextEditingController(text: 'Nadia Putri');
  final _institutionController = TextEditingController();
  final _programController = TextEditingController();
  final _statusController = TextEditingController();
  final _otherCareerController = TextEditingController();
  final _scrollController = ScrollController();
  String _segment = 'Mahasiswa';
  String _domain = 'Teknologi';
  bool _saving = false;
  bool _restoreFailed = false;
  bool _restoring = false;
  String? _saveError;

  Map<String, dynamic> _privacy = {};
  @override
  void initState() {
    super.initState();
    if (widget.profileService != null) {
      _nameController.clear();
      _restore();
    }
  }

  Future<void> _restore() async {
    setState(() {
      _restoring = true;
      _restoreFailed = false;
      _saveError = null;
    });
    try {
      final row = await widget.profileService!.getMine();
      if (!mounted) return;
      _nameController.text = row['display_name'] ?? '';
      _privacy = Map<String, dynamic>.from(row['privacy'] ?? {});
      _institutionController.text = _privacy['institution'] ?? '';
      _programController.text = _privacy['program'] ?? '';
      _statusController.text = _privacy['status'] ?? '';
      _segment = _privacy['segment'] ?? _segment;
      _domain = _privacy['domain'] ?? _domain;
      if (row['headline'] != _domain) {
        _otherCareerController.text = row['headline'] ?? '';
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _restoreFailed = true;
          _restoring = false;
          _saveError =
              'Profil belum bisa dimuat. Periksa koneksi lalu coba lagi.';
        });
      }
      return;
    }
    if (mounted) setState(() => _restoring = false);
  }

  static const _domainSkills = <String, List<String>>{
    'Teknologi': [
      'Pengembangan frontend',
      'Backend & integrasi API',
      'Analisis data',
      'Keamanan aplikasi',
    ],
    'Pendidikan': [
      'Perencanaan pembelajaran',
      'Desain instruksional',
      'Asesmen & evaluasi',
      'Teknologi pembelajaran',
    ],
    'Kesehatan': [
      'Pelayanan pasien',
      'Dokumentasi klinis',
      'Keselamatan pasien',
      'Edukasi kesehatan',
    ],
    'Bisnis': [
      'Riset pasar & pelanggan',
      'Strategi pemasaran',
      'Penjualan & layanan',
      'Analisis operasional',
    ],
    'Desain': [
      'Desain grafis',
      'UI/UX & riset pengguna',
      'Branding & identitas visual',
      'Komunikasi visual',
    ],
  };

  static const _domains = [
    'Teknologi',
    'Pendidikan',
    'Kesehatan',
    'Bisnis',
    'Desain',
    'Lainnya',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _institutionController.dispose();
    _programController.dispose();
    _statusController.dispose();
    _otherCareerController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  TextStyle _ui(
    double size, {
    Color color = ink,
    FontWeight weight = FontWeight.w500,
  }) => TextStyle(
    fontFamily: 'SourceSans3',
    fontSize: size,
    height: 1.3,
    fontWeight: weight,
    color: color,
  );

  TextStyle _body(double size, {Color color = muted}) => TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontSize: size,
    height: 1.4,
    color: color,
  );

  @override
  Widget build(BuildContext context) {
    final margin = SbSpacing.pageHorizontalOf(context);
    return Scaffold(
      backgroundColor: paper,
      resizeToAvoidBottomInset: true,
      body: Column(
        children: [
          _Header(onBack: _goBack),
          Expanded(
            child: GestureDetector(
              onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
              child: SingleChildScrollView(
                controller: _scrollController,
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.fromLTRB(margin, 16, margin, 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          '03 / PROFIL AWAL',
                          style: _ui(14, color: teal, weight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Lengkapi profilmu.',
                          style: _body(39, color: ink),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Informasi kampus dan pengalaman kerja bersifat opsional.',
                          style: _body(16),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          widget.profileService == null
                              ? 'Gulir untuk melengkapi bidang karier dan bukti awal.'
                              : 'Isi nama dan pilih bidang. Kamu bisa mengubahnya nanti.',
                          style: _body(14),
                        ),
                        const SizedBox(height: 16),
                        if (_restoring) const LinearProgressIndicator(),
                        if (_restoreFailed)
                          Text(_saveError!, style: _ui(15, color: Colors.red)),
                        _card(
                          title: 'STATUS SAAT INI · PILIH SATU',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Pilih latar belakang yang paling sesuai. Pengalaman kerja dapat ditambahkan sebagai konteks opsional.',
                                style: _body(16),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'STATUS PENDIDIKAN / PEKERJAAN',
                                style: _ui(
                                  14,
                                  color: indigo,
                                  weight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  _choice(
                                    'Mahasiswa tingkat akhir',
                                    'Mahasiswa',
                                  ),
                                  _choice('Lulusan baru', 'Lulusan baru'),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        _field(
                          label: 'Nama lengkap',
                          controller: _nameController,
                        ),
                        const SizedBox(height: 12),
                        _field(
                          label:
                              'Institusi pendidikan / tempat kerja (opsional)',
                          placeholder: 'Nama kampus / organisasi',
                          controller: _institutionController,
                        ),
                        const SizedBox(height: 12),
                        _field(
                          label: 'Program studi / bidang utama',
                          placeholder: 'Contoh: Pendidikan, Bisnis, Desain',
                          controller: _programController,
                        ),
                        const SizedBox(height: 12),
                        _field(
                          label: 'Status saat ini',
                          placeholder:
                              'Pilih atau ketik status pendidikan / pekerjaan',
                          controller: _statusController,
                        ),
                        const SizedBox(height: 12),
                        _card(
                          title: 'PENGALAMAN KERJA · OPSIONAL',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Sudah bekerja atau beralih bidang? Pilih konteks tambahan. Data kampus tidak wajib.',
                                style: _body(16),
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  _choice('Alih karier', 'Alih karier'),
                                  _choice('Sudah bekerja', 'Profesional'),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        _card(
                          title: 'BIDANG KARIER · PILIH SATU',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: _domains
                                    .map((domain) => _domainChoice(domain))
                                    .toList(),
                              ),
                              if (_domain == 'Lainnya') ...[
                                const SizedBox(height: 12),
                                _field(
                                  label: 'BIDANG KARIER KAMU',
                                  placeholder:
                                      'Contoh: Agribisnis, Hukum, Seni Musik…',
                                  controller: _otherCareerController,
                                ),
                              ],
                              const SizedBox(height: 10),
                              Text(
                                _domain == 'Lainnya'
                                    ? 'Isi bidang kariermu pada kolom manual di atas. Setelah bidang dikirim, keahlian relevan akan dipetakan otomatis dan dapat kamu tinjau.'
                                    : 'Pilih satu bidang. Keahlian terkait akan dipetakan berdasarkan pilihanmu.',
                                style: _body(14),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        _card(
                          title: 'BIDANG KEAHLIAN · OTOMATIS',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Keahlian mengikuti bidang karier yang kamu pilih. Tidak perlu memilih satu per satu.',
                                style: _body(16),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  border: Border.all(color: line),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'KEAHLIAN YANG DISARANKAN',
                                      style: _ui(
                                        14,
                                        color: indigo,
                                        weight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      _domain == 'Lainnya'
                                          ? (_otherCareerController.text
                                                    .trim()
                                                    .isEmpty
                                                ? 'Bidang karier kamu'
                                                : _otherCareerController.text
                                                      .trim())
                                          : _domain,
                                      style: _body(16, color: ink),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      (_domainSkills[_domain] ??
                                              [
                                                'Pemetaan keahlian akan ditinjau setelah bidang dikirim.',
                                              ])
                                          .map((skill) => '• $skill')
                                          .join('\n'),
                                      style: _body(16),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        _card(
                          title: 'BUKTI AWAL',
                          color: paleGreen,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                '2 artefak contoh dipilih · belum diverifikasi. Tinjau sebelum lanjut.',
                                style: _ui(16, color: muted),
                              ),
                              const SizedBox(height: 12),
                              if (widget.profileService == null)
                                OutlinedButton(
                                  onPressed: _reviewEvidence,
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size.fromHeight(48),
                                    backgroundColor: paleIndigo,
                                    foregroundColor: indigo,
                                    side: BorderSide.none,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: Text(
                                    'Tinjau bukti awal',
                                    style: _ui(16, color: indigo),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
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
                onPressed: _saving || _restoring
                    ? null
                    : _restoreFailed
                    ? _restore
                    : _continue,
                style: FilledButton.styleFrom(
                  backgroundColor: teal,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 28),
                        child: Text(
                          _restoreFailed
                              ? 'Coba lagi'
                              : _restoring
                              ? 'Memuat profil…'
                              : _saving
                              ? 'Menyimpan profil…'
                              : widget.profileService != null
                              ? 'Simpan dan pilih tujuan'
                              : 'Lanjut ke bukti awal',
                          textAlign: TextAlign.center,
                          style: _ui(16, color: Colors.white),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        child: SvgPicture.asset(
                          'assets/figma/next_icon.svg',
                          width: 20,
                          height: 20,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _goBack() {
    if (widget.profileService != null) {
      Navigator.pushReplacementNamed(context, SkillBridgeRouteNames.home);
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const SignUpScreen()),
    );
  }

  Future<void> _continue() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (_saving || _restoreFailed || _restoring) return;
    if (_nameController.text.trim().isEmpty) {
      setState(() => _saveError = 'Nama lengkap wajib diisi.');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama lengkap wajib diisi.')),
      );
      return;
    }
    if (widget.profileService != null) {
      setState(() {
        _saving = true;
        _saveError = null;
      });
      try {
        await widget.profileService!.updateMine({
          'display_name': _nameController.text.trim(),
          'headline': _otherCareerController.text.trim().isNotEmpty
              ? _otherCareerController.text.trim()
              : _domain,
          'privacy': {
            ..._privacy,
            'domain': _domain,
            'segment': _segment,
            'institution': _institutionController.text.trim(),
            'program': _programController.text.trim(),
            'status': _statusController.text.trim(),
          },
        });
      } catch (_) {
        if (mounted) {
          setState(() {
            _saving = false;
            _saveError =
                'Profil belum tersimpan. Periksa koneksi lalu coba lagi.';
          });
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(_saveError!)));
        }
        return;
      }
      if (!mounted) return;
      setState(() => _saving = false);
      Navigator.pushNamed(context, SkillBridgeRouteNames.careerGoal);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            widget.evidenceReviewPage ?? const InitialEvidenceReviewScreen(),
      ),
    );
  }

  void _reviewEvidence() => _continue();

  Widget _card({
    required String title,
    required Widget child,
    Color color = Colors.white,
  }) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: color,
      border: Border.all(color: color == paleGreen ? Colors.transparent : line),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: _ui(14, color: indigo, weight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        child,
      ],
    ),
  );

  Widget _choice(String label, String value) => Semantics(
    button: true,
    selected: _segment == value,
    label: label,
    child: ChoiceChip(
      label: Text(
        label,
        style: _ui(14, color: _segment == value ? Colors.white : indigo),
      ),
      selected: _segment == value,
      showCheckmark: false,
      selectedColor: teal,
      backgroundColor: paleIndigo,
      side: BorderSide(color: _segment == value ? teal : line),
      onSelected: (_) => setState(() => _segment = value),
    ),
  );

  Widget _domainChoice(String domain) => Semantics(
    button: true,
    selected: _domain == domain,
    label: domain,
    child: ChoiceChip(
      label: Text(
        domain,
        style: _ui(14, color: _domain == domain ? Colors.white : indigo),
      ),
      selected: _domain == domain,
      showCheckmark: false,
      selectedColor: teal,
      backgroundColor: paleIndigo,
      side: BorderSide(color: _domain == domain ? teal : line),
      onSelected: (_) => setState(() => _domain = domain),
    ),
  );

  Widget _field({
    required String label,
    required TextEditingController controller,
    String? placeholder,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: _ui(16)),
      const SizedBox(height: 6),
      TextField(
        controller: controller,
        onChanged: (_) => setState(() {}),
        textInputAction: TextInputAction.next,
        style: _body(16, color: ink),
        cursorColor: teal,
        decoration: InputDecoration(
          hintText: placeholder,
          hintStyle: _body(16),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 14,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: line),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: line),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: teal, width: 1.5),
          ),
        ),
      ),
    ],
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.onBack});
  final VoidCallback onBack;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 56,
    child: Padding(
      padding: EdgeInsets.symmetric(
        horizontal: SbSpacing.pageHorizontalOf(context),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            height: 44,
            child: IconButton(
              tooltip: 'Kembali',
              onPressed: onBack,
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
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Profil awal',
              style: TextStyle(
                fontFamily: 'SourceSans3',
                fontSize: 16,
                color: Color(0xFF102349),
              ),
            ),
          ),
          const Flexible(
            child: Text(
              'SKILLBRIDGE AI',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontFamily: 'SourceSans3',
                fontSize: 12,
                letterSpacing: .65,
                color: Color(0xFF164ABA),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
