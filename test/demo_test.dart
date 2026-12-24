import 'dart:convert';
import 'dart:io';

import 'package:grammar_mobile/main.dart' as app;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  dynamic read(String path) =>
      jsonDecode(File('assets/$path.json').readAsStringSync());
  final idx = read('index');
  app.catalog = idx[0];
  app.images = idx[1];
  test('Catalog, answers and translations', () {
    final translations = read('units/translations');
    for (int u = 1; u <= app.catalog.length; u++) {
      final d = read('units/$u');
      expect(d[0], app.title(u));
      expect(d[1][4].length, app.catalog[u - 1][5]);
      expect(d[1][4].length, greaterThanOrEqualTo(10));
      expect(d[1][5], isNotEmpty);
      for (final q in d[1][4]) {
        expect(q[1], hasLength(5));
        expect(q[2], matches('^[A-E]\$'));
      }
      for (final g in d[3]) {
        expect(g[3], isNotEmpty);
        for (final r in g[3]) {
          expect(r[1], isNotEmpty);
          expect(app.exerciseMatch(r[1][0], r[1]), true);
        }
      }
      expect(translations['$u'], hasLength(2));
      for (final mode in translations['$u']) {
        expect(mode, isNotEmpty);
        for (final row in mode) {
          expect(row[3], isNotEmpty);
        }
      }
    }
  });
  testWidgets('Unit and exercise card', (tester) async {
    final d = read('units/1');
    await tester.pumpWidget(MaterialApp(home: app.Unit(1, d)));
    expect(find.text('Exercises'), findsOneWidget);
    await tester.pumpWidget(MaterialApp(home: app.ExerciseBook(1, d)));
    expect(
      find.byType(TextFormField, skipOffstage: false),
      findsNWidgets(d[3][0][3].length),
    );
  });
}
