import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'fixtures.dart';
import 'package:kitty_form_management/data/storage_repository.dart';
import 'package:kitty_form_management/models/form_record.dart';
import 'package:kitty_form_management/models/form_template.dart';
import 'package:kitty_form_management/services/crypto_service.dart';
import 'package:kitty_form_management/services/import_export_service.dart';

void main() {
  test('export/import roundtrip and wrong password', () async {
    final t = sampleTemplate()
      ..records.add(FormRecord(id: 'r1', values: {'name': '王小明'}));
    final bytes = await ImportExportService.export(
      [t],
      'secret1',
      iterations: 1000,
    );
    expect(utf8.decode(bytes), isNot(contains('王小明')));
    final back = await ImportExportService.import(bytes, 'secret1');
    expect(back.single.toJson(), t.toJson());
    expect(
      () => ImportExportService.import(bytes, 'wrong'),
      throwsA(isA<DecryptException>()),
    );
  });

  test('model json roundtrip', () {
    final t = sampleTemplate();
    expect(
      FormTemplate.fromJson(jsonDecode(jsonEncode(t.toJson()))).toJson(),
      t.toJson(),
    );
  });

  test('encrypted storage', () async {
    final dir = await Directory.systemTemp.createTemp('kfm');
    final repo = StorageRepository(dir, iterations: 1000);
    await repo.initialize('master1');
    final t = sampleTemplate()
      ..records.add(FormRecord(id: 'r1', values: {'name': '王小明'}));
    await repo.save(t);
    final raw = File('${dir.path}/templates/${t.id}.kfmdb').readAsBytesSync();
    expect(latin1.decode(raw), isNot(contains('name')));

    final repo2 = StorageRepository(dir, iterations: 1000);
    expect(() => repo2.unlock('bad'), throwsA(isA<DecryptException>()));
    await repo2.unlock('master1');
    expect((await repo2.loadAll()).single.records.single.values['name'], '王小明');

    await repo2.changePassword('master1', 'master2');
    final repo3 = StorageRepository(dir, iterations: 1000);
    await repo3.unlock('master2');
    expect((await repo3.loadAll()).length, 1);
    await dir.delete(recursive: true);
  });
}
