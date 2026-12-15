import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app.dart';
import '../models/field_def.dart';
import '../models/form_template.dart';
import '../models/form_record.dart';
import '../services/display.dart';
import '../services/filter.dart';
import '../widgets/filter_bar.dart';
import '../widgets/password_dialog.dart';
import '../widgets/responsive.dart';
import '../widgets/transfer.dart';
import 'record_edit_screen.dart';
import 'template_editor_screen.dart';
import '../l10n/l10n.dart';

class RecordsViewScreen extends StatefulWidget {
  final String templateId;
  const RecordsViewScreen({super.key, required this.templateId});

  @override
  State<RecordsViewScreen> createState() => _RecordsViewScreenState();
}

class _RecordsViewScreenState extends State<RecordsViewScreen> {
  String _keyword = '';
  List<FieldFilter> _filters = [];
  bool _reveal = false;
  int? _sortCol;
  bool _asc = true;
  String? _selectedId;
  final _searchFocus = FocusNode();

  @override
  void dispose() {
    _searchFocus.dispose();
    super.dispose();
  }

  void _openEditor(FormTemplate t, [FormRecord? r]) => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => RecordEditScreen(template: t, record: r),
    ),
  );

  String _sortKey(FieldDef f, FormRecord r) {
    final v = r.values[f.key];
    if (f.type == FieldType.date || f.type == FieldType.time) {
      return v as String? ?? '';
    }
    return rawText(f, v);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final t = state.byId(widget.templateId);
    if (t == null) {
      return Scaffold(body: Center(child: Text(l10n.templateNotFound)));
    }
    final rows = applyFilters(t, _keyword, _filters, roc: state.rocDate);
    if (_sortCol != null && _sortCol! < t.fields.length) {
      final f = t.fields[_sortCol!];
      rows.sort((a, b) {
        final c = _sortKey(f, a).compareTo(_sortKey(f, b));
        return _asc ? c : -c;
      });
    }

    final wide = MediaQuery.sizeOf(context).width >= Bp.xwide;
    FormRecord? selected;
    for (final r in t.records) {
      if (r.id == _selectedId) selected = r;
    }
    const newRec = SingleActivator(LogicalKeyboardKey.keyN, control: true);
    const find = SingleActivator(LogicalKeyboardKey.keyF, control: true);
    return CallbackShortcuts(
      bindings: {
        newRec: () => _openEditor(t),
        const SingleActivator(LogicalKeyboardKey.keyN, meta: true): () =>
            _openEditor(t),
        find: () => _searchFocus.requestFocus(),
        const SingleActivator(LogicalKeyboardKey.keyF, meta: true): () =>
            _searchFocus.requestFocus(),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          appBar: AppBar(
            title: Text(t.name, overflow: TextOverflow.ellipsis),
            actions: [
              IconButton(
                tooltip: _reveal ? l10n.maskPii : l10n.showPii,
                icon: Icon(_reveal ? Icons.visibility_off : Icons.visibility),
                onPressed: () => setState(() => _reveal = !_reveal),
              ),
              PopupMenuButton<String>(
                onSelected: (v) {
                  if (v == 'edit') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TemplateEditorScreen(templateId: t.id),
                      ),
                    );
                  } else if (v == 'export') {
                    exportTemplates(context, [t], t.name);
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'edit',
                    child: Text(l10n.editTemplateFields),
                  ),
                  PopupMenuItem(
                    value: 'export',
                    child: Text(l10n.exportThisTemplate),
                  ),
                ],
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openEditor(t),
            icon: const Icon(Icons.add),
            label: Text(wide ? l10n.fillFormShortcut : l10n.fillForm),
          ),
          body: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Column(
                  children: [
                    FilterBar(
                      searchFocus: _searchFocus,
                      template: t,
                      roc: state.rocDate,
                      onChanged: (v) => setState(() {
                        _keyword = v.$1;
                        _filters = v.$2;
                      }),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          l10n.showingCount(rows.length, t.records.length),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ),
                    Expanded(
                      child: t.records.isEmpty
                          ? Center(child: Text(l10n.noRecords))
                          : DataTable2(
                              minWidth: t.fields.fold<double>(
                                0,
                                (s, f) => s + _width(f.type),
                              ),
                              fixedTopRows: 1,
                              isHorizontalScrollBarVisible: true,
                              isVerticalScrollBarVisible: true,
                              fixedLeftColumns: 1,
                              border: TableBorder.all(
                                color: Theme.of(context).dividerColor,
                                width: 0.5,
                              ),
                              headingRowColor: WidgetStatePropertyAll(
                                Theme.of(
                                  context,
                                ).colorScheme.surfaceContainerHighest,
                              ),
                              columnSpacing: 12,
                              horizontalMargin: 12,
                              dataRowHeight: 48,
                              sortColumnIndex: _sortCol,
                              sortAscending: _asc,
                              showCheckboxColumn: false,
                              columns: [
                                for (var i = 0; i < t.fields.length; i++)
                                  DataColumn2(
                                    size: _size(t.fields[i].type),
                                    label: Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            t.fields[i].label,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        if (t.fields[i].isPii)
                                          const Padding(
                                            padding: EdgeInsets.only(left: 4),
                                            child: Icon(
                                              Icons.shield_outlined,
                                              size: 14,
                                            ),
                                          ),
                                      ],
                                    ),
                                    onSort: (c, asc) => setState(() {
                                      _sortCol = c;
                                      _asc = asc;
                                    }),
                                  ),
                              ],
                              rows: [
                                for (final r in rows)
                                  DataRow2(
                                    selected: wide && r.id == _selectedId,
                                    onTap: wide
                                        ? () =>
                                              setState(() => _selectedId = r.id)
                                        : () => _openEditor(t, r),
                                    onDoubleTap: wide
                                        ? () => _openEditor(t, r)
                                        : null,
                                    cells: [
                                      for (final f in t.fields)
                                        DataCell(
                                          Tooltip(
                                            message:
                                                f.type == FieldType.longText &&
                                                    (_reveal || !f.isPii)
                                                ? displayText(
                                                    f,
                                                    r.values[f.key],
                                                    reveal: _reveal,
                                                    autoDetect:
                                                        state.autoDetectPii,
                                                    roc: state.rocDate,
                                                  )
                                                : '',
                                            child: Text(
                                              displayText(
                                                f,
                                                r.values[f.key],
                                                reveal: _reveal,
                                                autoDetect: state.autoDetectPii,
                                                roc: state.rocDate,
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
              if (wide) ...[
                const VerticalDivider(width: 1),
                SizedBox(
                  width: 380,
                  child: selected == null
                      ? Center(
                          child: Text(
                            l10n.previewHint,
                            textAlign: TextAlign.center,
                          ),
                        )
                      : _preview(context, t, selected),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _preview(BuildContext context, FormTemplate t, FormRecord r) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.recordPreview,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: l10n.delete,
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  if (await confirmDialog(
                    context,
                    l10n.deleteRecord,
                    l10n.confirmDeleteRecord,
                  )) {
                    await state.deleteRecord(t, r.id);
                    setState(() => _selectedId = null);
                  }
                },
              ),
              FilledButton.tonalIcon(
                onPressed: () => _openEditor(t, r),
                icon: const Icon(Icons.edit),
                label: Text(l10n.edit),
              ),
              IconButton(
                tooltip: l10n.close,
                icon: const Icon(Icons.close),
                onPressed: () => setState(() => _selectedId = null),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final f in t.fields)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        f.label,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      SelectableText(() {
                        final s = displayText(
                          f,
                          r.values[f.key],
                          reveal: _reveal,
                          autoDetect: state.autoDetectPii,
                          roc: state.rocDate,
                        );
                        return s.isEmpty ? '—' : s;
                      }()),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  static ColumnSize _size(FieldType t) => switch (t) {
    FieldType.longText || FieldType.set => ColumnSize.L,
    FieldType.id || FieldType.time => ColumnSize.S,
    _ => ColumnSize.M,
  };

  static double _width(FieldType t) => switch (t) {
    FieldType.id => 90,
    FieldType.date => 110,
    FieldType.time => 80,
    FieldType.longText => 320,
    FieldType.set => 240,
    _ => 140,
  };
}
