import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app.dart';
import '../models/field_def.dart';
import '../services/roc_date.dart';
import '../models/form_record.dart';
import '../models/form_template.dart';
import '../widgets/field_input.dart';
import '../widgets/form_sheet.dart';
import '../widgets/password_dialog.dart';
import '../widgets/responsive.dart';
import '../l10n/l10n.dart';

class RecordEditScreen extends StatefulWidget {
  final FormTemplate template;
  final FormRecord? record;
  const RecordEditScreen({super.key, required this.template, this.record});

  @override
  State<RecordEditScreen> createState() => _RecordEditScreenState();
}

class _RecordEditScreenState extends State<RecordEditScreen> {
  final _form = GlobalKey<FormState>();
  late FormRecord _rec;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    _rec = widget.record != null
        ? FormRecord.fromJson(widget.record!.toJson())
        : FormRecord(id: '', values: _defaults());
  }

  /// New records start with today's date and the current time.
  Map<String, dynamic> _defaults() {
    final now = DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    return {
      for (final f in widget.template.fields)
        if (f.type == FieldType.date)
          f.key: RocDate.isoOf(now)
        else if (f.type == FieldType.time)
          f.key: '${two(now.hour)}:${two(now.minute)}',
    };
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final state = AppScope.of(context);
    if (_rec.id.isEmpty) {
      _rec = FormRecord(id: state.newRecord().id, values: _rec.values);
    }
    await state.upsertRecord(widget.template, _rec);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    if (!await confirmDialog(
      context,
      l10n.deleteRecord,
      l10n.confirmDeleteRecord,
    )) {
      return;
    }
    if (!mounted) return;
    await AppScope.of(context).deleteRecord(widget.template, _rec.id);
    if (mounted) Navigator.pop(context);
  }

  Widget _input(FieldDef f, bool roc, {bool bare = false}) => FieldInput(
    field: f,
    value: _rec.values[f.key],
    roc: roc,
    bare: bare,
    onChanged: (v) => setState(() {
      _dirty = true;
      if (v == null) {
        _rec.values.remove(f.key);
      } else {
        _rec.values[f.key] = v;
      }
    }),
  );

  /// The record's ID for the title bar, or null if the template has no ID
  /// field. New records show a placeholder until saved.
  String? _idText() {
    final idf = widget.template.idField;
    if (idf == null) return null;
    final v = _rec.values[idf.key] as String?;
    return (v == null || v.isEmpty) ? l10n.idAfterSave : v;
  }

  @override
  Widget build(BuildContext context) {
    final roc = AppScope.of(context).rocDate;
    final showId = AppScope.of(context).showIdInForm;
    final fields = widget.template.fields
        .where((f) => showId || f.type != FieldType.id)
        .toList();
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await confirmDialog(
              context,
              l10n.discardChanges,
              l10n.unsavedLeave,
            ) &&
            context.mounted) {
          _dirty = false;
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              Flexible(
                child: Text(
                  widget.record == null ? l10n.fillForm : l10n.editRecord,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (_idText() case final id?) ...[
                const SizedBox(width: 12),
                Chip(
                  key: const Key('recordIdChip'),
                  avatar: const Icon(Icons.tag, size: 16),
                  label: Text(id),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ],
          ),
          actions: [
            if (widget.record != null)
              IconButton(
                tooltip: l10n.delete,
                onPressed: _delete,
                icon: const Icon(Icons.delete),
              ),
            IconButton(
              tooltip: l10n.save,
              onPressed: _save,
              icon: const Icon(Icons.save),
            ),
          ],
        ),
        body: CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.keyS, control: true):
                _save,
            const SingleActivator(LogicalKeyboardKey.keyS, meta: true): _save,
          },
          child: Focus(
            autofocus: true,
            child: Form(
              key: _form,
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      LayoutBuilder(
                        builder: (context, c) => c.maxWidth >= 760
                            ? FormSheet(
                                template: widget.template,
                                fields: fields,
                                cellBuilder: (f) => _input(f, roc, bare: true),
                              )
                            : ResponsiveFormGrid(
                                fullWidth: {
                                  for (var i = 0; i < fields.length; i++)
                                    if (fields[i].type == FieldType.longText ||
                                        fields[i].type.isChoice)
                                      i,
                                },
                                children: [
                                  for (final f in fields) _input(f, roc),
                                ],
                              ),
                      ),
                      const SizedBox(height: 24),
                      Align(
                        alignment: Alignment.centerRight,
                        child: FilledButton.icon(
                          onPressed: _save,
                          icon: const Icon(Icons.save),
                          label: Text(l10n.saveShortcut),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
