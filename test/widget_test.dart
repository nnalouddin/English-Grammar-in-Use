import 'dart:convert';
import 'dart:io';

import 'package:grammar_mobile/main.dart' as app;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final index = jsonDecode(File('assets/index.json').readAsStringSync());
  app.catalog = index[0];
  app.images = index[1];
  List read(int u) =>
      jsonDecode(File('assets/units/$u.json').readAsStringSync());
  test('Word exercises', () {
    int count = 0;
    for (int u = 2; u <= 114; u++) {
      final d = read(u);
      for (final group in d[3]) {
        expect(group[1], isNotEmpty);
        expect(group[3], isNotEmpty);
        for (final row in group[3]) {
          count++;
          expect(row[1], isNotEmpty);
          expect(app.exerciseMatch('', row[1]), false);
          for (final s in row[1]) {
            expect(
              app.exerciseMatch(s, row[1]),
              true,
              reason: '$u ${group[0]} $s',
            );
          }
        }
      }
    }
    expect(count, 3414);
    expect(app.exerciseMatch('He is lying', read(3)[3][0][3][3][1]), true);
    expect(app.exerciseMatch('He is', read(3)[3][0][3][3][1]), false);
  });
  test('Unit 1 six groups', () {
    final a = read(1)[1][3];
    expect(a.length, 43);
    for (int i = 0; i < 43; i++) {
      for (final s in a[i][2]) {
        expect(app.unitOneCorrect(i, s, a[i][2]), i < 21 || i >= 28);
      }
    }
    expect(app.unitOneCorrect(0, 'she is', a[0][2]), false);
    expect(app.unitOneCorrect(2, 'it’s not', a[2][2]), true);
    expect(app.unitOneCorrect(13, 'am is', a[13][2]), true);
    expect(app.unitOneCorrect(29, 'They are cold', a[29][2]), true);
    expect(app.unitOneCorrect(42, 'Rome is in Spain', a[42][2]), false);
  });
  testWidgets('Card reveal', (t) async {
    await t.pumpWidget(MaterialApp(home: app.Words(1, read(1)[1][5])));
    await t.tap(find.byIcon(Icons.style_outlined));
    await t.pumpAndSettle();
    await t.tap(find.byType(TextButton).first);
    await t.pumpAndSettle();
    expect(find.text(read(1)[1][5][0][1]), findsOneWidget);
  });
  test('Forms', () {
    expect(app.matchesCard('be afraid of', '(be) afraid of'), isTrue);
    expect(app.matchesCard('afraid of', '(be) afraid of'), isTrue);
    expect(app.matchesCard('get off', 'get on/off'), isTrue);
    expect(app.matchesCard('get into a car', 'get in (or into) a car'), isTrue);
    expect(app.matchesCard('mind', '(I don’t) mind'), isFalse);
  });
  test('All units, answers, images and translations', () {
    expect(app.catalog.length, 114);
    for (final name in app.images) {
      expect(File('assets/pics/$name').lengthSync(), greaterThan(0));
    }
    int count = 0, words = 0;
    for (int u = 1; u <= 114; u++) {
      final s = read(u)[1];
      for (int i = 0; i < 8; i++) {
        expect(s[i], isNotEmpty, reason: 'Unit $u / $i');
      }
      for (final a in s[4]) {
        expect(a[1], hasLength(5));
        expect('ABCDE', contains(a[2]));
        count++;
      }
      for (final w in s[5]) {
        expect(w.length, 6);
        expect(
          (w as List).take(4).cast<String>().every((v) => v.trim().isNotEmpty),
          isTrue,
        );
        expect(
          app.matchesCard(app.cardForms(w[0]).first, w[0]),
          isTrue,
          reason: w[0],
        );
        words++;
      }
      for (final j in [2, 3]) {
        for (final a in s[j]) {
          expect(a[1], isNotEmpty);
        }
      }
    }
    expect(count, 3586);
    expect(words, 8379);
    expect(app.norm('   I DON’T  know!'), app.norm('I do not know'));
  });
  testWidgets('Home and navigation', (tester) async {
    await tester.pumpWidget(const app.Grammar());
    expect(find.text('English Grammar In Use'), findsOneWidget);
    await tester.tap(find.text('Darslar'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '114');
    await tester.pumpAndSettle();
    expect(find.text(app.title(114)), findsOneWidget);
    await tester.tap(find.text('Statistika'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sozlamalar'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('All 114 units on a narrow screen', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (int u = 1; u <= 114; u++) {
      final d = read(u);
      final s = d[1];
      for (final screen in [
        app.Unit(u, d),
        app.Reader(u, 0, [...s[0], ...s[1]]),
        for (int i = 0; i < (u == 1 ? 6 : d[3].length); i++)
          app.ExerciseBook(u, d, initial: i),
        app.TranslatePage(
          u,
          0,
          jsonDecode(
            File('assets/units/translations.json').readAsStringSync(),
          )[u.toString()][0],
        ),
        app.TranslatePage(
          u,
          1,
          jsonDecode(
            File('assets/units/translations.json').readAsStringSync(),
          )[u.toString()][1],
        ),
        app.Words(u, s[5]),

        app.Quiz(['$u:0'], [s[4][0]], 'all$u', []),
      ]) {
        await tester.pumpWidget(
          MaterialApp(
            home: KeyedSubtree(key: UniqueKey(), child: screen),
          ),
        );
        await tester.pump();
        if (screen is app.ExerciseBook) {
          final g = app.exerciseGroups(u, d)[screen.initial!];
          expect(
            find.byType(TextFormField, skipOffstage: false),
            findsNWidgets(g[3].length),
            reason: "Unit $u card ${screen.initial}",
          );
        }
        expect(
          tester.takeException(),
          isNull,
          reason: "Unit $u ${screen.runtimeType}",
        );
      }
    }
  });
}
