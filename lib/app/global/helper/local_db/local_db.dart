import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:encrypt/encrypt.dart' as enc;
import 'package:shared_preferences/shared_preferences.dart';

class SharePrefsHelper {
  // ──────────────────────────────────────────────────────────────────────────
  // AES-256 Encryption Config
  // Use a fixed 32-character key (256-bit) and a fixed 16-character IV (128-bit).
  // In production, load these from a secure source (e.g. flutter_secure_storage
  // or a remote config) rather than hard-coding them here.
  // ──────────────────────────────────────────────────────────────────────────
  static final enc.Key _key =
      enc.Key.fromUtf8('C@r3n3sS3cur3K3y!!2024XyZ#Qw12=!'); // 32 chars
  static final enc.IV _iv = enc.IV.fromUtf8('C@r3n3sIV!2024XY'); // 16 chars
  static final enc.Encrypter _encrypter =
      enc.Encrypter(enc.AES(_key, mode: enc.AESMode.cbc));

  // ──────────────── Internal helpers ────────────────────────────────────────

  /// Encrypts a plain-text [value] and returns a Base64 string.
  static String _encrypt(String value) {
    final encrypted = _encrypter.encrypt(value, iv: _iv);
    return encrypted.base64;
  }

  /// Decrypts a Base64 [value] and returns the original plain-text string.
  /// Returns an empty string if decryption fails (e.g. legacy unencrypted data).
  static String _decrypt(String value) {
    try {
      return _encrypter.decrypt64(value, iv: _iv);
    } catch (_) {
      // Fallback: return raw value for data stored before encryption was added.
      return value;
    }
  }

  // ──────────────────────────────────────────────────────────────────────────
  // Get Data From Shared Preference
  // ──────────────────────────────────────────────────────────────────────────

  static Future<String> getString(String key) async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(key) ?? '';
    return raw.isEmpty ? '' : _decrypt(raw);
  }

  static Future<List<String>> getLisOfString(String key) async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(key) ?? '';
    if (raw.isEmpty) return [];
    final jsonStr = _decrypt(raw);
    final List<dynamic> decoded = jsonDecode(jsonStr);
    return decoded.cast<String>();
  }

  static Future<bool?> getBool(String key) async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(key);
    if (raw == null || raw.isEmpty) return null;
    final decrypted = _decrypt(raw);
    return decrypted == 'true';
  }

  static Future<int> getInt(String key) async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(key) ?? '';
    if (raw.isEmpty) return -1;
    final decrypted = _decrypt(raw);
    return int.tryParse(decrypted) ?? -1;
  }

  // ──────────────────────────────────────────────────────────────────────────
  // Save Data To Shared Preference
  // ──────────────────────────────────────────────────────────────────────────

  static Future<void> setString(String key, dynamic value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(key, _encrypt(value.toString()));
  }

  static Future<bool> setListOfString(String key, List<String> value) async {
    final preferences = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(value);
    return preferences.setString(key, _encrypt(jsonStr));
  }

  static Future<void> setBool(String key, bool value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(key, _encrypt(value.toString()));
  }

  static Future<void> setInt(String key, int value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(key, _encrypt(value.toString()));
  }

  // ──────────────────────────────────────────────────────────────────────────
  // Remove Value
  // ──────────────────────────────────────────────────────────────────────────

  static Future<bool> remove(String key) async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.remove(key);
  }

  // clear all data from local storage
  /// completely wipes all local storage data from shared preferences and memory caches.
  /// purging each known key explicitly alongside dynamic keys guarantees that platform-level persistence
  /// (such as NSUserDefaults on iOS or SharedPreferences XML on Android) does not restore cached values.
  static Future<bool> clearAll({bool preserveLanguage = false}) async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    bool? isEnglish;
    if (preserveLanguage) {
      isEnglish = await getBool(AppConstants.isEnglishLanguageSelected);
    }

    // Explicitly wipe all known application keys to prevent any credential or session residue
    final List<String> knownKeys = [
      AppConstants.bearerToken,
      AppConstants.resetToken,
      AppConstants.userId,
      AppConstants.onBoard,
      AppConstants.isRememberMe,
      AppConstants.isOwner,
      AppConstants.email,
      AppConstants.password,
      AppConstants.profileID,
      AppConstants.shopId,
      AppConstants.staffId,
      AppConstants.userStatus,
      AppConstants.rememberMe,
      if (!preserveLanguage) AppConstants.isEnglishLanguageSelected,
    ];

    for (final String key in knownKeys) {
      await preferences.remove(key);
    }

    // Explicitly remove each key discovered dynamically to prevent cached entries from persisting across app restarts
    final Set<String> keys = preferences.getKeys();
    for (final String key in keys) {
      await preferences.remove(key);
    }

    final bool success = await preferences.clear();
    await preferences.reload();

    // Verify and purge any lingering keys that may have been reloaded by the native platform cache
    final Set<String> lingeringKeys = preferences.getKeys();
    if (lingeringKeys.isNotEmpty) {
      for (final String key in lingeringKeys) {
        if (!preserveLanguage ||
            key != AppConstants.isEnglishLanguageSelected) {
          await preferences.remove(key);
        }
      }
      await preferences.clear();
      await preferences.reload();
    }

    if (preserveLanguage && isEnglish != null) {
      await setBool(AppConstants.isEnglishLanguageSelected, isEnglish);
    }

    // Flush Flutter image memory cache so user/shop photos do not linger in RAM
    try {
      PaintingBinding.instance.imageCache.clear();
      PaintingBinding.instance.imageCache.clearLiveImages();
    } catch (_) {}

    debugPrint(
      '🧹 [LOCAL STORAGE] All local data wiped successfully. Remaining keys count: ${preferences.getKeys().length}',
    );

    return success;
  }
}
