import 'dart:async';

import 'package:bagsak_ani/services/supabase_auth_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase errors become this app's codes and plain messages; nothing
/// crashes when Supabase is not set up in a build.
void main() {
  group('codeFor', () {
    final cases = <Object, String>{
      const AuthApiException('Invalid login credentials', statusCode: '400', code: 'invalid_credentials'):
          'invalid-credential',
      const AuthApiException('Email not confirmed', statusCode: '400', code: 'email_not_confirmed'):
          'email-not-confirmed',
      const AuthApiException('User already registered', statusCode: '422', code: 'user_already_exists'):
          'email-already-in-use',
      const AuthApiException('slow down', statusCode: '429', code: 'over_email_send_rate_limit'):
          'too-many-requests',
      const AuthApiException('banned', statusCode: '400', code: 'user_banned'): 'user-disabled',
      const AuthApiException('same', statusCode: '422', code: 'same_password'): 'same-password',
      const AuthApiException('Signups not allowed', statusCode: '422', code: 'signup_disabled'):
          'operation-not-allowed',
      const AuthApiException('Invalid login credentials', statusCode: '400'): 'invalid-credential',
      const AuthApiException('Too many', statusCode: '429'): 'too-many-requests',
      AuthSessionMissingException(): 'no-current-user',
      AuthRetryableFetchException(message: 'offline'): 'network-request-failed',
      http.ClientException('Connection refused'): 'network-request-failed',
      TimeoutException('slow'): 'network-request-failed',
      StateError('anything else'): 'unknown',
    };
    cases.forEach((error, code) {
      test('$error -> $code', () => expect(SupabaseAuthService.codeFor(error), code));
    });
  });

  test('messages are plain sentences and never reveal which part was wrong', () {
    expect(SupabaseAuthService.messageForCode('invalid-credential'), startsWith('Incorrect email or password.'));
    expect(SupabaseAuthService.messageForCode('same-password'), 'Use a new password, not your old one.');
    expect(SupabaseAuthService.messageForCode('not-configured'), contains('unavailable'));
    expect(SupabaseAuthService.messageForCode('whatever'), 'Something went wrong. Please try again.');
  });

  test('without Supabase set up: signed out, and actions fail politely', () async {
    SupabaseAuthService.initialized = false;
    final service = SupabaseAuthService();
    expect(service.isConfigured, isFalse);
    expect(service.isSignedIn, isFalse);
    expect(await service.getAccessToken(), isNull);
    await service.logout(); // no-op
    await expectLater(
      service.loginWithEmailAndPassword(email: 'a@b.ph', password: 'x'),
      throwsA(isA<AuthServiceException>().having((e) => e.code, 'code', 'not-configured')),
    );
    await expectLater(
      service.signInWithGoogle(),
      throwsA(isA<AuthServiceException>().having((e) => e.code, 'code', 'not-configured')),
    );
  });
}
