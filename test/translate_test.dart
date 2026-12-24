import 'dart:convert';
import 'dart:io';

import 'package:grammar_mobile/main.dart' as app;
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Alternative translations, meaning and malformed old keys', () {
    final data = jsonDecode(
      File('assets/units/translations.json').readAsStringSync(),
    );
    bool ok(int u, int m, int n, String answer) =>
        app.compareEnglish(answer, data['$u'][m][n - 1][3]).errors.isEmpty;
    expect(
      ok(12, 1, 4, 'When was the last time you saw her? Last Wednesday.'),
      isTrue,
    );
    expect(ok(12, 1, 4, 'When did you last see him? Last Wednesday.'), isFalse);
    expect(ok(113, 0, 5, 'Do you the man who came here yesterday?'), isFalse);
    expect(
      ok(113, 0, 5, 'Do you know the man that came here yesterday?'),
      isTrue,
    );
    expect(
      ok(3, 1, 8, 'They are are going on foot. They are not running.'),
      isFalse,
    );
    expect(ok(51, 1, 4, 'Would you like something to eat?'), isFalse);
    expect(
      ok(
        18,
        1,
        10,
        "I can't find my key. I've been looking for it for an hour.",
      ),
      isFalse,
    );
    expect(ok(1, 0, 2, 'Jennifer is not afraid of mice.'), isFalse);
    expect(ok(1, 0, 2, 'Jennifer is frightened of mice.'), isTrue);
    expect(ok(1, 0, 3, 'Your pencils are on the desk.'), isTrue);
    expect(
      app.canonical("I'd already finished."),
      app.canonical("I had already finished."),
    );
    expect(app.canonical("Let's go."), app.canonical('Let us go.'));
    expect(
      app.canonical('travelled to the city centre'),
      app.canonical('traveled to the city center'),
    );
  });

  test('All translation keys and prompts', () {
    final Map m = jsonDecode(
      File('assets/units/translations.json').readAsStringSync(),
    );
    expect(m.length, 114);
    for (int i = 1; i <= 114; i++) {
      final List blocks = m['$i'];
      expect(blocks.length, 2);
      for (final List block in blocks) {
        expect(block.length, greaterThanOrEqualTo(10));
        for (final List row in block) {
          for (String s in row.take(3)) {
            expect(s.trim(), isNotEmpty);
          }
          final List keys = row.last;
          expect(
            keys.cast<String>().map(app.canonical).toSet().length,
            greaterThanOrEqualTo(2),
            reason: keys.toString(),
          );
          for (String s in keys) {
            expect(app.canonical(s), isNotEmpty);
            expect(app.compareEnglish(s, keys).errors, isEmpty);
          }
          expect(app.compareEnglish('', keys).errors, isNotEmpty);
        }
      }
    }
  });
  test('Feedback', () {
    expect(
      app.compareEnglish(" I DON’T   know ", ['I do not know.']).errors,
      isEmpty,
    );
    expect(
      app
          .compareEnglish("Jennifer afraid of mice", [
            'Jennifer is afraid of mice.',
          ])
          .errors
          .first,
      contains('birlik'),
    );
    expect(
      app
          .compareEnglish("Jennifer are afraid mice", [
            'Jennifer is afraid of mice.',
          ])
          .errors
          .length,
      2,
    );
    expect(
      app.compareEnglish("She is a teacher", ['She is a doctor']).errors,
      isNotEmpty,
    );
  });
}
