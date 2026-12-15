import 'package:flutter/material.dart';

import '../models/field_def.dart';
import 'date_input.dart';
import '../l10n/l10n.dart';

/// Editor widget for one field value.
///
/// [bare] drops the label and outline so the input can sit inside a
/// paper-form style cell (see FormSheet).
class FieldInput extends StatelessWidget {
  final FieldDef field;
  final dynamic value;
  final bool roc;
  final bool bare;
  final ValueChanged<dynamic> onChanged;

  const FieldInput({
    super.key,
    required this.field,
    required this.value,
    required this.roc,
    required this.onChanged,
    this.bare = false,
  });

  String get _label => field.required ? '${field.label} *' : field.label;

  InputDecoration _deco({Widget? suffix, String? hint}) => bare
      ? InputDecoration(
          isDense: true,
          border: InputBorder.none,
          hintText: hint,
          suffixIcon: suffix,
        )
      : InputDecoration(
          labelText: _label,
          border: const OutlineInputBorder(),
          hintText: hint,
          suffixIcon: suffix,
        );

  @override
  Widget build(BuildContext context) {
    switch (field.type) {
      case FieldType.id:
        final text = (value as String?)?.isNotEmpty == true
            ? value as String
            : l10n.idAfterSave;
        return bare
            ? Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(text),
              )
            : InputDecorator(decoration: _deco(), child: Text(text));
      case FieldType.text:
      case FieldType.longText:
        final long = field.type == FieldType.longText;
        return TextFormField(
          initialValue: value as String? ?? '',
          minLines: long ? (bare ? 12 : 4) : 1,
          maxLines: long ? (bare ? null : 12) : 1,
          decoration: _deco(
            suffix: field.isPii
                ? Tooltip(
                    message: l10n.piiField,
                    child: Icon(Icons.shield_outlined),
                  )
                : null,
          ),
          validator: (v) =>
              field.required && (v ?? '').trim().isEmpty ? l10n.required : null,
          onChanged: onChanged,
        );
      case FieldType.date:
        return DateInput(
          label: _label,
          value: value as String?,
          roc: roc,
          bare: bare,
          requiredField: field.required,
          onChanged: onChanged,
        );
      case FieldType.time:
        return _TimeInput(
          deco: _deco,
          value: value as String?,
          onChanged: onChanged,
        );
      case FieldType.list:
      case FieldType.set:
        return _ChoiceInput(
          field: field,
          value: ChoiceValue.from(value),
          label: _label,
          bare: bare,
          onChanged: (c) => onChanged(c.toJson()),
        );
    }
  }
}

class _TimeInput extends StatelessWidget {
  final InputDecoration Function({Widget? suffix, String? hint}) deco;
  final String? value;
  final ValueChanged<dynamic> onChanged;
  const _TimeInput({required this.deco, this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final parts = (value ?? '').split(':');
        final init = parts.length == 2
            ? TimeOfDay(
                hour: int.tryParse(parts[0]) ?? 0,
                minute: int.tryParse(parts[1]) ?? 0,
              )
            : TimeOfDay.now();
        final t = await showTimePicker(context: context, initialTime: init);
        if (t != null) {
          onChanged(
            '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}',
          );
        }
      },
      child: InputDecorator(
        decoration: deco(
          suffix: (value ?? '').isEmpty
              ? const Icon(Icons.schedule)
              : IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () => onChanged(null),
                ),
        ),
        child: Text(value ?? ''),
      ),
    );
  }
}

class _ChoiceInput extends StatelessWidget {
  final FieldDef field;
  final ChoiceValue value;
  final String label;
  final bool bare;
  final ValueChanged<ChoiceValue> onChanged;
  const _ChoiceInput({
    required this.field,
    required this.value,
    required this.label,
    required this.bare,
    required this.onChanged,
  });

  void _toggle(List<String> opts, String o, bool sel) {
    List<String> next;
    if (field.type == FieldType.set) {
      next = [...value.selected]..remove(o);
      if (sel) next.add(o);
      next.sort((a, b) => opts.indexOf(a).compareTo(opts.indexOf(b)));
    } else {
      next = sel ? [o] : [];
    }
    onChanged(ChoiceValue(next, next.contains(otherOption) ? value.other : ''));
  }

  @override
  Widget build(BuildContext context) {
    final opts = [...field.options, if (field.allowOther) otherOption];
    final otherSelected = value.selected.contains(otherOption);
    return FormField<ChoiceValue>(
      initialValue: value,
      validator: (_) => field.required && value.isEmpty ? l10n.required : null,
      builder: (state) {
        if (bare) return _paper(context, opts, otherSelected, state.errorText);
        return InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
            errorText: state.errorText,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final o in opts)
                    FilterChip(
                      label: Text(optionLabel(o)),
                      selected: value.selected.contains(o),
                      onSelected: (sel) => _toggle(opts, o, sel),
                    ),
                ],
              ),
              if (otherSelected)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: TextFormField(
                    initialValue: value.other,
                    decoration: InputDecoration(
                      labelText: l10n.otherDescribe,
                      isDense: true,
                    ),
                    onChanged: (s) => onChanged(ChoiceValue(value.selected, s)),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  /// Checkbox layout like the printed form: □選項 □選項 □其他：______
  Widget _paper(
    BuildContext context,
    List<String> opts,
    bool otherSelected,
    String? error,
  ) {
    Widget box(String o) => InkWell(
      onTap: () => _toggle(opts, o, !value.selected.contains(o)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Checkbox(
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            value: value.selected.contains(o),
            onChanged: (sel) => _toggle(opts, o, sel ?? false),
          ),
          Text(o == otherOption ? '${l10n.other}：' : o),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final o in field.options) box(o),
            if (field.allowOther)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  box(otherOption),
                  SizedBox(
                    width: 240,
                    child: TextFormField(
                      initialValue: value.other,
                      enabled: otherSelected,
                      decoration: const InputDecoration(isDense: true),
                      onChanged: (s) =>
                          onChanged(ChoiceValue(value.selected, s)),
                    ),
                  ),
                ],
              ),
          ],
        ),
        if (error != null)
          Text(
            error,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
      ],
    );
  }
}
