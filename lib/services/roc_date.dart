/// 民國 (ROC / Minguo) calendar helpers. Storage format stays ISO yyyy-MM-dd.
class RocDate {
  static const offset = 1911;

  static String _p(int n) => n.toString().padLeft(2, '0');

  static String isoOf(DateTime d) => '${d.year}-${_p(d.month)}-${_p(d.day)}';

  /// ISO -> "113/05/12" (or ISO unchanged when [roc] is false).
  static String format(String? iso, {bool roc = true}) {
    if (iso == null || iso.isEmpty) return '';
    final d = DateTime.tryParse(iso);
    if (d == null) return iso;
    if (!roc) return isoOf(d);
    final y = d.year - offset;
    final ys = y > 0 ? '$y' : '前${1 - y}';
    return '$ys/${_p(d.month)}/${_p(d.day)}';
  }

  /// Parse user input. Accepts "113/5/12", "113-05-12", "1130512",
  /// "民國113年5月12日"; 4-digit years are read as western years.
  /// Returns ISO or null when invalid.
  static String? parse(String input) {
    var s = input.trim().replaceAll(RegExp(r'^民國'), '');
    if (s.isEmpty) return null;
    int y, m, d;
    final compact = RegExp(r'^(\d{2,4})(\d{2})(\d{2})$').firstMatch(s);
    final parts = RegExp(
      r'^(\d{1,4})\s*[/\-.年]\s*(\d{1,2})\s*[/\-.月]\s*(\d{1,2})\s*日?$',
    ).firstMatch(s);
    final mm = parts ?? compact;
    if (mm == null) return null;
    y = int.parse(mm[1]!);
    m = int.parse(mm[2]!);
    d = int.parse(mm[3]!);
    // Year ≤ 3 digits is treated as ROC even in western mode.
    if (y < 1000) y += offset;
    final dt = DateTime(y, m, d);
    if (dt.month != m || dt.day != d) return null;
    return isoOf(dt);
  }
}
