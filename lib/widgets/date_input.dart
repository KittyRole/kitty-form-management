import 'package:flutter/material.dart';

import '../services/roc_date.dart';
import '../l10n/l10n.dart';

/// Date text field (民國 or 西元) with a calendar picker. Value is ISO.
class DateInput extends StatefulWidget {
  final String label;
  final String? value;
  final bool roc;
  final ValueChanged<String?> onChanged;
  final bool requiredField;
  final bool dense;
  final bool bare;

  const DateInput({
    super.key,
    required this.label,
    required this.value,
    required this.roc,
    required this.onChanged,
    this.requiredField = false,
    this.dense = false,
    this.bare = false,
  });

  @override
  State<DateInput> createState() => _DateInputState();
}

class _DateInputState extends State<DateInput> {
  late final _c = TextEditingController(
    text: RocDate.format(widget.value, roc: widget.roc),
  );
  String? _error;

  @override
  void didUpdateWidget(DateInput old) {
    super.didUpdateWidget(old);
    final cur = RocDate.parse(_c.text);
    if (old.roc != widget.roc || cur != widget.value) {
      _c.text = RocDate.format(widget.value, roc: widget.roc);
    }
  }

  void _onText(String s) {
    if (s.trim().isEmpty) {
      setState(() => _error = null);
      widget.onChanged(null);
      return;
    }
    final iso = RocDate.parse(s);
    setState(() => _error = iso == null ? l10n.invalidFormat : null);
    if (iso != null) widget.onChanged(iso);
  }

  Future<void> _pick() async {
    final init = DateTime.tryParse(widget.value ?? '') ?? DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: init,
      firstDate: DateTime(1912),
      lastDate: DateTime(2200),
    );
    if (d == null) return;
    final iso = RocDate.isoOf(d);
    _c.text = RocDate.format(iso, roc: widget.roc);
    setState(() => _error = null);
    widget.onChanged(iso);
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: _c,
      onChanged: _onText,
      validator: (_) {
        if (_error != null) return _error;
        if (widget.requiredField && widget.value == null) return l10n.required;
        return null;
      },
      decoration: InputDecoration(
        isDense: widget.dense || widget.bare,
        labelText: widget.bare ? null : widget.label,
        hintText: widget.roc ? l10n.rocDateHint : 'yyyy-mm-dd',
        errorText: _error,
        border: widget.bare ? InputBorder.none : const OutlineInputBorder(),
        suffixIcon: IconButton(
          icon: const Icon(Icons.calendar_month),
          onPressed: _pick,
        ),
      ),
    );
  }
}
