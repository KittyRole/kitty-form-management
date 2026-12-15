import 'field_def.dart';
import 'form_record.dart';

class FormTemplate {
  String id;
  String name;
  List<FieldDef> fields;
  List<FormRecord> records;
  int nextSerial;
  DateTime createdAt;
  DateTime updatedAt;

  FormTemplate({
    required this.id,
    required this.name,
    required this.fields,
    List<FormRecord>? records,
    this.nextSerial = 1,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : records = records ?? [],
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  FieldDef? get idField {
    for (final f in fields) {
      if (f.type == FieldType.id) return f;
    }
    return null;
  }

  String takeSerial() => 'R${(nextSerial++).toString().padLeft(4, '0')}';

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'fields': fields.map((f) => f.toJson()).toList(),
    'records': records.map((r) => r.toJson()).toList(),
    'nextSerial': nextSerial,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory FormTemplate.fromJson(Map<String, dynamic> j) => FormTemplate(
    id: j['id'] as String,
    name: j['name'] as String,
    fields: (j['fields'] as List)
        .map((e) => FieldDef.fromJson((e as Map).cast<String, dynamic>()))
        .toList(),
    records: (j['records'] as List? ?? [])
        .map((e) => FormRecord.fromJson((e as Map).cast<String, dynamic>()))
        .toList(),
    nextSerial: j['nextSerial'] as int? ?? 1,
    createdAt: DateTime.tryParse(j['createdAt'] as String? ?? ''),
    updatedAt: DateTime.tryParse(j['updatedAt'] as String? ?? ''),
  );
}
