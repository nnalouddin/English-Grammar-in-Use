import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Full release includes 114 units and 437 exercise cards', () {
    int cards = 6;
    for (int u = 1; u <= 114; u++) {
      final d = jsonDecode(File('assets/units/$u.json').readAsStringSync());
      if (u > 1) cards += (d[3] as List).length;
    }
    expect(cards, 437);
  });
}
