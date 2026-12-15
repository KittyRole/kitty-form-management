class FormRecord {
  String id;
  Map<String, dynamic> values;
  DateTime createdAt;
  DateTime updatedAt;

  FormRecord({
    required this.id,
    Map<String, dynamic>? values,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : values = values ?? {},
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'id': id,
    'values': values,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory FormRecord.fromJson(Map<String, dynamic> j) => FormRecord(
    id: j['id'] as String,
    values: (j['values'] as Map? ?? {}).cast<String, dynamic>(),
    createdAt: DateTime.tryParse(j['createdAt'] as String? ?? ''),
    updatedAt: DateTime.tryParse(j['updatedAt'] as String? ?? ''),
  );
}
