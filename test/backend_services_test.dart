import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:skillbridge_flutter/features/backend/backend_config.dart';
import 'package:skillbridge_flutter/features/backend/backend_services.dart';
import 'package:skillbridge_flutter/features/backend/auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test(
    'missing Supabase compile-time values keep the explicit demo runtime',
    () {
      expect(BackendConfig.isConfigured, isFalse);
    },
  );

  test(
    'private uploads reject unsupported MIME before network access',
    () async {
      final client = SupabaseClient(
        'https://example.supabase.co',
        'publishable-test-key',
      );
      addTearDown(client.dispose);
      final storage = StorageService(client);
      await expectLater(
        storage.uploadPrivate(
          folder: 'applications',
          name: 'notes.txt',
          bytes: Uint8List(8),
          contentType: 'text/plain',
        ),
        throwsA(isA<FormatException>()),
      );
    },
  );

  test('private uploads reject files over the bucket limit', () async {
    final client = SupabaseClient(
      'https://example.supabase.co',
      'publishable-test-key',
    );
    addTearDown(client.dispose);
    final storage = StorageService(client);
    await expectLater(
      storage.uploadPrivate(
        folder: 'applications',
        name: 'large.pdf',
        bytes: Uint8List(20 * 1024 * 1024 + 1),
        contentType: 'application/pdf',
      ),
      throwsA(isA<FormatException>()),
    );
  });

  test('auth service starts without a session and never invents a user', () {
    final client = SupabaseClient(
      'https://example.supabase.co',
      'publishable-test-key',
    );
    addTearDown(client.dispose);
    expect(AuthService(client).currentUser, isNull);
  });
}
