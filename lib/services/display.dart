import '../models/field_def.dart';
import 'masking.dart';
import 'roc_date.dart';

/// Raw (unmasked) text of a field value.
String rawText(FieldDef f, dynamic v, {bool roc = true}) {
  if (v == null) return '';
  if (f.type == FieldType.date) return RocDate.format(v as String?, roc: roc);
  if (f.type.isChoice) return ChoiceValue.from(v).display();
  return v.toString();
}

/// Text shown in tables, with masking applied.
String displayText(
  FieldDef f,
  dynamic v, {
  required bool reveal,
  required bool autoDetect,
  bool roc = true,
}) {
  final s = rawText(f, v, roc: roc);
  if (reveal || s.isEmpty) return s;
  if (f.isPii) return Masking.maskPii(s);
  if (autoDetect &&
      (f.type == FieldType.text || f.type == FieldType.longText)) {
    return Masking.autoMask(s);
  }
  return s;
}
