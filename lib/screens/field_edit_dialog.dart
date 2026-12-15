import 'package:flutter/material.dart';

import '../models/field_def.dart';
import '../widgets/password_dialog.dart';
import '../l10n/l10n.dart';

Future<FieldDef?> showFieldEditDialog(
  BuildContext context,
  FieldDef field, {
  required bool isNew,
  required bool hasRecords,
  required Set<String> takenLabels,
}) => showDialog<FieldDef>(
  context: context,
  builder: (_) => _FieldEditDialog(
    field: field,
    isNew: isNew,
    hasRecords: hasRecords,
    takenLabels: takenLabels,
  ),
);

class _FieldEditDialog extends StatefulWidget {
  final FieldDef field;
  final bool isNew;
  final bool hasRecords;
  final Set<String> takenLabels;
  const _FieldEditDialog({
    required this.field,
    required this.isNew,
    required this.hasRecords,
    required this.takenLabels,
  });

  @override
  State<_FieldEditDialog> createState() => _FieldEditDialogState();
}

class _FieldEditDialogState extends State<_FieldEditDialog> {
  late final FieldDef f = widget.field;
  late final FieldType _origType = widget.field.type;
  late final _label = TextEditingController(text: f.label);
  final _opt = TextEditingController();
  String? _err;

  void _addOption() {
    final v = _opt.text.trim();
    if (v.isEmpty || f.options.contains(v) || v == otherOption) return;
    setState(() {
      f.options.add(v);
      _opt.clear();
    });
  }

  Future<void> _ok() async {
    final label = _label.text.trim();
    if (label.isEmpty) return setState(() => _err = l10n.enterFieldName);
    if (widget.takenLabels.contains(label)) {
      return setState(() => _err = l10n.duplicateFieldName);
    }
    if (f.type.isChoice && f.options.isEmpty && !f.allowOther) {
      return setState(() => _err = l10n.addAtLeastOneOption);
    }
    if (!widget.isNew && widget.hasRecords && f.type != _origType) {
      final ok = await confirmDialog(
        context,
        l10n.changeFieldType,
        l10n.changeTypeWarning,
      );
      if (!ok) return;
    }
    f.label = label;
    if (!f.type.isChoice) {
      f.options = [];
      f.allowOther = false;
    }
    if (mounted) Navigator.pop(context, f);
  }

  @override
  Widget build(BuildContext context) {
    final types = FieldType.values.where((t) => t != FieldType.id).toList();
    return AlertDialog(
      title: Text(widget.isNew ? l10n.addField : l10n.editField),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _label,
                autofocus: true,
                decoration: InputDecoration(labelText: l10n.fieldName),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<FieldType>(
                initialValue: f.type,
                decoration: InputDecoration(labelText: l10n.fieldType),
                items: [
                  for (final t in types)
                    DropdownMenuItem(value: t, child: Text(t.label)),
                ],
                onChanged: (t) => setState(() => f.type = t!),
              ),
              if (f.type.isChoice) ...[
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final o in f.options)
                        InputChip(
                          label: Text(o),
                          onDeleted: () => setState(() => f.options.remove(o)),
                        ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _opt,
                        decoration: InputDecoration(labelText: l10n.addOption),
                        onSubmitted: (_) => _addOption(),
                      ),
                    ),
                    IconButton(
                      onPressed: _addOption,
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.allowOther),
                  value: f.allowOther,
                  onChanged: (v) => setState(() => f.allowOther = v!),
                ),
              ],
              if (f.type == FieldType.text || f.type == FieldType.longText)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.piiFieldOption),
                  value: f.isPii,
                  onChanged: (v) => setState(() => f.isPii = v!),
                ),
              const SizedBox(height: 12),
              DropdownButtonFormField<FieldLayout>(
                initialValue: f.layout,
                decoration: InputDecoration(labelText: l10n.formLayout),
                items: [
                  for (final l in FieldLayout.values)
                    DropdownMenuItem(value: l, child: Text(l.label)),
                ],
                onChanged: (l) => setState(() => f.layout = l!),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.required),
                value: f.required,
                onChanged: (v) => setState(() => f.required = v!),
              ),
              if (_err != null)
                Text(
                  _err!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _ok, child: Text(l10n.ok)),
      ],
    );
  }
}
