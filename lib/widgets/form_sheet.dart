import 'package:flutter/material.dart';

import '../models/field_def.dart';
import '../models/form_template.dart';

/// Groups fields into rows for the paper-form layout.
///
/// * `joinPrev` fields stay on the same row as the field before them.
/// * ID, multi-select, long text and `full` fields take their own row.
/// * Other short fields pair up two per row.
List<List<FieldDef>> layoutRows(List<FieldDef> fields) {
  // 1. Units: a field plus any following joinPrev fields.
  final units = <List<FieldDef>>[];
  for (final f in fields) {
    if (f.layout == FieldLayout.joinPrev && units.isNotEmpty) {
      units.last.add(f);
    } else {
      units.add([f]);
    }
  }
  bool isWide(FieldDef f) =>
      f.layout == FieldLayout.full ||
      f.type == FieldType.id ||
      f.type == FieldType.set ||
      f.type == FieldType.longText;

  // 2. Pair single short units.
  final rows = <List<FieldDef>>[];
  List<FieldDef>? pending;
  for (final u in units) {
    final single = u.length == 1 && !isWide(u.first);
    if (single && pending != null) {
      rows.add([...pending, u.first]);
      pending = null;
    } else if (single) {
      pending = u;
    } else {
      if (pending != null) rows.add(pending);
      pending = null;
      rows.add(u);
    }
  }
  if (pending != null) rows.add(pending);
  return rows;
}

/// Paper-form layout: a bordered table with shaded label cells, like the
/// printed paper form. Scrolls sideways when the window is narrower than
/// [minWidth].
class FormSheet extends StatelessWidget {
  final FormTemplate template;

  /// Fields to show; defaults to all template fields.
  final List<FieldDef>? fields;
  final Widget Function(FieldDef f) cellBuilder;
  final double minWidth;
  const FormSheet({
    super.key,
    required this.template,
    this.fields,
    required this.cellBuilder,
    this.minWidth = 860,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final line = BorderSide(color: cs.outlineVariant, width: 1);
    final rows = layoutRows(fields ?? template.fields);

    Widget label(FieldDef f, {bool tall = false}) => Container(
      width: 96,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      decoration: BoxDecoration(
        color: cs.secondaryContainer.withValues(alpha: 0.55),
        border: Border(right: line),
      ),
      alignment: tall ? Alignment.center : Alignment.centerLeft,
      child: Text.rich(
        TextSpan(
          text: f.label,
          children: [
            if (f.required)
              TextSpan(
                text: ' *',
                style: TextStyle(color: cs.error),
              ),
          ],
        ),
        textAlign: tall ? TextAlign.center : TextAlign.start,
        style: theme.textTheme.titleSmall?.copyWith(
          color: cs.onSecondaryContainer,
          letterSpacing: 1.5,
          height: 1.4,
        ),
      ),
    );

    Widget cell(FieldDef f) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Align(alignment: Alignment.centerLeft, child: cellBuilder(f)),
    );

    final sheet = Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: cs.shadow.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            decoration: BoxDecoration(border: Border(bottom: line)),
            child: Text(
              template.name,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: cs.primary,
              ),
            ),
          ),
          for (var ri = 0; ri < rows.length; ri++)
            DecoratedBox(
              decoration: BoxDecoration(
                border: ri == rows.length - 1 ? null : Border(bottom: line),
              ),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < rows[ri].length; i++) ...[
                      if (i > 0)
                        VerticalDivider(
                          width: 1,
                          thickness: 1,
                          color: line.color,
                        ),
                      label(
                        rows[ri][i],
                        tall: rows[ri][i].type == FieldType.longText,
                      ),
                      Expanded(child: cell(rows[ri][i])),
                    ],
                    // A lone short field keeps half width like the paper form.
                    if (rows[ri].length == 1 &&
                        rows[ri].first.layout != FieldLayout.full &&
                        rows[ri].first.type != FieldType.id &&
                        rows[ri].first.type != FieldType.set &&
                        rows[ri].first.type != FieldType.longText) ...[
                      VerticalDivider(
                        width: 1,
                        thickness: 1,
                        color: line.color,
                      ),
                      const Expanded(child: SizedBox()),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );

    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth >= minWidth) return sheet;
        return Scrollbar(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(width: minWidth, child: sheet),
          ),
        );
      },
    );
  }
}
