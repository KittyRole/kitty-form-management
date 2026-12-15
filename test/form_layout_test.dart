import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'fixtures.dart';
import 'package:kitty_form_management/models/field_def.dart';
import 'package:kitty_form_management/models/form_record.dart';
import 'package:kitty_form_management/services/crypto_service.dart';
import 'package:kitty_form_management/services/import_export_service.dart';
import 'package:kitty_form_management/widgets/form_sheet.dart';

void main() {
  test('rows: id full width, joinPrev pairs, wide fields alone', () {
    final rows = layoutRows(
      sampleTemplate().fields,
    ).map((r) => r.map((f) => f.key).toList()).toList();
    expect(rows, [
      ['id'],
      ['school', 'recorder'],
      ['name'],
      ['dept', 'grade'],
      ['date', 'time'],
      ['method', 'target'],
      ['focus'],
      ['type'],
      ['notes'],
    ]);
  });

  test('joinPrev keeps pairs together even with odd ordering', () {
    FieldDef f(String k, [FieldLayout l = FieldLayout.auto]) =>
        FieldDef(key: k, label: k, type: FieldType.text, layout: l);
    final rows = layoutRows([
      f('a'),
      f('dept'),
      f('grade', FieldLayout.joinPrev),
      f('b'),
      f('c', FieldLayout.full),
    ]).map((r) => r.map((x) => x.key).toList()).toList();
    expect(rows, [
      ['a'],
      ['dept', 'grade'],
      ['b'],
      ['c'],
    ]);
  });

  test('plain export roundtrip and auto-detect', () async {
    final t = sampleTemplate()
      ..records.add(FormRecord(id: 'r1', values: {'name': '王小明'}));
    final plain = ImportExportService.exportPlain([t]);
    expect(utf8.decode(plain), contains('王小明'));
    expect(ImportExportService.isEncrypted(plain), isFalse);
    expect(ImportExportService.importPlain(plain).single.toJson(), t.toJson());

    final enc = await ImportExportService.export(
      [t],
      'pw1234',
      iterations: 1000,
    );
    expect(ImportExportService.isEncrypted(enc), isTrue);
    expect(
      () => ImportExportService.importPlain(utf8.encode('{"x":1}')),
      throwsA(isA<DecryptException>()),
    );
  });
}
