import 'dart:async';
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileService {
  const ProfileService(this.client);
  final SupabaseClient client;
  String get _uid => client.auth.currentUser!.id;

  Future<Map<String, dynamic>> getMine() async =>
      await client.from('profiles').select().eq('id', _uid).maybeSingle() ??
      (throw const FormatException(
        'Profil akun belum tersedia. Muat ulang atau hubungi pengelola.',
      ));

  Future<Map<String, dynamic>> updateMine(Map<String, dynamic> changes) async =>
      await client
          .from('profiles')
          .update(changes)
          .eq('id', _uid)
          .select()
          .single();
}

class CareerGoalService {
  const CareerGoalService(this.client);
  final SupabaseClient client;
  String get _uid => client.auth.currentUser!.id;
  Future<List<Map<String, dynamic>>> list() async => await client
      .from('career_goals')
      .select()
      .eq('user_id', _uid)
      .order('created_at');
  Future<Map<String, dynamic>> save(Map<String, dynamic> values) async =>
      await client
          .from('career_goals')
          .upsert({...values, 'user_id': _uid})
          .select()
          .single();
  Future<Map<String, dynamic>> saveActive(
    String title, {
    required List<String> requiredSkills,
  }) async {
    final row = await client.rpc(
      'set_active_goal',
      params: {'p_title': title.trim(), 'p_skills': requiredSkills},
    );
    return Map<String, dynamic>.from(row as Map);
  }

  Future<void> delete(String id) async => await client
      .from('career_goals')
      .delete()
      .eq('id', id)
      .eq('user_id', _uid);
}

class SkillsService {
  const SkillsService(this.client);
  final SupabaseClient client;
  String get _uid => client.auth.currentUser!.id;
  Future<List<Map<String, dynamic>>> catalog() async =>
      await client.from('skills_catalog').select().order('name');
  Future<List<Map<String, dynamic>>> mine() async => await client
      .from('user_skills')
      .select()
      .eq('user_id', _uid)
      .order('skill_name');
  Future<Map<String, dynamic>> save(Map<String, dynamic> values) async =>
      await client
          .from('user_skills')
          .upsert({
            ...values,
            'user_id': _uid,
          }, onConflict: 'user_id,skill_name')
          .select()
          .single();
}

class CareerReadiness {
  const CareerReadiness(this.goal, this.skills);
  final Map<String, dynamic>? goal;
  final List<Map<String, dynamic>> skills;
  static Future<CareerReadiness> load(SupabaseClient client) async {
    final (goals, skills) = await (
      CareerGoalService(client).list(),
      SkillsService(client).mine(),
    ).wait;
    return CareerReadiness(
      goals.where((g) => g['is_active'] == true).firstOrNull,
      skills,
    );
  }
}

class SkillAnalysisService {
  const SkillAnalysisService(this.client);
  final SupabaseClient client;
  Future<CareerReadiness> readiness() => CareerReadiness.load(client);
  Future<Map<String, dynamic>> create({String? careerGoalId}) async {
    final result = await client.functions.invoke(
      'skill-analysis',
      body: {'career_goal_id': ?careerGoalId},
    );
    if (result.status < 200 || result.status >= 300) {
      throw const FunctionException(
        status: 502,
        details: 'Analisis belum berhasil. Coba lagi.',
      );
    }
    return Map<String, dynamic>.from(result.data as Map);
  }

  Future<List<Map<String, dynamic>>> history() async => await client
      .from('skill_assessments')
      .select('*, skill_assessment_items(*)')
      .order('created_at', ascending: false);
}

class RoadmapService {
  const RoadmapService(this.client);
  final SupabaseClient client;
  Future<List<Map<String, dynamic>>> list() async => await client
      .from('roadmaps')
      .select('*, roadmap_milestones(*)')
      .order('sequence', referencedTable: 'roadmap_milestones')
      .order('created_at', ascending: false);
  Future<CareerReadiness> readiness() => CareerReadiness.load(client);
  Future<void> updateMilestone(String id, String status) async => await client
      .from('roadmap_milestones')
      .update({
        'status': status,
        'completed_at': status == 'completed'
            ? DateTime.now().toUtc().toIso8601String()
            : null,
      })
      .eq('id', id)
      .select('id')
      .single();
  Future<Map<String, dynamic>> requestGeneration(String request) async {
    final result = await client.functions.invoke(
      'career-agent',
      body: {'message': request, 'intent': 'roadmap'},
    );
    return Map<String, dynamic>.from(result.data as Map);
  }
}

class OpportunityService {
  const OpportunityService(this.client);
  final SupabaseClient client;
  Future<List<Map<String, dynamic>>> search({String query = ''}) async {
    var request = client
        .from('opportunities')
        .select()
        .eq('status', 'published');
    if (query.trim().isNotEmpty) {
      request = request.ilike('title', '%${query.trim()}%');
    }
    return await request.order('published_at', ascending: false);
  }

  Future<List<Map<String, dynamic>>> saved() async =>
      await client.from('saved_opportunities').select('opportunities(*)');
  Future<void> save(String opportunityId) async =>
      await client.from('saved_opportunities').upsert({
        'opportunity_id': opportunityId,
        'user_id': client.auth.currentUser!.id,
      });
  Future<void> unsave(String opportunityId) async => await client
      .from('saved_opportunities')
      .delete()
      .eq('opportunity_id', opportunityId);
}

class ApplicationService {
  const ApplicationService(this.client);
  final SupabaseClient client;
  Future<List<Map<String, dynamic>>> list() async => await client
      .from('applications')
      .select('*, application_events(*)')
      .order('updated_at', ascending: false);
  Future<Map<String, dynamic>> createDraft({
    required String opportunityId,
    required String coverLetter,
    required String idempotencyKey,
  }) async => await client
      .from('applications')
      .upsert({
        'user_id': client.auth.currentUser!.id,
        'opportunity_id': opportunityId,
        'cover_letter': coverLetter,
        'idempotency_key': idempotencyKey,
      }, onConflict: 'user_id,idempotency_key')
      .select()
      .single();
  Future<void> attachResume(String applicationId, String storagePath) async =>
      await client
          .from('applications')
          .update({'resume_path': storagePath})
          .eq('id', applicationId);
  Future<void> attachDocuments(String applicationId, List<String> paths) async {
    final row = await client
        .from('applications')
        .select('metadata')
        .eq('id', applicationId)
        .single();
    final metadata = Map<String, dynamic>.from(
      row['metadata'] as Map? ?? const {},
    );
    metadata['supporting_document_paths'] = paths;
    await client
        .from('applications')
        .update({'metadata': metadata})
        .eq('id', applicationId);
  }

  Future<Map<String, dynamic>> requestStatusChange(
    String applicationId,
    String status, {
    String note = '',
    String? evidenceReference,
  }) async => await client.functions
      .invoke(
        'application-status',
        body: {
          'application_id': applicationId,
          'status': status,
          'note': note,
          'evidence_reference': ?evidenceReference,
        },
      )
      .then((response) => Map<String, dynamic>.from(response.data as Map));
}

class CareerAgentService {
  const CareerAgentService(this.client);
  final SupabaseClient client;

  Future<List<Map<String, dynamic>>> alternatives() =>
      OpportunityService(client).search();
  Future<String> targetName(Map<String, dynamic> args) async {
    String? id = args['opportunity_id'];
    if (args['application_id'] case final String applicationId) {
      final row = await client
          .from('applications')
          .select('opportunity_id')
          .eq('id', applicationId)
          .eq('user_id', client.auth.currentUser!.id)
          .single();
      id = row['opportunity_id'];
    }
    if (id == null) throw const FormatException('Tujuan tidak tersedia.');
    final job = await client
        .from('opportunities')
        .select('title,company')
        .eq('id', id)
        .single();
    return '${job["title"]} · ${job["company"]}';
  }

  Future<bool> health() async {
    final response = await client.functions.invoke(
      'ai-health',
      method: HttpMethod.get,
    );
    return response.data is Map && response.data['healthy'] == true;
  }

  Future<List<Map<String, dynamic>>> pending() async => client
      .from('ai_action_requests')
      .select()
      .eq('user_id', client.auth.currentUser!.id)
      .inFilter('status', ['pending_approval', 'edited'])
      .gt('expires_at', DateTime.now().toUtc().toIso8601String())
      .order('created_at');
  Future<List<Map<String, dynamic>>> recent() async {
    final rows = await client
        .from('ai_messages')
        .select('conversation_id,role,content,metadata')
        .eq('user_id', client.auth.currentUser!.id)
        .inFilter('role', ['user', 'assistant'])
        .order('created_at', ascending: false)
        .limit(40);
    return rows.reversed.toList();
  }

  Future<Map<String, dynamic>> send({
    required String message,
    String? conversationId,
  }) async {
    final response = await client.functions.invoke(
      'career-agent',
      body: {
        'message': message,
        'conversation_id': ?conversationId,
        if (message == 'Apa keterampilan yang sudah saya simpan?')
          'intent': 'skills',
        if (message == 'Susun roadmap belajar saya') 'intent': 'roadmap',
      },
    );
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> decideAction({
    required String actionId,
    required String decision,
    required String version,
    Map<String, dynamic>? editedArguments,
  }) async {
    final response = await client.functions.invoke(
      'agent-action',
      body: {
        'action_id': actionId,
        'decision': decision,
        'version': version,
        'edited_arguments': ?editedArguments,
      },
    );
    return Map<String, dynamic>.from(response.data as Map);
  }
}

class NotificationService {
  Future<bool> hideDetails() async {
    final profile = await ProfileService(client).getMine();
    return profile['privacy']?['hide_activity_details'] == true;
  }

  const NotificationService(this.client);
  final SupabaseClient client;
  Future<List<Map<String, dynamic>>> list() async => await client
      .from('notifications')
      .select()
      .order('created_at', ascending: false);
  Future<void> markRead(String id) async => await client
      .from('notifications')
      .update({'read_at': DateTime.now().toUtc().toIso8601String()})
      .eq('id', id);

  Stream<List<Map<String, dynamic>>> watch({
    void Function(RealtimeSubscribeStatus)? onStatus,
  }) {
    final uid = client.auth.currentUser!.id;
    late final StreamController<List<Map<String, dynamic>>> controller;
    RealtimeChannel? channel;
    Timer? fallback;
    int generation = 0;
    Future<void> reload() async {
      if (controller.isClosed ||
          !controller.hasListener ||
          client.auth.currentUser?.id != uid) {
        return;
      }
      final current = ++generation;
      try {
        final rows = await list();
        if (!controller.isClosed &&
            generation == current &&
            client.auth.currentUser?.id == uid) {
          controller.add(rows);
        }
      } catch (e) {
        if (!controller.isClosed && generation == current) {
          controller.addError(e);
        }
      }
    }

    controller = StreamController(
      onListen: () {
        channel = client
            .channel('notifications-${DateTime.now().microsecondsSinceEpoch}')
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'notifications',
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'user_id',
                value: uid,
              ),
              callback: (_) => reload(),
            )
            .subscribe((status, [error]) {
              onStatus?.call(status);
              if (status == RealtimeSubscribeStatus.subscribed) reload();
            });
        reload();
        // Reconcile missed events after reconnects and proxies that block WebSockets.
        fallback = Timer.periodic(const Duration(seconds: 45), (_) => reload());
      },
      onCancel: () async {
        generation++;
        fallback?.cancel();
        if (channel != null) await client.removeChannel(channel!);
      },
    );
    return controller.stream;
  }
}

class StorageService {
  const StorageService(this.client);
  final SupabaseClient client;
  static const _maxBytes = 20 * 1024 * 1024;
  static const _allowed = {
    'application/pdf',
    'image/jpeg',
    'image/png',
    'image/webp',
  };

  Future<String> uploadPrivate({
    required String folder,
    required String name,
    required Uint8List bytes,
    required String contentType,
  }) async {
    if (bytes.isEmpty || bytes.length > _maxBytes) {
      throw const FormatException(
        'File harus berukuran antara 1 byte dan 20 MB.',
      );
    }
    if (!_allowed.contains(contentType)) {
      throw const FormatException(
        'Jenis file tidak didukung. Gunakan PDF, JPG, PNG, atau WebP.',
      );
    }
    final userId = client.auth.currentUser!.id;
    final safeName = name.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final path =
        '$userId/$folder/${DateTime.now().microsecondsSinceEpoch}_$safeName';
    await client.storage
        .from('private-documents')
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: contentType, upsert: false),
        );
    return path;
  }

  Future<String> signedUrl(
    String path, {
    Duration expiresIn = const Duration(minutes: 5),
  }) => client.storage
      .from('private-documents')
      .createSignedUrl(path, expiresIn.inSeconds);
  Future<void> deletePrivate(String path) =>
      client.storage.from('private-documents').remove([path]);
  Future<String> uploadAvatar({
    required String name,
    required Uint8List bytes,
    required String contentType,
  }) async {
    if (bytes.isEmpty ||
        bytes.length > 5 * 1024 * 1024 ||
        !{'image/jpeg', 'image/png', 'image/webp'}.contains(contentType)) {
      throw const FormatException(
        'Avatar harus JPG, PNG, atau WebP dan berukuran maksimal 5 MB.',
      );
    }
    final userId = client.auth.currentUser!.id;
    final path =
        '$userId/${DateTime.now().microsecondsSinceEpoch}_${name.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_')}';
    await client.storage
        .from('avatars')
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: contentType, upsert: true),
        );
    return path;
  }
}

String backendMessage(Object error) {
  if (error is AuthException) {
    return 'Sesi berakhir. Masuk kembali.';
  }
  if (error is PostgrestException) {
    return error.code == '42501'
        ? 'Akses data ditolak. Periksa sesi dan izin akun.'
        : 'Data belum bisa dimuat. Coba lagi.';
  }
  if (error is FormatException) return error.message;
  if (error is! FunctionException) return 'Periksa jaringan lalu coba lagi.';
  final details = error.details;
  final info = details is Map ? details['error'] : null;
  final code = info is Map ? info['code'] : null;
  if (error.status == 401) return 'Sesi berakhir. Masuk kembali.';
  if (error.status == 429) {
    return 'Batas permintaan tercapai. Tunggu sebentar lalu coba lagi.';
  }
  return switch (code) {
    'key_missing' => 'AI belum dikonfigurasi. Hubungi pengelola.',
    'provider_config' ||
    'provider_credentials' ||
    'model_unavailable' => 'Layanan AI tidak tersedia. Hubungi pengelola.',
    'provider_unavailable' => 'Layanan AI tidak tersedia. Coba lagi nanti.',
    'goal_required' => 'Pilih tujuan karier terlebih dahulu.',
    'goal_changed' =>
      'Tujuan karier berubah. Tolak usulan lama dan minta roadmap baru.',
    'request_too_large' =>
      'Isi terlalu panjang. Ringkas catatan lalu coba lagi.',
    'skills_required' => 'Tambahkan keterampilan sebelum analisis.',
    'expired' => 'Usulan kedaluwarsa. Minta usulan baru.',
    'transition_conflict' =>
      'Data sudah berubah. Muat ulang sebelum melanjutkan.',
    'invalid_action' => 'Tinjau kembali data usulan dan tujuan aktif.',
    'resume_required' => 'Lengkapi surat dan unggah CV sebelum menyetujui.',
    'evidence_required' => 'Masukkan bukti dari portal atau email.',
    'duplicate' => 'Draf sudah ada. Buka pelacakan lamaran.',
    'tool_limit' || 'tool_invalid' || 'invalid_response' =>
      'Permintaan gagal. Coba satu permintaan yang lebih spesifik.',
    'database_error' =>
      'Permintaan gagal. Penyimpanan bermasalah. Muat ulang data.',
    _ => 'Permintaan gagal. Coba lagi.',
  };
}
