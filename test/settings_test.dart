import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kitty_form_management/app.dart';
import 'package:kitty_form_management/data/app_state.dart';
import 'fixtures.dart';
import 'package:kitty_form_management/data/storage_repository.dart';
import 'package:kitty_form_management/models/form_record.dart';
import 'package:kitty_form_management/screens/settings_screen.dart';

void main() {
  test('schemaOnly drops records and gets a new id', () {
    final state = AppState(StorageRepository(Directory.systemTemp));
    final t = sampleTemplate()
      ..records.add(FormRecord(id: 'r1'))
      ..nextSerial = 5;
    final c = state.schemaOnly(t);
    expect(c.id, isNot(t.id));
    expect(c.records, isEmpty);
    expect(c.nextSerial, 1);
    expect(c.fields.length, t.fields.length);
    expect(t.records.length, 1); // original untouched
  });

  testWidgets('settings shows theme switch', (tester) async {
    final state = AppState(_NoSaveRepo());
    await tester.pumpWidget(
      AppScope(
        state: state,
        child: const MaterialApp(home: Scaffold(body: SettingsScreen())),
      ),
    );
    expect(find.text('深色'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('深色'));
    await tester.pump();
    expect(state.themeMode, ThemeMode.dark);
  });
}

/// Storage stub: settings saves are no-ops (real saves use file IO + crypto,
/// which does not finish under the widget test's fake clock).
class _NoSaveRepo extends StorageRepository {
  _NoSaveRepo() : super(Directory.systemTemp);
  @override
  Future<void> saveSettings(Map<String, dynamic> s) async {}
}
