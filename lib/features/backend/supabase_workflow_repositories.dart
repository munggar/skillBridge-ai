import 'package:supabase_flutter/supabase_flutter.dart';

import '../applications/domain/application.dart';
import '../applications/domain/application_repository.dart';
import '../approvals/domain/approval.dart';
import '../approvals/domain/approval_repository.dart';
import '../missions/domain/mission.dart';
import '../missions/domain/mission_repository.dart';
import '../opportunities/domain/opportunity.dart';
import '../opportunities/domain/opportunity_repository.dart';
import '../opportunities/domain/skill_evidence_repository.dart';

class SupabaseOpportunityRepository implements OpportunityRepository {
  const SupabaseOpportunityRepository(this.client);
  final SupabaseClient client;

  @override
  Future<List<Opportunity>> search(OpportunityQuery query) async {
    var request = client
        .from('opportunities')
        .select()
        .eq('status', 'published');
    if (query.text.trim().isNotEmpty) {
      final text = query.text.trim().replaceAll(RegExp(r'[,()%*]'), ' ');
      request = request.or(
        'title.ilike.%$text%,company.ilike.%$text%,location.ilike.%$text%',
      );
    }
    if (query.location case final location?) {
      request = request.ilike('location', '%$location%');
    }
    final rows = <Map<String, dynamic>>[];
    for (int start = 0; ; start += 100) {
      final page = await request
          .order('published_at', ascending: false)
          .order('id')
          .range(start, start + 99);
      rows.addAll(page);
      if (page.length < 100) break;
    }

    final saved = query.savedOnly
        ? await savedOpportunityIds()
        : const <String>{};
    final items = rows.map((row) => _opportunity(row)).where((item) {
      if (query.type != null && item.type != query.type) return false;
      if (query.category != null &&
          !item.categories.any(
            (value) => value.toLowerCase() == query.category!.toLowerCase(),
          )) {
        return false;
      }
      return !query.savedOnly || saved.contains(item.id);
    }).toList();

    final goals = await client
        .from('career_goals')
        .select('title')
        .eq('is_active', true);
    final skills = await client.from('user_skills').select('skill_name');
    final names = skills
        .map((s) => s['skill_name'].toString().toLowerCase())
        .toSet();
    int score(Opportunity job) =>
        job.requirements
            .where((r) => names.contains(r.name.toLowerCase()))
            .length +
        (goals.any(
              (g) => job.title.toLowerCase().contains(
                g['title'].toString().toLowerCase(),
              ),
            )
            ? 2
            : 0);
    items.sort((a, b) => score(b).compareTo(score(a)));

    final byId = {for (final row in rows) row['id']: row};
    return List<Opportunity>.unmodifiable(
      items.map((job) {
        final missing = job.requirements
            .where((r) => !names.contains(r.name.toLowerCase()))
            .map((r) => r.name);
        final aligned = goals.any(
          (g) => job.title.toLowerCase().contains(
            g['title'].toString().toLowerCase(),
          ),
        );
        final reason = [
          if (aligned) 'Sesuai tujuan karier',
          if (job.requirements.isNotEmpty)
            '${job.requirements.length - missing.length} dari ${job.requirements.length} keterampilan cocok',
          if (missing.isNotEmpty) 'Belum tercatat · ${missing.join(", ")}',
        ].join(' · ');
        return _opportunity(byId[job.id]!, reason: reason);
      }),
    );
  }

  @override
  Future<Opportunity?> getById(String id) async {
    final row = await client
        .from('opportunities')
        .select()
        .eq('id', id)
        .eq('status', 'published')
        .maybeSingle();
    return row == null ? null : _opportunity(row);
  }

  @override
  Future<Set<String>> savedOpportunityIds() async {
    final rows = await client
        .from('saved_opportunities')
        .select('opportunity_id');
    return rows.map((row) => row['opportunity_id'] as String).toSet();
  }

  @override
  Future<void> setSaved(String opportunityId, bool saved) async {
    final userId = client.auth.currentUser!.id;
    if (saved) {
      await client.from('saved_opportunities').upsert({
        'user_id': userId,
        'opportunity_id': opportunityId,
      });
    } else {
      await client
          .from('saved_opportunities')
          .delete()
          .eq('user_id', userId)
          .eq('opportunity_id', opportunityId);
    }
  }

  static Opportunity _opportunity(
    Map<String, dynamic> row, {
    String reason = '',
  }) {
    final requirements = (row['requirements'] as List? ?? const [])
        .map((item) => item is Map ? item : {'name': item.toString()})
        .map(
          (item) => SkillRequirement(
            name: '${item['name'] ?? item['skill_name'] ?? 'Skill'}',
            importance: '${item['importance'] ?? 'Inti'}',
            description: '${item['description'] ?? ''}',
          ),
        )
        .toList();
    final published =
        DateTime.tryParse('${row['published_at'] ?? ''}') ?? DateTime.now();
    final deadline = DateTime.tryParse('${row['expires_at'] ?? ''}');
    final type = switch ('${row['employment_type']}'.toLowerCase()) {
      'internship' || 'intern' || 'magang' => OpportunityType.internship,
      'contract' ||
      'kontrak' ||
      'project' ||
      'proyek' => OpportunityType.contract,
      _ => OpportunityType.fullTime,
    };
    return Opportunity(
      id: '${row['id']}',
      title: '${row['title']}',
      company: '${row['company']}',
      type: type,
      location: '${row['location'] ?? 'Tidak disebutkan'}',
      categories: requirements.map((item) => item.name).toSet(),
      summary:
          '${row['source_name']} · dipublikasikan ${published.toLocal().toString().split(' ').first}${reason.isEmpty ? '' : '\n$reason'}',
      description: '${row['description'] ?? ''}',
      responsibilities: const [],
      requirements: requirements,
      qualifications: const [],
      deadline: deadline,
      applicationMethod: '${row['source_url'] ?? 'Ikuti tautan sumber resmi'}',
      sourceKind: OpportunitySourceKind.externalProvider,
      sourceLabel: '${row['source_name']}',
      checkedAt: published,
      sourceUrl: row['source_url'] as String?,
    );
  }
}

class SupabaseSkillEvidenceRepository implements SkillEvidenceRepository {
  const SupabaseSkillEvidenceRepository(this.client);
  final SupabaseClient client;

  @override
  Future<List<SkillEvidence>> listForCurrentProfile() async {
    final rows = await client
        .from('user_skills')
        .select('skill_name,evidence')
        .order('skill_name');
    final results = <SkillEvidence>[];
    for (final row in rows) {
      final evidence = (row['evidence'] as List? ?? const [])
          .whereType<Map>()
          .toList();
      for (var index = 0; index < evidence.length; index++) {
        final item = evidence[index];
        results.add(
          SkillEvidence(
            id: '${row['skill_name']}-$index',
            skillName: '${row['skill_name']}',
            artifactTitle:
                '${item['title'] ?? item['artifact_title'] ?? 'Bukti keterampilan'}',
            dateLabel: '${item['date'] ?? 'Tanggal tidak dicantumkan'}',
            summary: '${item['summary'] ?? item['description'] ?? ''}',
            strength: item['strength'] == 'related'
                ? SkillEvidenceStrength.related
                : SkillEvidenceStrength.direct,
            isSample: false,
          ),
        );
      }
    }
    return List.unmodifiable(results);
  }
}

class SupabaseApplicationRepository implements ApplicationRepository {
  const SupabaseApplicationRepository(this.client);
  final SupabaseClient client;
  String get _userId => client.auth.currentUser!.id;

  @override
  Future<List<ApplicationRecord>> list() async {
    final rows = await client
        .from('applications')
        .select('*,application_events(*)')
        .order('updated_at', ascending: false);
    return rows.map(_application).toList(growable: false);
  }

  @override
  Future<ApplicationRecord?> getById(String id) async {
    final row = await client
        .from('applications')
        .select('*,application_events(*)')
        .eq('id', id)
        .maybeSingle();
    return row == null ? null : _application(row);
  }

  @override
  Future<ApplicationRecord?> forOpportunity(String opportunityId) async {
    final row = await client
        .from('applications')
        .select('*,application_events(*)')
        .eq('opportunity_id', opportunityId)
        .order('updated_at', ascending: false)
        .limit(1)
        .maybeSingle();
    return row == null ? null : _application(row);
  }

  @override
  Future<ApplicationRecord> saveDraft(ApplicationDraftInput input) async {
    final errors = input.validate();
    if (errors.isNotEmpty) throw FormatException(errors.join('\n'));
    final key = 'flutter-$_userId-${input.opportunityId}';
    final existing = await client
        .from('applications')
        .select('resume_path,metadata')
        .eq('user_id', _userId)
        .eq('idempotency_key', key)
        .maybeSingle();
    final metadata =
        Map<String, dynamic>.from(
          existing?['metadata'] as Map? ?? const {},
        )..addAll({
          'full_name': input.fullName.trim(),
          'email': input.email.trim(),
          'cv_label': input.cvLabel,
          'supporting_documents': input.supportingDocumentLabels,
          if (input.newAttachmentPaths.isNotEmpty)
            'supporting_document_paths': [
              ...?existing?['metadata']?['supporting_document_paths'] as List?,
              ...input.newAttachmentPaths,
            ],
        });
    final row = await client
        .from('applications')
        .upsert({
          'user_id': _userId,
          'opportunity_id': input.opportunityId,
          'cover_letter': input.coverLetter.trim(),
          'metadata': metadata,
          if (input.resumePath != null)
            'resume_path': input.resumePath
          else if (existing?['resume_path'] != null)
            'resume_path': existing!['resume_path'],
          'idempotency_key': key,
        }, onConflict: 'user_id,idempotency_key')
        .select('*,application_events(*)')
        .single();
    return _application(row);
  }

  @override
  Future<ApplicationRecord> markReady(String id) async {
    final current = await getById(id);
    if (current == null) {
      throw ArgumentError.value(id, 'id', 'Application not found');
    }
    final row = await client
        .from('applications')
        .select('resume_path')
        .eq('id', id)
        .single();
    if (row['resume_path'] == null) {
      throw const FormatException(
        'Unggah CV ke penyimpanan privat sebelum menandai lamaran siap.',
      );
    }
    final response = await client.functions.invoke(
      'application-status',
      body: {
        'application_id': id,
        'status': 'ready_to_submit',
        'note': current.cvLabel == null
            ? 'Status diperbarui oleh pengguna.'
            : 'Draf diperiksa oleh pengguna.',
      },
    );
    if (response.status >= 400) {
      throw const FormatException('Lamaran belum dapat ditandai siap.');
    }
    return (await getById(id))!;
  }

  @override
  Future<ApplicationRecord> recordExternalStatus({
    required String id,
    required ApplicationStatus status,
    required String evidenceReference,
    required String note,
  }) async {
    if (evidenceReference.trim().isEmpty) {
      throw const FormatException('Referensi bukti eksternal wajib diisi.');
    }
    if (!status.requiresExternalEvidence) {
      throw const FormatException(
        'Status ini tidak memerlukan bukti eksternal.',
      );
    }
    final response = await client.functions.invoke(
      'application-status',
      body: {
        'application_id': id,
        'status': _statusToDb(status),
        'evidence_reference': evidenceReference.trim(),
        'note': note,
      },
    );
    if (response.status >= 400) {
      throw const FormatException('Status eksternal belum dapat disimpan.');
    }
    return (await getById(id))!;
  }

  ApplicationRecord _application(Map<String, dynamic> row) {
    final metadata = row['metadata'] as Map? ?? const {};
    final events =
        (row['application_events'] as List? ?? const []).whereType<Map>().map((
          item,
        ) {
          final status = _statusFromDb('${item['status']}');
          return ApplicationStatusEvent(
            status: status,
            recordedAt:
                DateTime.tryParse('${item['created_at']}') ?? DateTime.now(),
            note: '${item['note'] ?? ''}',
            evidenceReference: item['evidence_reference'] as String?,
          );
        }).toList()..sort((a, b) => a.recordedAt.compareTo(b.recordedAt));
    return ApplicationRecord(
      id: '${row['id']}',
      opportunityId: '${row['opportunity_id']}',
      fullName: '${metadata['full_name'] ?? ''}',
      email: '${metadata['email'] ?? client.auth.currentUser?.email ?? ''}',
      coverLetter: '${row['cover_letter'] ?? ''}',
      cvLabel: metadata['cv_label'] as String?,
      supportingDocumentLabels:
          (metadata['supporting_documents'] as List? ?? const [])
              .map((item) => '$item')
              .toList(),
      status: _statusFromDb('${row['status']}'),
      history: events,
      updatedAt: DateTime.tryParse('${row['updated_at']}') ?? DateTime.now(),
      cvPath: row['resume_path'] as String?,
    );
  }

  static String _statusToDb(ApplicationStatus status) => switch (status) {
    ApplicationStatus.readyToSubmit => 'ready_to_submit',
    ApplicationStatus.underReview => 'under_review',
    _ => status.name,
  };
  static ApplicationStatus _statusFromDb(String status) => switch (status) {
    'ready_to_submit' => ApplicationStatus.readyToSubmit,
    'submitted' => ApplicationStatus.submitted,
    'under_review' => ApplicationStatus.underReview,
    'interview' => ApplicationStatus.interview,
    'accepted' => ApplicationStatus.accepted,
    'rejected' => ApplicationStatus.rejected,
    'withdrawn' => ApplicationStatus.withdrawn,
    _ => ApplicationStatus.draft,
  };
}

class EmptyMissionRepository implements MissionRepository {
  const EmptyMissionRepository();
  @override
  Future<List<CareerMission>> list() async => const [];
  @override
  Future<CareerMission?> getById(String id) async => null;
  @override
  Future<CareerMission> start(String id) =>
      throw StateError('No roadmap milestone exists.');
  @override
  Future<CareerMission> submitEvidence({
    required String id,
    required String note,
  }) => throw StateError('No roadmap milestone exists.');
  @override
  Future<CareerMission> markUserCompleted(String id) =>
      throw StateError('No roadmap milestone exists.');
}

class EmptyApprovalRepository implements ApprovalRepository {
  const EmptyApprovalRepository();
  @override
  Future<List<HumanApprovalRecord>> list() async => const [];
  @override
  Future<HumanApprovalRecord?> getById(String id) async => null;
  @override
  Future<HumanApprovalRecord> edit(String id, String recommendation) =>
      throw StateError('No pending AI action exists.');
  @override
  Future<HumanApprovalRecord> approve(String id) =>
      throw StateError('No pending AI action exists.');
  @override
  Future<HumanApprovalRecord> reject(String id, {String? reason}) =>
      throw StateError('No pending AI action exists.');
}
