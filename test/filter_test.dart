import 'package:flutter_test/flutter_test.dart';
import 'fixtures.dart';
import 'package:kitty_form_management/models/form_record.dart';
import 'package:kitty_form_management/services/filter.dart';

void main() {
  final t = sampleTemplate()
    ..records.addAll([
      FormRecord(
        id: 'a',
        values: {
          'name': '王小明',
          'date': '2024-05-12',
          'focus': {
            'selected': ['選項甲', '其他'],
            'other': '睡眠',
          },
        },
      ),
      FormRecord(
        id: 'b',
        values: {
          'name': '李大華',
          'date': '2024-06-01',
          'focus': {
            'selected': ['選項乙'],
            'other': '',
          },
        },
      ),
    ]);

  test('keyword incl. other text and ROC date', () {
    expect(applyFilters(t, '睡眠', []).single.id, 'a');
    expect(applyFilters(t, '113/06', []).single.id, 'b');
  });
  test('date range and options', () {
    expect(
      applyFilters(t, '', [FieldFilter('date', from: '2024-05-20')]).single.id,
      'b',
    );
    expect(
      applyFilters(t, '', [
        FieldFilter('focus', options: {'選項甲'}),
      ]).single.id,
      'a',
    );
  });
}
