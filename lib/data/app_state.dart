import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/field_def.dart';
import '../models/form_record.dart';
import '../models/form_template.dart';
import 'seed_templates.dart' show idFieldDef;
import 'storage_repository.dart';
import '../l10n/l10n.dart';

enum ImportMode { overwrite, asNew, merge }

class AppState extends ChangeNotifier {
  final StorageRepository repo;
  List<FormTemplate> templates = [];
  bool autoDetectPii = true;
  int autoLockMinutes = 10;
  bool rocDate = true;
  bool showIdInForm = false;
  bool autoCheckUpdates = true;

  /// 'zh', 'en', or null to follow the system language.
  String? localeCode;
  ThemeMode themeMode = ThemeMode.system;

  AppState(this.repo);

  static const _uuid = Uuid();

  Future<void> load() async {
    templates = await repo.loadAll();
    final s = await repo.loadSettings();
    autoDetectPii = s['autoDetectPii'] as bool? ?? true;
    autoLockMinutes = s['autoLockMinutes'] as int? ?? 10;
    rocDate = s['rocDate'] as bool? ?? true;
    showIdInForm = s['showIdInForm'] as bool? ?? false;
    autoCheckUpdates = s['autoCheckUpdates'] as bool? ?? true;
    localeCode = s['locale'] as String?;
    themeMode =
        ThemeMode.values.asNameMap()[s['themeMode']] ?? ThemeMode.system;
    if (s['layoutMigrated'] != true) {
      await _migrateLayout();
      await _saveSettings();
    }
    notifyListeners();
  }

  /// Older sample templates had no layout info: keep 系/所+年級 and
  /// 日期+時間 on one row.
  Future<void> _migrateLayout() async {
    for (final t in templates) {
      var changed = false;
      for (var i = 1; i < t.fields.length; i++) {
        final prev = t.fields[i - 1].key, cur = t.fields[i];
        if (cur.layout == FieldLayout.auto &&
            ((prev == 'dept' && cur.key == 'grade') ||
                (prev == 'date' && cur.key == 'time'))) {
          cur.layout = FieldLayout.joinPrev;
          changed = true;
        }
      }
      if (changed) await repo.save(t);
    }
  }

  void lock() {
    repo.lock();
    templates = [];
    notifyListeners();
  }

  Future<void> _saveSettings() => repo.saveSettings({
    'autoDetectPii': autoDetectPii,
    'autoLockMinutes': autoLockMinutes,
    'rocDate': rocDate,
    'showIdInForm': showIdInForm,
    'autoCheckUpdates': autoCheckUpdates,
    'locale': localeCode,
    'layoutMigrated': true,
    'themeMode': themeMode.name,
  });

  Future<void> setSettings({
    ThemeMode? theme,
    bool? showId,
    bool? autoUpdate,
    bool? autoDetect,
    int? lockMinutes,
    bool? roc,
  }) async {
    if (roc != null) rocDate = roc;
    if (showId != null) showIdInForm = showId;
    if (autoUpdate != null) autoCheckUpdates = autoUpdate;
    if (theme != null) themeMode = theme;
    if (autoDetect != null) autoDetectPii = autoDetect;
    if (lockMinutes != null) autoLockMinutes = lockMinutes;
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setLocale(String? code) async {
    localeCode = code;
    notifyListeners();
    await _saveSettings();
  }

  FormTemplate? byId(String id) {
    for (final t in templates) {
      if (t.id == id) return t;
    }
    return null;
  }

  Future<void> saveTemplate(FormTemplate t) async {
    t.updatedAt = DateTime.now();
    final i = templates.indexWhere((e) => e.id == t.id);
    if (i < 0) {
      templates.add(t);
    } else {
      templates[i] = t;
    }
    await repo.save(t);
    notifyListeners();
  }

  FormTemplate newTemplate(String name) =>
      FormTemplate(id: _uuid.v4(), name: name, fields: [idFieldDef()]);

  Future<void> deleteTemplate(String id) async {
    templates.removeWhere((t) => t.id == id);
    await repo.delete(id);
    notifyListeners();
  }

  Future<FormTemplate> duplicate(FormTemplate t) async {
    final c = FormTemplate.fromJson(t.toJson())
      ..id = _uuid.v4()
      ..name = l10n.copyName(t.name)
      ..records = []
      ..nextSerial = 1
      ..createdAt = DateTime.now();
    await saveTemplate(c);
    return c;
  }

  /// Copy of [t] with fields only (no records), for sharing a blank
  /// template. Gets a new id so importing it never overwrites the original.
  FormTemplate schemaOnly(FormTemplate t) => FormTemplate.fromJson(t.toJson())
    ..id = _uuid.v4()
    ..records = []
    ..nextSerial = 1;

  Future<void> upsertRecord(FormTemplate t, FormRecord r) async {
    final idf = t.idField;
    if (idf != null && (r.values[idf.key] as String? ?? '').isEmpty) {
      r.values[idf.key] = t.takeSerial();
    }
    r.updatedAt = DateTime.now();
    final i = t.records.indexWhere((e) => e.id == r.id);
    if (i < 0) {
      t.records.add(r);
    } else {
      t.records[i] = r;
    }
    await saveTemplate(t);
  }

  FormRecord newRecord() => FormRecord(id: _uuid.v4());

  Future<void> deleteRecord(FormTemplate t, String recordId) async {
    t.records.removeWhere((r) => r.id == recordId);
    await saveTemplate(t);
  }

  Future<void> importTemplate(FormTemplate t, ImportMode mode) async {
    final existing = byId(t.id);
    if (existing == null || mode == ImportMode.overwrite) {
      await saveTemplate(t);
    } else if (mode == ImportMode.asNew) {
      t
        ..id = _uuid.v4()
        ..name = l10n.importedName(t.name);
      await saveTemplate(t);
    } else {
      final ids = existing.records.map((r) => r.id).toSet();
      for (final r in t.records) {
        if (ids.contains(r.id)) {
          existing.records[existing.records.indexWhere((e) => e.id == r.id)] =
              r;
        } else {
          existing.records.add(r);
        }
      }
      if (t.nextSerial > existing.nextSerial) {
        existing.nextSerial = t.nextSerial;
      }
      await saveTemplate(existing);
    }
  }
}
