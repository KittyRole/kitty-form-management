import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../app.dart';
import '../data/app_state.dart';
import '../models/form_template.dart';
import '../services/crypto_service.dart';
import '../services/import_export_service.dart';
import 'password_dialog.dart';
import '../l10n/l10n.dart';

void _snack(BuildContext context, String msg) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

String _safeName(String s) => s.replaceAll(RegExp(r'[\\/:*?"<>|「」\s]+'), '_');

/// Ask whether to export encrypted (.kfm) or as plain JSON.
Future<bool?> _askEncrypt(BuildContext context) => showDialog<bool>(
  context: context,
  builder: (ctx) => SimpleDialog(
    title: Text(l10n.exportFormat),
    children: [
      SimpleDialogOption(
        onPressed: () => Navigator.pop(ctx, true),
        child: ListTile(
          leading: Icon(Icons.lock),
          title: Text(l10n.encryptedExportOption),
          subtitle: Text(l10n.encryptedExportHint),
        ),
      ),
      SimpleDialogOption(
        onPressed: () => Navigator.pop(ctx, false),
        child: ListTile(
          leading: Icon(Icons.lock_open),
          title: Text(l10n.plainExportOption),
          subtitle: Text(l10n.plainExportHint),
        ),
      ),
    ],
  ),
);

/// Export a template's fields only (no records) as plain JSON. No password
/// and no warning: the file holds no personal data.
Future<void> exportTemplateOnly(BuildContext context, FormTemplate t) async {
  final state = AppScope.of(context);
  try {
    final bytes = ImportExportService.exportPlain([state.schemaOnly(t)]);
    final uri = await FilePicker.saveFile(
      dialogTitle: l10n.exportTemplateOnly,
      fileName: '${_safeName(l10n.templateFileName(t.name))}.json',
      mimeType: 'application/json',
      bytes: bytes,
    );
    if (context.mounted && uri != null) _snack(context, l10n.templateExported);
  } catch (e) {
    if (context.mounted) _snack(context, l10n.exportFailed('$e'));
  }
}

Future<void> exportTemplates(
  BuildContext context,
  List<FormTemplate> templates,
  String baseName,
) async {
  if (templates.isEmpty) return _snack(context, l10n.nothingToExport);
  final encrypt = await _askEncrypt(context);
  if (encrypt == null || !context.mounted) return;
  Uint8List bytes;
  try {
    if (encrypt) {
      final pw = await askPassword(
        context,
        title: l10n.setExportPassword,
        confirm: true,
      );
      if (pw == null || !context.mounted) return;
      bytes = await ImportExportService.export(templates, pw);
    } else {
      final ok = await confirmDialog(
        context,
        l10n.plainExport,
        l10n.plainExportWarning,
      );
      if (!ok || !context.mounted) return;
      bytes = ImportExportService.exportPlain(templates);
    }
    final stamp = DateTime.now().toIso8601String().substring(0, 10);
    final uri = await FilePicker.saveFile(
      dialogTitle: encrypt ? l10n.exportEncryptedFile : l10n.exportPlainFile,
      fileName: '${_safeName(baseName)}_$stamp.${encrypt ? 'kfm' : 'json'}',
      mimeType: encrypt ? 'application/octet-stream' : 'application/json',
      bytes: bytes,
    );
    if (context.mounted && uri != null) {
      _snack(context, l10n.exportedCount(templates.length));
    }
  } catch (e) {
    if (context.mounted) _snack(context, l10n.exportFailed('$e'));
  }
}

Future<void> importTemplates(BuildContext context) async {
  final state = AppScope.of(context);
  final file = await FilePicker.pickFile(dialogTitle: l10n.pickImportFile);
  if (file == null || !context.mounted) return;
  final bytes = await file.readAsBytes();
  if (!context.mounted) return;
  List<FormTemplate> list;
  try {
    if (ImportExportService.isEncrypted(bytes)) {
      final pw = await askPassword(context, title: l10n.enterFilePassword);
      if (pw == null || !context.mounted) return;
      list = await ImportExportService.import(bytes, pw);
    } else {
      list = ImportExportService.importPlain(bytes);
      // Template-only files hold no personal data: no warning needed.
      if (list.any((t) => t.records.isNotEmpty)) {
        final ok = await confirmDialog(
          context,
          l10n.plainFile,
          l10n.plainImportWarning,
        );
        if (!ok || !context.mounted) return;
      }
    }
  } on DecryptException catch (e) {
    if (context.mounted) _snack(context, e.message);
    return;
  } catch (e) {
    if (context.mounted) _snack(context, l10n.importFailed('$e'));
    return;
  }
  var count = 0;
  for (final t in list) {
    var mode = ImportMode.overwrite;
    if (state.byId(t.id) != null) {
      if (!context.mounted) return;
      final m = await _askMode(context, t.name);
      if (m == null) continue;
      mode = m;
    }
    await state.importTemplate(t, mode);
    count++;
  }
  if (context.mounted) _snack(context, l10n.importedCount(count));
}

Future<ImportMode?> _askMode(BuildContext context, String name) =>
    showDialog<ImportMode>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.templateExists),
        content: Text(l10n.templateExistsPrompt(name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.skip),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, ImportMode.merge),
            child: Text(l10n.mergeRecords),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, ImportMode.asNew),
            child: Text(l10n.saveAsNew),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ImportMode.overwrite),
            child: Text(l10n.overwrite),
          ),
        ],
      ),
    );
