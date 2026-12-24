import '../domain/opportunity.dart';
import '../domain/opportunity_repository.dart';

class LocalOpportunityRepository implements OpportunityRepository {
  static final _checkedAt = DateTime(2026, 12, 12);
  static final _deadline = DateTime(2026, 12, 31);

  final Set<String> _saved = <String>{};

  static final List<Opportunity> samples = [
    Opportunity(
      id: 'jadiin-frontend-intern',
      title: 'Frontend Engineer — Internship',
      company: 'PT Jalur Digital Indonesia · Jadi-In',
      type: OpportunityType.internship,
      location: 'Remote',
      categories: const {'Teknologi', 'Frontend', 'Engineering'},
      summary: 'Junior/Middle · Magang · Batas 31 Des 2026',
      description: 'Snapshot listing pada frame Figma; verifikasi ulang status dan syarat di sumber resmi sebelum digunakan.',
      responsibilities: const [
        'Membangun dan meninjau antarmuka web responsif.',
        'Berkolaborasi dengan tim produk dan engineering.',
        'Mendokumentasikan keputusan implementasi dan pengujian.',
      ],
      requirements: const [
        SkillRequirement(
          name: 'HTML, CSS, JavaScript',
          importance: 'Inti',
          description: 'Dasar antarmuka web dan manipulasi data.',
        ),
        SkillRequirement(
          name: 'UI responsif',
          importance: 'Inti',
          description: 'Kemampuan merancang layout untuk berbagai viewport.',
        ),
        SkillRequirement(
          name: 'Integrasi API',
          importance: 'Inti',
          description: 'Membaca respons layanan dan menangani state jaringan.',
        ),
        SkillRequirement(
          name: 'Komunikasi tertulis',
          importance: 'Pendukung',
          description: 'Menyampaikan keputusan dan batasan hasil kerja.',
        ),
      ],
      qualifications: const [
        'Minat belajar pengembangan frontend.',
        'Bersedia menunjukkan portofolio dan menjelaskan kontribusi.',
        'Periksa kembali persyaratan terbaru di laman sumber.',
      ],
      deadline: _deadline,
      applicationMethod:
          'Laman karier Jadi-In (belum terhubung dari aplikasi).',
      sourceKind: OpportunitySourceKind.figmaSnapshot,
      sourceLabel: 'Snapshot desain Figma · perlu verifikasi ulang',
      checkedAt: _checkedAt,
      sourceUrl: 'https://jadiin.co.id/karir.html',
    ),
    Opportunity(
      id: 'sample-ux-research',
      title: 'UX Research Assistant · Contoh',
      company: 'Contoh Studio · Data latihan',
      type: OpportunityType.internship,
      location: 'Hybrid',
      categories: const {'Desain', 'UX Research'},
      summary: 'Contoh lokal · tidak dipublikasikan sebagai lowongan aktif',
      description: 'Contoh sintetis untuk menguji pencarian dan Skill Match. Bukan listing perusahaan atau lowongan aktif.',
      responsibilities: const [
        'Meringkas temuan usability pada skenario latihan.',
        'Membuat catatan riset dan rekomendasi desain.',
      ],
      requirements: const [
        SkillRequirement(
          name: 'Riset pengguna',
          importance: 'Inti',
          description: 'Mencatat temuan dari sesi latihan.',
        ),
        SkillRequirement(
          name: 'Komunikasi tertulis',
          importance: 'Pendukung',
          description: 'Merangkum temuan secara terstruktur.',
        ),
      ],
      qualifications: const ['Contoh portofolio riset (opsional).'],
      deadline: null,
      applicationMethod: 'Tidak tersedia; data hanya untuk latihan UI.',
      sourceKind: OpportunitySourceKind.sampleTemplate,
      sourceLabel: 'Contoh sintetis lokal · bukan lowongan aktif',
      checkedAt: _checkedAt,
    ),
    Opportunity(
      id: 'sample-digital-marketing',
      title: 'Digital Marketing Associate · Contoh',
      company: 'Contoh Karya · Data latihan',
      type: OpportunityType.fullTime,
      location: 'On-site',
      categories: const {'Bisnis', 'Marketing'},
      summary: 'Contoh lokal · tidak dipublikasikan sebagai lowongan aktif',
      description: 'Contoh sintetis untuk menguji pencarian berdasarkan skill dan kategori. Bukan lowongan nyata.',
      responsibilities: const [
        'Menyusun rencana campaign untuk skenario latihan.',
        'Membaca metrik pada dataset contoh.',
      ],
      requirements: const [
        SkillRequirement(
          name: 'Analisis kampanye',
          importance: 'Inti',
          description: 'Menafsirkan metrik campaign contoh.',
        ),
        SkillRequirement(
          name: 'Komunikasi tertulis',
          importance: 'Pendukung',
          description: 'Menulis ringkasan hasil.',
        ),
      ],
      qualifications: const [
        'Pengalaman campaign tidak diwajibkan untuk data latihan.',
      ],
      deadline: null,
      applicationMethod: 'Tidak tersedia; data hanya untuk latihan UI.',
      sourceKind: OpportunitySourceKind.sampleTemplate,
      sourceLabel: 'Contoh sintetis lokal · bukan lowongan aktif',
      checkedAt: _checkedAt,
    ),
  ];

  @override
  Future<List<Opportunity>> search(OpportunityQuery query) async {
    final needle = query.text.trim().toLowerCase();
    return samples
        .where((opportunity) {
          if (query.type != null && opportunity.type != query.type) {
            return false;
          }
          if (query.location != null &&
              query.location != 'Semua lokasi' &&
              opportunity.location != query.location) {
            return false;
          }
          if (query.category != null &&
              query.category != 'Semua kategori' &&
              !opportunity.categories.contains(query.category)) {
            return false;
          }
          if (query.savedOnly && !_saved.contains(opportunity.id)) return false;
          if (needle.isEmpty) return true;
          final values = <String>[
            opportunity.title,
            opportunity.company,
            ...opportunity.categories,
            ...opportunity.requirements.map((item) => item.name),
          ];
          return values.any((value) => value.toLowerCase().contains(needle));
        })
        .toList(growable: false);
  }

  @override
  Future<Opportunity?> getById(String id) async {
    for (final item in samples) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Future<Set<String>> savedOpportunityIds() async => Set.unmodifiable(_saved);

  @override
  Future<void> setSaved(String opportunityId, bool saved) async {
    if (await getById(opportunityId) == null) {
      throw ArgumentError.value(opportunityId, 'opportunityId', 'Unknown id');
    }
    if (saved) {
      _saved.add(opportunityId);
    } else {
      _saved.remove(opportunityId);
    }
  }
}
