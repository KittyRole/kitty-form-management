import 'dart:convert';
import 'dart:typed_data';

import '../models/form_template.dart';
import 'crypto_service.dart';
import '../l10n/l10n.dart';

/// Export files: password-protected `.kfm` or plain `.json`.
class ImportExportService {
  static Map<String, dynamic> _payload(List<FormTemplate> templates) => {
    'format': 'kitty-form-management',
    'version': 1,
    'exportedAt': DateTime.now().toIso8601String(),
    'templates': templates.map((t) => t.toJson()).toList(),
  };

  static List<FormTemplate> _parse(List<int> plain) {
    final Object? j;
    try {
      j = jsonDecode(utf8.decode(plain));
    } catch (_) {
      throw DecryptException(l10n.invalidExportFile);
    }
    if (j is! Map || j['format'] != 'kitty-form-management') {
      throw DecryptException(l10n.invalidExportFile);
    }
    return (j['templates'] as List)
        .map((e) => FormTemplate.fromJson((e as Map).cast<String, dynamic>()))
        .toList();
  }

  /// True when [bytes] is a password-protected .kfm file.
  static bool isEncrypted(List<int> bytes) {
    try {
      final j = jsonDecode(utf8.decode(bytes));
      return j is Map && j['magic'] == 'KFM1';
    } catch (_) {
      return false;
    }
  }

  static Future<Uint8List> export(
    List<FormTemplate> templates,
    String password, {
    int iterations = CryptoService.defaultIterations,
  }) => CryptoService.sealWithPassword(
    password,
    utf8.encode(jsonEncode(_payload(templates))),
    iterations: iterations,
  );

  static Future<List<FormTemplate>> import(
    List<int> bytes,
    String password,
  ) async => _parse(await CryptoService.openWithPassword(password, bytes));

  /// Unencrypted, human-readable JSON.
  static Uint8List exportPlain(List<FormTemplate> templates) =>
      Uint8List.fromList(
        utf8.encode(
          const JsonEncoder.withIndent('  ').convert(_payload(templates)),
        ),
      );

  static List<FormTemplate> importPlain(List<int> bytes) => _parse(bytes);
}
