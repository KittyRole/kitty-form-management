import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../app.dart';
import '../models/field_def.dart';
import '../models/form_template.dart';
import '../widgets/password_dialog.dart';
import '../widgets/transfer.dart';
import 'field_edit_dialog.dart';
import '../l10n/l10n.dart';

class TemplateEditorScreen extends StatefulWidget {
  final String templateId;
  const TemplateEditorScreen({super.key, required this.templateId});

  @override
  State<TemplateEditorScreen> createState() => _TemplateEditorScreenState();
}

class _TemplateEditorScreenState extends State<TemplateEditorScreen> {
  FormTemplate? _t;
  late TextEditingController _name;
  bool _dirty = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_t == null) {
      final orig = AppScope.of(context).byId(widget.templateId);
      if (orig != null) {
        _t = FormTemplate.fromJson(orig.toJson());
        _name = TextEditingController(text: _t!.name);
      }
    }
  }

  Future<void> _save() async {
    final state = AppScope.of(context);
    final t = _t!;
    t.name = _name.text.trim().isEmpty ? t.name : _name.text.trim();
    // Keep records that may have been added since editing began.
    final live = state.byId(t.id);
    if (live != null) {
      t.records = live.records;
      t.nextSerial = live.nextSerial;
    }
    await state.saveTemplate(t);
    _dirty = false;
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.templateSaved)));
      Navigator.pop(context);
    }
  }

  Future<void> _editField([int? index]) async {
    final t = _t!;
    final existing = index == null ? null : t.fields[index];
    final result = await showFieldEditDialog(
      context,
      existing?.copy() ??
          FieldDef(
            key: const Uuid().v4().substring(0, 8),
            label: '',
            type: FieldType.text,
          ),
      isNew: existing == null,
      hasRecords: t.records.isNotEmpty,
      takenLabels: t.fields
          .where((f) => f != existing)
          .map((f) => f.label)
          .toSet(),
    );
    if (result == null) return;
    setState(() {
      _dirty = true;
      if (index == null) {
        t.fields.add(result);
      } else {
        t.fields[index] = result;
      }
    });
  }

  Future<void> _deleteField(int i) async {
    final f = _t!.fields[i];
    if (!await confirmDialog(
      context,
      l10n.deleteField,
      l10n.confirmDeleteField(f.label),
    )) {
      return;
    }
    setState(() {
      _dirty = true;
      _t!.fields.removeAt(i);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = _t;
    if (t == null) {
      return Scaffold(body: Center(child: Text(l10n.templateNotFound)));
    }
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await confirmDialog(
              context,
              l10n.discardChanges,
              l10n.templateUnsaved,
            ) &&
            context.mounted) {
          _dirty = false;
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.editTemplate),
          actions: [
            IconButton(
              tooltip: l10n.exportTemplateOnly,
              icon: const Icon(Icons.ios_share),
              onPressed: () {
                final live = AppScope.of(context).byId(t.id);
                if (_dirty || live == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.saveBeforeExport)),
                  );
                  return;
                }
                exportTemplateOnly(context, live);
              },
            ),
            IconButton(
              tooltip: l10n.save,
              onPressed: _save,
              icon: const Icon(Icons.save),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _editField(),
          icon: const Icon(Icons.add),
          label: Text(l10n.addField),
        ),
        body: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    controller: _name,
                    decoration: InputDecoration(
                      labelText: l10n.templateName,
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (_) => _dirty = true,
                  ),
                ),
                Expanded(
                  child: ReorderableListView.builder(
                    padding: const EdgeInsets.only(bottom: 88),
                    buildDefaultDragHandles: false,
                    itemCount: t.fields.length,
                    onReorderItem: (a, b) => setState(() {
                      _dirty = true;
                      t.fields.insert(b, t.fields.removeAt(a));
                    }),
                    itemBuilder: (context, i) {
                      final f = t.fields[i];
                      final details = [
                        f.type.label,
                        if (f.type.isChoice)
                          '${f.options.join('、')}${f.allowOther ? '、${l10n.other}…' : ''}',
                        if (f.isPii) l10n.pii,
                        if (f.required) l10n.required,
                        if (f.layout != FieldLayout.auto) f.layout.label,
                      ].join(' · ');
                      return ListTile(
                        key: ValueKey(f.key),
                        leading: ReorderableDragStartListener(
                          index: i,
                          child: const Icon(Icons.drag_indicator),
                        ),
                        title: Text(f.label),
                        subtitle: Text(
                          details,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: f.locked ? null : () => _editField(i),
                        trailing: f.locked
                            ? Tooltip(
                                message: l10n.idLocked,
                                child: Icon(Icons.lock_outline),
                              )
                            : IconButton(
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => _deleteField(i),
                              ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
