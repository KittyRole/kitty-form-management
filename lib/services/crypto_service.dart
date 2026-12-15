import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import '../l10n/l10n.dart';

class DecryptException implements Exception {
  final String message;
  DecryptException([String? message])
    : message = message ?? l10n.wrongPasswordOrCorrupt;
  @override
  String toString() => message;
}

/// PBKDF2-HMAC-SHA256 + AES-256-GCM helpers.
class CryptoService {
  static const defaultIterations = 150000;
  static final _aes = AesGcm.with256bits();
  static final _rng = Random.secure();

  static Uint8List randomBytes(int n) =>
      Uint8List.fromList(List.generate(n, (_) => _rng.nextInt(256)));

  static Future<SecretKey> deriveKey(
    String password,
    List<int> salt, {
    int iterations = defaultIterations,
  }) {
    final kdf = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: iterations,
      bits: 256,
    );
    return kdf.deriveKey(
      secretKey: SecretKey(utf8.encode(password)),
      nonce: salt,
    );
  }

  /// Returns nonce(12) | ciphertext | mac(16).
  static Future<Uint8List> encryptBytes(SecretKey key, List<int> plain) async {
    final box = await _aes.encrypt(
      plain,
      secretKey: key,
      nonce: _aes.newNonce(),
    );
    return Uint8List.fromList(box.concatenation());
  }

  static Future<Uint8List> decryptBytes(SecretKey key, List<int> data) async {
    try {
      final box = SecretBox.fromConcatenation(
        data,
        nonceLength: 12,
        macLength: 16,
        copy: true,
      );
      return Uint8List.fromList(await _aes.decrypt(box, secretKey: key));
    } catch (_) {
      throw DecryptException();
    }
  }

  /// Password-protected portable envelope (used for .kfm export files).
  static Future<Uint8List> sealWithPassword(
    String password,
    List<int> plain, {
    int iterations = defaultIterations,
  }) async {
    final salt = randomBytes(16);
    final key = await deriveKey(password, salt, iterations: iterations);
    final data = await encryptBytes(key, plain);
    final env = {
      'magic': 'KFM1',
      'kdf': {
        'alg': 'pbkdf2-sha256',
        'salt': base64Encode(salt),
        'iter': iterations,
      },
      'cipher': 'aes-256-gcm',
      'data': base64Encode(data),
    };
    return Uint8List.fromList(utf8.encode(jsonEncode(env)));
  }

  static Future<Uint8List> openWithPassword(
    String password,
    List<int> envelope,
  ) async {
    Map<String, dynamic> env;
    try {
      env = jsonDecode(utf8.decode(envelope)) as Map<String, dynamic>;
    } catch (_) {
      throw DecryptException(l10n.invalidExportFile);
    }
    if (env['magic'] != 'KFM1') throw DecryptException(l10n.invalidExportFile);
    final kdf = env['kdf'] as Map<String, dynamic>;
    final key = await deriveKey(
      password,
      base64Decode(kdf['salt'] as String),
      iterations: kdf['iter'] as int,
    );
    return decryptBytes(key, base64Decode(env['data'] as String));
  }
}
