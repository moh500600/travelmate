import 'package:flutter_test/flutter_test.dart';
import 'package:travelmate/store.dart';

void main() {
  test('arabic digits and money formatting', () {
    expect(ar(12), '١٢');
    expect(money(5240), '٥٬٢٤٠ ر.س');
  });
}
