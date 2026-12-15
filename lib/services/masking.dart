/// Display-only masking of personal data. Stored values are never changed.
class Masking {
  /// Mask a value of a field flagged as PII.
  static String maskPii(String s) {
    final c = s.runes.map(String.fromCharCode).toList();
    final n = c.length;
    if (n == 0) return s;
    if (n == 1) return '*';
    if (n == 2) return '${c[0]}*';
    if (n <= 4) return '${c.first}${'*' * (n - 2)}${c.last}';
    if (n < 8) return '${c.take(2).join()}${'*' * (n - 3)}${c.last}';
    return '${c.take(3).join()}${'*' * (n - 6)}${c.skip(n - 3).join()}';
  }

  static final _rules = <RegExp>[
    RegExp(r'\b[A-Z][12489]\d{8}\b'), // 台灣身分證/居留證
    RegExp(r'[\w.+-]+@[\w-]+\.[\w.-]+'), // email
    RegExp(r'09\d{2}[- ]?\d{3}[- ]?\d{3}'), // 手機
    RegExp(r'\(?0\d{1,2}\)?[- ]?\d{3,4}[- ]?\d{4}'), // 市話
    RegExp(r'\b\d{3,4}[-/]\d{1,2}[-/]\d{1,2}\b'), // 生日樣式
  ];

  /// Detect common PII patterns inside free text and mask them.
  static String autoMask(String s) {
    var out = s;
    for (final r in _rules) {
      out = out.replaceAllMapped(r, (m) => maskPii(m[0]!));
    }
    return out;
  }
}
