import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// Proof of identity from Google / Apple, sent to `POST /auth/social-login`
/// (or to account deletion as re-authentication). The server verifies the
/// signed ID token; nothing else here is trusted by the server.
class SocialCredential {
  final String provider; // 'google' | 'apple'
  final String idToken;
  final String? nonce; // raw nonce, Apple only
  final String? authorizationCode; // Apple only
  final String? firstName;
  final String? lastName;

  const SocialCredential({
    required this.provider,
    required this.idToken,
    this.nonce,
    this.authorizationCode,
    this.firstName,
    this.lastName,
  });

  Map<String, dynamic> toJson() => {
        'provider': provider,
        'idToken': idToken,
        if (nonce != null) 'nonce': nonce,
        if (authorizationCode != null) 'authorizationCode': authorizationCode,
        if (firstName != null && firstName!.isNotEmpty) 'firstName': firstName,
        if (lastName != null && lastName!.isNotEmpty) 'lastName': lastName,
      };
}

class SocialAuthService {
  SocialAuthService._();

  /// OAuth "web" client id: the audience of Google ID tokens (required on Android).
  static String get _googleServerClientId =>
      dotenv.env['GOOGLE_SERVER_CLIENT_ID']?.trim() ?? '';

  /// OAuth iOS client id (its reversed form is the URL scheme in Info.plist).
  static String get _googleIosClientId =>
      dotenv.env['GOOGLE_IOS_CLIENT_ID']?.trim() ?? '';

  /// Google button is shown only when the app is configured for it.
  static bool get isGoogleAvailable {
    if (_googleServerClientId.isEmpty) return false;
    if (Platform.isIOS && _googleIosClientId.isEmpty) return false;
    return Platform.isAndroid || Platform.isIOS;
  }

  /// Apple sign-in is offered on iOS only (client decision).
  static bool get isAppleAvailable => Platform.isIOS;

  static bool _googleReady = false;

  static Future<void> _initGoogle() async {
    if (_googleReady) return;
    await GoogleSignIn.instance.initialize(
      clientId: Platform.isIOS ? _googleIosClientId : null,
      serverClientId: _googleServerClientId,
    );
    _googleReady = true;
  }

  /// Returns null when the user cancels.
  static Future<SocialCredential?> google() async {
    await _initGoogle();
    // always show the account chooser, so a different account can be picked
    await GoogleSignIn.instance.signOut();
    try {
      final account = await GoogleSignIn.instance.authenticate(scopeHint: const ['email']);
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw const SocialAuthException('Google did not return an ID token');
      }
      return SocialCredential(provider: 'google', idToken: idToken);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled ||
          e.code == GoogleSignInExceptionCode.interrupted) {
        return null;
      }
      debugPrint('[SOCIAL] Google sign-in failed: ${e.code} ${e.description}');
      throw SocialAuthException(e.description ?? e.code.name);
    }
  }

  static String _randomNonce([int length = 32]) {
    const chars = '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (_) => chars[random.nextInt(chars.length)]).join();
  }

  /// Returns null when the user cancels.
  static Future<SocialCredential?> apple() async {
    final rawNonce = _randomNonce();
    final hashedNonce = sha256.convert(utf8.encode(rawNonce)).toString();
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: const [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
        nonce: hashedNonce,
      );
      final idToken = credential.identityToken;
      if (idToken == null || idToken.isEmpty) {
        throw const SocialAuthException('Apple did not return an ID token');
      }
      return SocialCredential(
        provider: 'apple',
        idToken: idToken,
        nonce: rawNonce,
        authorizationCode: credential.authorizationCode,
        // Apple sends the name only on the very first sign-in
        firstName: credential.givenName,
        lastName: credential.familyName,
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) return null;
      debugPrint('[SOCIAL] Apple sign-in failed: ${e.code} ${e.message}');
      throw SocialAuthException(e.message);
    }
  }

  static Future<SocialCredential?> signIn(String provider) =>
      provider == 'apple' ? apple() : google();

  /// Called on logout so the next Google sign-in asks for the account again.
  static Future<void> signOut() async {
    if (!_googleReady) return;
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
  }
}

class SocialAuthException implements Exception {
  final String message;
  const SocialAuthException(this.message);
  @override
  String toString() => message;
}
