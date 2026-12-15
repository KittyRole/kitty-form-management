import 'package:flutter/material.dart';

import '../models/field_def.dart';
import '../models/form_template.dart';
import '../services/filter.dart';
import 'date_input.dart';
import '../l10n/l10n.dart';

class FilterBar extends StatefulWidget {
  final FormTemplate template;
  final bool roc;
  final ValueChanged<(String, List<FieldFilter>)> onChanged;
  final FocusNode? searchFocus;
  const FilterBar({
    super.key,
    required this.template,
    required this.roc,
    required this.onChanged,
    this.searchFocus,
  });

  @override
  State<FilterBar> createState() => _FilterBarState();
}

class _FilterBarState extends State<FilterBar> {
  final _kw = TextEditingController();
  final List<FieldFilter> _filters = [];

  void _emit() => widget.onChanged((_kw.text, List.of(_filters)));

  FieldDef? _field(String key) {
    for (final f in widget.template.fields) {
      if (f.key == key) return f;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _kw,
                  focusNode: widget.searchFocus,
                  decoration: InputDecoration(
                    isDense: true,
                    prefixIcon: const Icon(Icons.search),
                    hintText: l10n.searchHint,
                    border: const OutlineInputBorder(),
                    suffixIcon: _kw.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _kw.clear();
                              setState(() {});
                              _emit();
                            },
                          ),
                  ),
                  onChanged: (_) {
                    setState(() {});
                    _emit();
                  },
                ),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<String>(
                tooltip: l10n.addFilter,
                onSelected: (k) {
                  setState(() => _filters.add(FieldFilter(k)));
                },
                itemBuilder: (_) => [
                  for (final f in widget.template.fields)
                    PopupMenuItem(value: f.key, child: Text(f.label)),
                ],
                child: Chip(
                  avatar: Icon(Icons.filter_alt, size: 18),
                  label: Text(l10n.filter),
                ),
              ),
              if (_filters.isNotEmpty)
                IconButton(
                  tooltip: l10n.clearFilters,
                  onPressed: () {
                    setState(() => _filters.clear());
                    _emit();
                  },
                  icon: const Icon(Icons.filter_alt_off),
                ),
            ],
          ),
          if (_filters.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: LayoutBuilder(
                builder: (context, c) {
                  final w = c.maxWidth >= 900
                      ? (c.maxWidth - 8 * 2) / 3
                      : c.maxWidth >= 600
                      ? (c.maxWidth - 8) / 2
                      : c.maxWidth;
                  return Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final ff in _filters)
                        if (_field(ff.fieldKey) case final f?)
                          SizedBox(
                            width: w,
                            child: Card.outlined(
                              margin: EdgeInsets.zero,
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(10, 4, 0, 8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            f.label,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(
                                              context,
                                            ).textTheme.labelLarge,
                                          ),
                                        ),
                                        IconButton(
                                          visualDensity: VisualDensity.compact,
                                          icon: const Icon(
                                            Icons.close,
                                            size: 18,
                                          ),
                                          onPressed: () {
                                            setState(() => _filters.remove(ff));
                                            _emit();
                                          },
                                        ),
                                      ],
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(right: 10),
                                      child: _editor(f, ff),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                    ],
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _editor(FieldDef f, FieldFilter ff) {
    switch (f.type) {
      case FieldType.date:
        return Row(
          children: [
            Expanded(
              child: DateInput(
                label: l10n.dateFrom,
                value: ff.from,
                roc: widget.roc,
                dense: true,
                onChanged: (v) {
                  ff.from = v;
                  _emit();
                },
              ),
            ),
            const Padding(padding: EdgeInsets.all(8), child: Text('～')),
            Expanded(
              child: DateInput(
                label: l10n.dateTo,
                value: ff.to,
                roc: widget.roc,
                dense: true,
                onChanged: (v) {
                  ff.to = v;
                  _emit();
                },
              ),
            ),
          ],
        );
      case FieldType.list:
      case FieldType.set:
        return Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            for (final o in [...f.options, if (f.allowOther) otherOption])
              FilterChip(
                label: Text(optionLabel(o)),
                selected: ff.options.contains(o),
                onSelected: (s) {
                  setState(() => s ? ff.options.add(o) : ff.options.remove(o));
                  _emit();
                },
              ),
          ],
        );
      default:
        return TextFormField(
          initialValue: ff.text,
          decoration: InputDecoration(
            isDense: true,
            hintText: l10n.contains,
            border: OutlineInputBorder(),
          ),
          onChanged: (v) {
            ff.text = v;
            _emit();
          },
        );
    }
  }
}
