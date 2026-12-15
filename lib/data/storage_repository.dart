import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';

import '../models/form_template.dart';
import '../services/crypto_service.dart';

/// Encrypted on-disk store.
///
/// vault.json: master-password-wrapped data key (DEK).
/// `templates/<id>.kfmdb` and settings.kfmdb: AES-256-GCM with the DEK.
class StorageRepository {
  final Directory root;
  final int iterations;
  SecretKey? _dek;

  StorageRepository(
    this.root, {
    this.iterations = CryptoService.defaultIterations,
  });

  File get _vaultFile => File('${root.path}/vault.json');
  Directory get _tplDir => Directory('${root.path}/templates');
  File get _settingsFile => File('${root.path}/settings.kfmdb');
  File _tplFile(String id) => File('${_tplDir.path}/$id.kfmdb');

  bool get isInitialized => _vaultFile.existsSync();
  bool get isUnlocked => _dek != null;

  void lock() => _dek = null;

  Future<void> initialize(String password) async {
    if (isInitialized) throw StateError('vault already exists');
    await _tplDir.create(recursive: true);
    final dekBytes = CryptoService.randomBytes(32);
    await _writeVault(password, dekBytes);
    _dek = SecretKey(dekBytes);
  }

  Future<void> _writeVault(String password, List<int> dekBytes) async {
    final salt = CryptoService.randomBytes(16);
    final kek = await CryptoService.deriveKey(
      password,
      salt,
      iterations: iterations,
    );
    final wrapped = await CryptoService.encryptBytes(kek, dekBytes);
    await _atomicWrite(
      _vaultFile,
      utf8.encode(
        jsonEncode({
          'version': 1,
          'salt': base64Encode(salt),
          'iter': iterations,
          'wrappedKey': base64Encode(wrapped),
        }),
      ),
    );
  }

  /// Throws [DecryptException] on wrong password.
  Future<void> unlock(String password) async {
    final v =
        jsonDecode(await _vaultFile.readAsString()) as Map<String, dynamic>;
    final kek = await CryptoService.deriveKey(
      password,
      base64Decode(v['salt'] as String),
      iterations: v['iter'] as int,
    );
    final dek = await CryptoService.decryptBytes(
      kek,
      base64Decode(v['wrappedKey'] as String),
    );
    _dek = SecretKey(dek);
  }

  Future<void> changePassword(String oldPw, String newPw) async {
    await unlock(oldPw);
    await _writeVault(newPw, await _dek!.extractBytes());
  }

  SecretKey get _key => _dek ?? (throw StateError('storage locked'));

  Future<List<FormTemplate>> loadAll() async {
    if (!await _tplDir.exists()) return [];
    final out = <FormTemplate>[];
    await for (final e in _tplDir.list()) {
      if (e is File && e.path.endsWith('.kfmdb')) {
        final plain = await CryptoService.decryptBytes(
          _key,
          await e.readAsBytes(),
        );
        out.add(
          FormTemplate.fromJson(
            jsonDecode(utf8.decode(plain)) as Map<String, dynamic>,
          ),
        );
      }
    }
    out.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return out;
  }

  Future<void> save(FormTemplate t) async {
    await _tplDir.create(recursive: true);
    final data = await CryptoService.encryptBytes(
      _key,
      utf8.encode(jsonEncode(t.toJson())),
    );
    await _atomicWrite(_tplFile(t.id), data);
  }

  Future<void> delete(String id) async {
    final f = _tplFile(id);
    if (await f.exists()) await f.delete();
  }

  Future<Map<String, dynamic>> loadSettings() async {
    if (!await _settingsFile.exists()) return {};
    final plain = await CryptoService.decryptBytes(
      _key,
      await _settingsFile.readAsBytes(),
    );
    return jsonDecode(utf8.decode(plain)) as Map<String, dynamic>;
  }

  Future<void> saveSettings(Map<String, dynamic> s) async {
    await _atomicWrite(
      _settingsFile,
      await CryptoService.encryptBytes(_key, utf8.encode(jsonEncode(s))),
    );
  }

  static Future<void> _atomicWrite(File f, List<int> bytes) async {
    await f.parent.create(recursive: true);
    final tmp = File('${f.path}.tmp');
    await tmp.writeAsBytes(bytes, flush: true);
    await tmp.rename(f.path);
  }
}
