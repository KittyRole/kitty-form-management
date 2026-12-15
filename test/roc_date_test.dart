import 'package:flutter_test/flutter_test.dart';
import 'package:kitty_form_management/services/roc_date.dart';

void main() {
  test('format', () {
    expect(RocDate.format('2024-05-12'), '113/05/12');
    expect(RocDate.format('2024-05-12', roc: false), '2024-05-12');
  });
  test('parse', () {
    expect(RocDate.parse('113/5/12'), '2024-05-12');
    expect(RocDate.parse('民國113年5月12日'), '2024-05-12');
    expect(RocDate.parse('1130512'), '2024-05-12');
    expect(RocDate.parse('2024-05-12'), '2024-05-12');
    expect(RocDate.parse('113/2/30'), isNull);
    expect(RocDate.parse('abc'), isNull);
  });
}
