import 'package:flutter/material.dart';
import '../l10n/l10n.dart';

/// Ask for a password. [confirm] asks twice (used for export).
Future<String?> askPassword(
  BuildContext context, {
  required String title,
  bool confirm = false,
}) {
  final a = TextEditingController();
  final b = TextEditingController();
  String? err;
  return showDialog<String>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) {
        void ok() {
          if (a.text.isEmpty) return setS(() => err = l10n.enterPassword);
          if (confirm && a.text.length < 6) {
            return setS(() => err = l10n.passwordTooShort);
          }
          if (confirm && a.text != b.text) {
            return setS(() => err = l10n.passwordsMismatch);
          }
          Navigator.pop(ctx, a.text);
        }

        return AlertDialog(
          title: Text(title),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: a,
                  obscureText: true,
                  keyboardType: TextInputType.visiblePassword,
                  autocorrect: false,
                  enableSuggestions: false,
                  enableIMEPersonalizedLearning: false,
                  smartDashesType: SmartDashesType.disabled,
                  smartQuotesType: SmartQuotesType.disabled,
                  autofocus: true,
                  decoration: InputDecoration(labelText: l10n.password),
                  onSubmitted: (_) => confirm ? null : ok(),
                ),
                if (confirm)
                  TextField(
                    controller: b,
                    obscureText: true,
                    keyboardType: TextInputType.visiblePassword,
                    autocorrect: false,
                    enableSuggestions: false,
                    enableIMEPersonalizedLearning: false,
                    smartDashesType: SmartDashesType.disabled,
                    smartQuotesType: SmartQuotesType.disabled,
                    decoration: InputDecoration(labelText: l10n.repeatPassword),
                    onSubmitted: (_) => ok(),
                  ),
                if (err != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      err!,
                      style: TextStyle(color: Theme.of(ctx).colorScheme.error),
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.cancel),
            ),
            FilledButton(onPressed: ok, child: Text(l10n.ok)),
          ],
        );
      },
    ),
  );
}

Future<bool> confirmDialog(
  BuildContext context,
  String title,
  String msg,
) async =>
    await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(msg),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.ok),
          ),
        ],
      ),
    ) ??
    false;
