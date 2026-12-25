import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:skillbridge_flutter/features/backend/backend_config.dart';
import 'package:skillbridge_flutter/features/backend/backend_services.dart';
import 'package:skillbridge_flutter/features/backend/auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test(
    'Only a publishable Supabase key and HTTPS service URL are accepted',
    () {
      for (final url in [
        'http://example.org',
        'https://',
        'https://x@y.z',
        'https://x.y?key=v',
      ]) {
        expect(
          BackendConfig.validPublicConfig(url, 'sb_publishable_fixture'),
          isFalse,
        );
      }
      for (final key in [
        'sb_secret_fixture',
        'eyJ123.token.example',
        '',
        'anything',
      ]) {
        expect(
          BackendConfig.validPublicConfig('https://example.org', key),
          isFalse,
        );
      }
      expect(
        BackendConfig.validPublicConfig(
          'https://example.supabase.co',
          'sb_publishable_fixture',
        ),
        isTrue,
      );
    },
  );
  test('OTP and auth errors do not reveal server messages', () {
    expect(AuthService.validOtp('01234567'), isTrue);
    for (final value in ['123456', 'abcdefgh', '123456789', '']) {
      expect(AuthService.validOtp(value), isFalse);
    }
    expect(
      AuthService.errorMessage(
        const AuthException('private', statusCode: '429'),
        'fallback',
      ),
      contains('Terlalu banyak'),
    );
    expect(
      AuthService.errorMessage(
        const AuthException('private', code: 'otp_expired'),
        'fallback',
      ),
      contains('tidak berlaku'),
    );
    expect(
      AuthService.errorMessage(const AuthException('private'), 'fallback'),
      'fallback',
    );
    expect(
      backendMessage(
        const FunctionException(
          status: 409,
          details: {
            'error': {'code': 'goal_changed'},
          },
        ),
      ),
      contains('berubah'),
    );
  });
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
