import 'package:flutter_test/flutter_test.dart';
import 'package:kitty_form_management/services/masking.dart';

void main() {
  test('maskPii by length', () {
    expect(Masking.maskPii('王'), '*');
    expect(Masking.maskPii('王明'), '王*');
    expect(Masking.maskPii('王小明'), '王*明');
    expect(Masking.maskPii('A123456789'), 'A12****789');
  });
  test('autoMask detects patterns', () {
    final s = Masking.autoMask('身分證A123456789 電話0912-345-678 信箱abc@x.com');
    expect(s, isNot(contains('A123456789')));
    expect(s, isNot(contains('0912-345-678')));
    expect(s, isNot(contains('abc@x.com')));
    expect(s, startsWith('身分證A12'));
  });
}
