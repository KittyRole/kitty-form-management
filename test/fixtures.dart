import 'package:kitty_form_management/data/seed_templates.dart';
import 'package:kitty_form_management/models/field_def.dart';
import 'package:kitty_form_management/models/form_template.dart';
import 'package:uuid/uuid.dart';

/// Neutral sample template for tests. Real form templates are kept locally
/// in seed/ (git-ignored) and loaded with the app's import function.
FormTemplate sampleTemplate() => FormTemplate(
  id: const Uuid().v4(),
  name: '範例表單',
  fields: [
    idFieldDef(),
    FieldDef(key: 'school', label: '單位', type: FieldType.text),
    FieldDef(key: 'recorder', label: '記錄者', type: FieldType.text, isPii: true),
    FieldDef(
      key: 'name',
      label: '姓名',
      type: FieldType.text,
      isPii: true,
      required: true,
    ),
    FieldDef(key: 'dept', label: '部門', type: FieldType.text),
    FieldDef(
      key: 'grade',
      label: '層級',
      type: FieldType.text,
      layout: FieldLayout.joinPrev,
    ),
    FieldDef(key: 'date', label: '日期', type: FieldType.date, required: true),
    FieldDef(
      key: 'time',
      label: '時間',
      type: FieldType.time,
      layout: FieldLayout.joinPrev,
    ),
    FieldDef(
      key: 'method',
      label: '方式',
      type: FieldType.list,
      options: ['甲', '乙'],
      allowOther: true,
    ),
    FieldDef(
      key: 'target',
      label: '對象',
      type: FieldType.list,
      options: ['丙', '丁'],
      allowOther: true,
    ),
    FieldDef(
      key: 'focus',
      label: '重點',
      type: FieldType.set,
      options: ['選項甲', '選項乙', '選項丙'],
      allowOther: true,
    ),
    FieldDef(
      key: 'type',
      label: '類型',
      type: FieldType.set,
      options: ['類型甲', '類型乙'],
      allowOther: true,
    ),
    FieldDef(key: 'notes', label: '備註', type: FieldType.longText),
  ],
);
