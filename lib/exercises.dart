part of 'main.dart';

bool exerciseMatch(String input, List answers, {bool short = false}) {
  String clean(String value) {
    final raw = value.trim().toLowerCase().replaceAll(RegExp('[’‘ʼ]'), "'");
    if (RegExp(r'^[-–—]+$').hasMatch(raw)) return '–';
    if (short) {
      return raw
          .replaceAll(RegExp(r'[.!?]+$'), '')
          .replaceAll(RegExp(r'\s+'), ' ');
    }
    return norm(raw);
  }

  final s = clean(input);
  return s.isNotEmpty && answers.cast<String>().any((a) => clean(a) == s);
}

List exerciseGroups(int u, List d) {
  if (u != 1) return d[3];
  final List a = d[1][3];
  return [
    for (int i = 0; i < 6; i++)
      [
        roman[i],
        a[unitOneStarts[i]][0],
        if (i == 3 || i == 4) [a[unitOneStarts[i]][1].first] else [],
        [
          for (int j = unitOneStarts[i]; j < unitOneStarts[i + 1]; j++)
            [a[j][1].last, a[j][2], i == 3],
        ],
      ],
  ];
}

class ExerciseBook extends StatefulWidget {
  final int u;
  final List data;
  final int? initial;
  const ExerciseBook(this.u, this.data, {super.key, this.initial});
  @override
  State<ExerciseBook> createState() => _ExerciseBook();
}

class _ExerciseBook extends State<ExerciseBook> {
  int get u => widget.u;
  late final List groups = exerciseGroups(u, widget.data);
  late int b = widget.initial ?? val('book:$u').clamp(0, groups.length - 1);
  List get g => groups[b];
  List get rows => g[3];
  String id(int j) =>
      u == 1 ? 'prac:1:3:${unitOneStarts[b] + j}' : 'ex125:$u:${g[0]}:$j';
  final checked = <String, bool>{};
  void jump(int i) {
    halt();
    setState(() => b = i);
    put('book:$u', i);
  }

  void check() {
    setState(() {
      for (int j = 0; j < rows.length; j++) {
        final k = id(j), r = rows[j];
        final String value = mem[k] ?? '';
        final ok = u == 1
            ? unitOneCorrect(unitOneStarts[b] + j, value, r[1])
            : exerciseMatch(
                value,
                r[1],
                short: g[1].toString().toLowerCase().contains('short form'),
              );
        checked[k] = ok;
        if (!r[2]) put('ok:$k', ok);
      }
    });
  }

  @override
  void dispose() {
    halt();
    super.dispose();
  }

  Widget field(int j) {
    final k = id(j);
    final List r = rows[j], answers = r[1];
    final bool personal = r[2];
    final result = checked[k];
    return col([
      const Divider(height: 28),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${j + 1}.  ',
            style: const TextStyle(fontWeight: FontWeight.bold, color: red),
          ),
          Expanded(
            child: Text(r[0] == '' ? l('Javob', 'Ответ', 'Answer') : r[0]),
          ),
          if (r[0] != '') audio(r[0]),
        ],
      ),
      TextFormField(
        key: ValueKey(k),
        initialValue: mem[k],
        autocorrect: false,
        enableSuggestions: false,
        minLines: 1,
        maxLines: 6,
        decoration: InputDecoration(
          isDense: true,
          border: const OutlineInputBorder(),
          hintText: l('Javobingiz', 'Ваш ответ', 'Your answer'),
          suffixIcon: !personal && (result ?? mem['ok:$k'] == true)
              ? const Icon(Icons.check, color: Colors.teal)
              : null,
        ),
        onChanged: (s) {
          put(k, s);
          if (mem['ok:$k'] == true || checked.containsKey(k)) {
            put('ok:$k', false);
            setState(() => checked.remove(k));
          }
        },
      ),
      if (result != null) ...[
        gap,
        Text(
          personal
              ? l('Namuna', 'Пример', 'Example')
              : result
              ? l('To‘g‘ri!', 'Верно!', 'Correct!')
              : l(
                  'Namuna bilan solishtiring',
                  'Сравните с примером',
                  'Compare with the example',
                ),
          style: TextStyle(
            color: personal
                ? null
                : result
                ? Colors.teal
                : red,
          ),
        ),
        if (!result)
          for (final s in answers)
            Row(
              children: [
                Expanded(child: Text(s)),
                audio(s),
              ],
            ),
      ],
    ]);
  }

  @override
  Widget build(BuildContext c) {
    final total = rows.where((r) => r[2] == false).length;
    final score = checked.entries
        .where((e) => e.value && List.generate(rows.length, id).contains(e.key))
        .length;
    return page(
      'Unit $u · Exercises',
      ListView(
        key: ValueKey(b),
        padding: const EdgeInsets.all(14),
        children: [
          Wrap(
            spacing: 6,
            children: [
              for (int i = 0; i < groups.length; i++)
                ChoiceChip(
                  showCheckmark: false,
                  label: Text('$u.${i + 1}'),
                  selected: i == b,
                  onSelected: (_) => jump(i),
                ),
            ],
          ),
          gap,
          box(
            col([
              h('$u.${b + 1}   ${g[1]}', 18),
              gap,
              for (final x in g[2]) content(c, x),
              if ((g[2] as List).isNotEmpty) gap,
              Text(
                "${l('Namuna', 'Пример', 'Example')} · ${(rows.first[1] as List).join(' / ')}",
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              if (rows.any((r) => r[1].contains('–')))
                Text(
                  l(
                    'So‘z kerak bo‘lmasa, – yozing.',
                    'Если слово не нужно, введите –.',
                    'Type – if no word is needed.',
                  ),
                ),
              if (rows.any((r) => r[2] == true))
                Text(
                  l(
                    'Erkin javoblarni namuna bilan solishtiring.',
                    'Сравните свои ответы с примером.',
                    'Compare personal answers with the examples.',
                  ),
                ),
              for (int j = 0; j < rows.length; j++) field(j),
            ]),
          ),
        ],
      ),
      bottom: Row(
        children: [
          IconButton(
            onPressed: b > 0 ? () => jump(b - 1) : null,
            icon: const Icon(Icons.arrow_back),
          ),
          Expanded(
            child: FilledButton(
              onPressed: check,
              child: Text(
                total == 0
                    ? l('Namunalar', 'Примеры', 'Examples')
                    : "${l('Tekshirish', 'Проверить', 'Check')}${List.generate(rows.length, id).any(checked.containsKey) ? ' · $score / $total' : ''}",
              ),
            ),
          ),
          IconButton(
            onPressed: () =>
                b + 1 < groups.length ? jump(b + 1) : Navigator.pop(c),
            icon: Icon(
              b + 1 < groups.length ? Icons.arrow_forward : Icons.done,
            ),
          ),
        ],
      ),
    );
  }
}
