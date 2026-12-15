import '../models/field_def.dart';
import '../models/form_record.dart';
import '../models/form_template.dart';
import 'display.dart';

class FieldFilter {
  final String fieldKey;
  String text; // text/id/time: contains
  String? from; // date: yyyy-MM-dd inclusive
  String? to;
  Set<String> options; // list/set: any of

  FieldFilter(
    this.fieldKey, {
    this.text = '',
    this.from,
    this.to,
    Set<String>? options,
  }) : options = options ?? {};

  bool get isActive =>
      text.isNotEmpty || from != null || to != null || options.isNotEmpty;

  bool matches(FieldDef f, dynamic v) {
    switch (f.type) {
      case FieldType.date:
        final s = v as String? ?? '';
        if ((from != null || to != null) && s.isEmpty) return false;
        if (from != null && s.compareTo(from!) < 0) return false;
        if (to != null && s.compareTo(to!) > 0) return false;
        return true;
      case FieldType.list:
      case FieldType.set:
        if (options.isNotEmpty &&
            !ChoiceValue.from(v).selected.any(options.contains)) {
          return false;
        }
        if (text.isNotEmpty &&
            !rawText(f, v).toLowerCase().contains(text.toLowerCase())) {
          return false;
        }
        return true;
      default:
        return text.isEmpty ||
            rawText(f, v).toLowerCase().contains(text.toLowerCase());
    }
  }
}

List<FormRecord> applyFilters(
  FormTemplate t,
  String keyword,
  List<FieldFilter> filters, {
  bool roc = true,
}) {
  final kw = keyword.trim().toLowerCase();
  final byKey = {for (final f in t.fields) f.key: f};
  return t.records.where((r) {
    if (kw.isNotEmpty &&
        !t.fields.any(
          (f) =>
              rawText(f, r.values[f.key], roc: roc).toLowerCase().contains(kw),
        )) {
      return false;
    }
    for (final ff in filters) {
      final f = byKey[ff.fieldKey];
      if (f == null || !ff.isActive) continue;
      if (!ff.matches(f, r.values[f.key])) return false;
    }
    return true;
  }).toList();
}
