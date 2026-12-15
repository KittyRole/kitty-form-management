import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kitty_form_management/app.dart';
import 'package:kitty_form_management/data/app_state.dart';
import 'fixtures.dart';
import 'package:kitty_form_management/data/storage_repository.dart';
import 'package:kitty_form_management/models/form_record.dart';
import 'package:kitty_form_management/screens/record_edit_screen.dart';
import 'package:kitty_form_management/screens/records_view_screen.dart';
import 'package:kitty_form_management/widgets/form_sheet.dart';

void main() {
  final t = sampleTemplate()
    ..records.add(
      FormRecord(
        id: 'r1',
        values: {
          'name': '王小明',
          'date': '2024-05-12',
          'focus': {
            'selected': ['選項甲', '其他'],
            'other': '睡眠',
          },
        },
      ),
    );
  final state = AppState(StorageRepository(Directory.systemTemp))
    ..templates = [t];

  Widget wrap(Widget w) => AppScope(
    state: state,
    child: MaterialApp(home: w),
  );

  testWidgets('new record defaults to now', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(wrap(RecordEditScreen(template: t)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final now = DateTime.now();
    final roc =
        '${now.year - 1911}/${now.month.toString().padLeft(2, '0')}/${now.day.toString().padLeft(2, '0')}';
    expect(find.text(roc), findsOneWidget);
    // ID is hidden in the form by default.
    expect(find.text('ID'), findsNothing);
    // ...but shown next to the title.
    expect(find.byKey(const Key('recordIdChip')), findsOneWidget);
  });

  for (final size in [const Size(800, 700)]) {
    testWidgets('form sheet scrolls sideways at $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        wrap(RecordEditScreen(template: t, record: t.records.first)),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  for (final size in [const Size(1440, 900), const Size(400, 800)]) {
    testWidgets('editor renders at $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        wrap(RecordEditScreen(template: t, record: t.records.first)),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        find.byType(FormSheet),
        size.width > 760 ? findsOneWidget : findsNothing,
      );
      expect(find.text('113/05/12'), findsOneWidget);
    });

    testWidgets('table renders at $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(wrap(RecordsViewScreen(templateId: t.id)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('王*明'), findsOneWidget);
    });
  }
}
