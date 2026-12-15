import '../l10n/l10n.dart';

enum FieldType { id, text, longText, date, time, list, set }

extension FieldTypeLabel on FieldType {
  String get label => switch (this) {
    FieldType.id => l10n.typeId,
    FieldType.text => l10n.typeText,
    FieldType.longText => l10n.typeLongText,
    FieldType.date => l10n.typeDate,
    FieldType.time => l10n.typeTime,
    FieldType.list => l10n.typeList,
    FieldType.set => l10n.typeSet,
  };
  bool get isChoice => this == FieldType.list || this == FieldType.set;
}

/// Stored value of the "Other" choice. Shown translated via [optionLabel].
const otherOption = '其他';

/// Display text for a choice option.
String optionLabel(String o) => o == otherOption ? l10n.other : o;

/// How a field is placed in the form-style editor.
enum FieldLayout { auto, full, joinPrev }

extension FieldLayoutLabel on FieldLayout {
  String get label => switch (this) {
    FieldLayout.auto => l10n.layoutAuto,
    FieldLayout.full => l10n.layoutFull,
    FieldLayout.joinPrev => l10n.layoutJoinPrev,
  };
}

class FieldDef {
  String key;
  String label;
  FieldType type;
  List<String> options;
  bool allowOther;
  bool isPii;
  bool required;
  FieldLayout layout;

  FieldDef({
    required this.key,
    required this.label,
    required this.type,
    List<String>? options,
    this.allowOther = false,
    this.isPii = false,
    this.required = false,
    this.layout = FieldLayout.auto,
  }) : options = options ?? [];

  bool get locked => type == FieldType.id;

  FieldDef copy() => FieldDef.fromJson(toJson());

  Map<String, dynamic> toJson() => {
    'key': key,
    'label': label,
    'type': type.name,
    'options': options,
    'allowOther': allowOther,
    'isPii': isPii,
    'required': required,
    'layout': layout.name,
  };

  factory FieldDef.fromJson(Map<String, dynamic> j) => FieldDef(
    key: j['key'] as String,
    label: j['label'] as String,
    type: FieldType.values.byName(j['type'] as String),
    options: (j['options'] as List? ?? []).cast<String>().toList(),
    allowOther: j['allowOther'] as bool? ?? false,
    isPii: j['isPii'] as bool? ?? false,
    required: j['required'] as bool? ?? false,
    layout: FieldLayout.values.asNameMap()[j['layout']] ?? FieldLayout.auto,
  );
}

/// Value of a list/set field.
class ChoiceValue {
  final List<String> selected;
  final String other;
  const ChoiceValue(this.selected, [this.other = '']);

  static ChoiceValue from(dynamic v) {
    if (v is Map) {
      return ChoiceValue(
        (v['selected'] as List? ?? []).cast<String>().toList(),
        v['other'] as String? ?? '',
      );
    }
    return const ChoiceValue([]);
  }

  Map<String, dynamic> toJson() => {'selected': selected, 'other': other};

  bool get isEmpty => selected.isEmpty;

  String display() => selected
      .map(
        (s) => s == otherOption
            ? (other.isNotEmpty ? '${l10n.other}：$other' : l10n.other)
            : s,
      )
      .join('、');
}
