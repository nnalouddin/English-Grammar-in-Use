part of 'main.dart';

List<String> cardForms(String raw) {
  final s = raw.trim();
  const special = {
    'have / has to': ['have to', 'has to'],
    'phone or telephone someone': ['phone someone', 'telephone someone'],
    'knock at or on': ['knock at', 'knock on'],
    'bus stop or bus station': ['bus stop', 'bus station'],
    '(as) well (as)': ['as well as', 'as well'],
    'get off (a bus, a tram)': ['get off', 'get off a bus', 'get off a tram'],
    'arrange (the party, wedding, reception etc.)': [
      'arrange',
      'arrange the party',
      'arrange the wedding',
      'arrange the reception',
    ],
  };
  if (special.containsKey(s)) return special[s]!;
  if (s.contains('/')) {
    final p = s.split(RegExp(r'\s*/\s*'));
    if (s.contains(' / ') && !s.startsWith('think')) return p;
    return [p.first, '${p.first.split(" ").first} ${p.last}'];
  }
  final alt = RegExp(
    r'([\w-]+) \((?:(?:or|pl) )?(into|with|easy|farthest|hair-dryer|yourselves|around|tea|chess|so|till|nice|were|sooner)\)',
  ).firstMatch(s);
  if (alt != null) {
    return {
      for (final n in [1, 2])
        ...cardForms(s.replaceRange(alt.start, alt.end, alt[n]!)),
    }.toList();
  }
  final full = s.replaceAll(RegExp('[()]'), '');
  final short = s
      .replaceAll(
        RegExp(
          r'^\((?:be|to be|a|an|the|I|I’m|It’s|you are)\) ',
          caseSensitive: false,
        ),
        '',
      )
      .replaceAll(
        RegExp(r' \((?:a|morning|someone|got|of|off|the radio|tennis)\)'),
        '',
      )
      .replaceAll(RegExp('[()]'), '');
  return {full, if (short.isNotEmpty) short}.toList();
}

bool matchesCard(String input, String word) {
  final v = norm(input);
  return v.isNotEmpty && [word, ...cardForms(word)].any((s) => norm(s) == v);
}

class Words extends StatefulWidget {
  final int u;
  final List items;
  const Words(this.u, this.items, {super.key});
  @override
  State<Words> createState() => _Words();
}

class _Words extends State<Words> {
  String q = '';
  final input = TextEditingController();
  List<int> queue = [];
  bool? right;
  int? card;
  bool revealed = false;
  void showCard(int? i) => setState(() {
    card = i;
    revealed = false;
  });
  String k(int j) => 'word:${widget.u}:$j';
  List<int> filter(int state) => [
    for (int i = 0; i < widget.items.length; i++)
      if (val(k(i)) == state) i,
  ];
  void start(List<int> group) {
    setState(() {
      card = null;
      queue = group;
      put('queue:${widget.u}', queue);
      right = null;
      input.clear();
    });
  }

  @override
  void initState() {
    super.initState();
    queue = List<int>.from(mem['queue:${widget.u}'] ?? [])
        .where((i) => i >= 0 && i < widget.items.length)
        .toList();
  }

  void check() {
    int i = queue.first;
    List a = widget.items[i];
    setState(() {
      right = matchesCard(input.text, a[0]);
      put(k(i), right == true ? 1 : 2);
    });
  }

  @override
  void dispose() {
    input.dispose();
    halt();
    super.dispose();
  }

  Widget word(List a) => box(
    col([
      Row(
        children: [
          Expanded(child: h(a[0], 19)),
          audio(cardForms(a[0]).first),
        ],
      ),
      Text('${a[1]} · ${a[2]}'),
      Text(a[3]),
      Text(
        '${a[4]} ${a[5]}',
        style: const TextStyle(fontSize: 13, color: Colors.grey),
      ),
    ]),
  );
  @override
  Widget build(BuildContext c) {
    final retry = filter(2), fresh = filter(0), known = filter(1);
    if (card != null) {
      final i = card!, n = widget.items.length;
      final a = widget.items[i];
      return page(
        l('Kartochkalar', 'Карточки', 'Flashcards'),
        scroll([
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: i == 0 ? null : () => showCard(i - 1),
                icon: const Icon(Icons.chevron_left),
              ),
              Text('Unit ${widget.u}   ·   ${i + 1} / $n'),
              IconButton(
                onPressed: i + 1 == n ? null : () => showCard(i + 1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          gap,
          box(
            col([
              Row(
                children: [
                  Expanded(child: h(a[0], 24)),
                  audio(cardForms(a[0]).first),
                ],
              ),
              gap,
              if (revealed) ...[
                const Divider(),
                h(a[1], 20),
                Text(a[2]),
                gap,
                Text(a[3]),
                gap,
              ],
              TextButton(
                onPressed: () => setState(() => revealed = !revealed),
                child: Text(
                  revealed
                      ? l('Yashirish', 'Скрыть', 'Hide')
                      : l(
                          'Tarjimani ko‘rish',
                          'Показать перевод',
                          'Reveal translation',
                        ),
                ),
              ),
            ]),
          ),
          FilledButton(
            onPressed: () => start([i]),
            child: Text(
              l('Yozib tekshirish', 'Проверить письменно', 'Test spelling'),
            ),
          ),
          TextButton(
            onPressed: () {
              put(k(i), 2);
              showCard(i + 1 < n ? i + 1 : null);
            },
            child: Text(
              l(
                'Qayta yodlashga qo‘shish',
                'Добавить в повторение',
                'Add to review',
              ),
            ),
          ),
          TextButton(onPressed: () => showCard(null), child: Text(labels()[5])),
        ]),
      );
    }
    if (queue.isNotEmpty) {
      List a = widget.items[queue.first];
      return page(
        labels()[5],
        scroll([
          Text('${queue.length}  •  Unit ${widget.u}'),
          gap,
          h(
            l(
              'Inglizchasini yozing',
              'Напишите по-английски',
              'Write in English',
            ),
          ),
          gap,
          box(col([h('${a[1]} · ${a[2]}', 19), Text(a[3])])),
          TextField(
            controller: input,
            readOnly: right != null,
            autocorrect: false,
            enableSuggestions: false,
            decoration: const InputDecoration(
              labelText: 'English',
              border: OutlineInputBorder(),
            ),
          ),
          gap,
          if (right == null) ...[
            FilledButton(
              onPressed: check,
              child: Text(l('Tekshirish', 'Проверить', 'Check')),
            ),
            TextButton(
              onPressed: () {
                input.clear();
                check();
              },
              child: Text(l('Eslay olmadim', 'Не помню', 'Forgot')),
            ),
          ] else ...[
            h(
              right!
                  ? l('To‘g‘ri!', 'Верно!', 'Correct!')
                  : l('Qayta yodlang', 'Повторите', 'Review again'),
            ),
            gap,
            word(a),
            FilledButton(
              onPressed: () {
                int i = queue.removeAt(0);
                if (!right!) queue.add(i);
                start(queue);
              },
              child: Text(l('Davom etish', 'Продолжить', 'Continue')),
            ),
          ],
          TextButton(onPressed: () => start([]), child: Text(labels()[5])),
        ]),
      );
    }
    final rows = widget.items
        .where((a) => a.join(' ').toLowerCase().contains(q))
        .toList();
    return page(
      labels()[5],
      ListView.builder(
        padding: const EdgeInsets.all(18),
        itemCount: rows.length + 1,
        itemBuilder: (c, i) => i == 0
            ? col([
                h('${known.length} / ${widget.items.length}'),
                gap,
                tile(
                  l('Kartochkalar', 'Карточки', 'Flashcards'),
                  () => showCard(0),
                  icon: Icons.style_outlined,
                ),
                tile(
                  l('Bilimni tekshirish', 'Проверить знания', 'Recall test'),
                  () => start(
                    [
                      ...retry,
                      ...fresh,
                      ...(known..shuffle()),
                    ].take(10).toList(),
                  ),
                  icon: Icons.school_outlined,
                ),
                tile(
                  '${l("Qayta yodlash", "Повторить", "Review")} · ${retry.length}',
                  retry.isEmpty ? null : () => start(retry),
                  icon: Icons.replay,
                ),
                TextField(
                  onChanged: (v) => setState(() => q = v.trim().toLowerCase()),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'English · O‘zbekcha · Русский',
                  ),
                ),
                gap,
              ])
            : word(rows[i - 1]),
      ),
    );
  }
}

List<String> dueList() => [
  for (final e in mem.entries)
    if (e.key.startsWith('due:') &&
        e.value is List &&
        (e.value as List).any((d) => d.compareTo(date()) <= 0))
      e.key.substring(4),
];
Future<void> testsMenu(int u) async {
  int first = min(max(1, catalog.length - 9), 1 + ((u - 1) ~/ 10) * 10);
  await go(
    page(
      'Unit $u  /  Test',
      scroll([
        tile(
          'Unit $u  ·  10',
          () => startQuiz(awaitIds(u, 10), 'short$u'),
          sub: l('O‘tish bali 70%', 'Проходной балл 70%', 'Pass mark 70%'),
        ),
        tile(
          'Unit $u  ·  ${catalog[u - 1][5]}',
          () => startQuiz(awaitIds(u, 999), 'all$u'),
          sub: l('Barcha savollar', 'Все вопросы', 'All questions'),
        ),
        if (catalog.length >= 10)
          tile(
            'Unit $first–${first + 9}  ·  30',
            () => startQuiz([
              for (int j = first; j < first + 10; j++) ...awaitIds(j, 3),
            ], 'block$first'),
          ),
        tile(
          l('Darajani aniqlash', 'Определить уровень', 'Placement test'),
          () => startQuiz(
            [for (int j = 1; j <= catalog.length; j++) ...awaitIds(j, 999)]
              ..shuffle(),
            'placement',
          ),
        ),
        if (dueList().isNotEmpty)
          tile(
            l('Takrorlash', 'Повторить', 'Review'),
            () => startQuiz(dueList(), 'review'),
          ),
      ]),
    ),
  );
}

List<String> awaitIds(int u, int count) {
  final ids = List.generate(catalog[u - 1][5], (i) => '$u:$i');
  if (count < 999) ids.shuffle();
  return ids.take(count).toList();
}

Future<void> startQuiz(List<String> ids, String mode) async {
  if (mode == 'placement') ids = ids.take(30).toList();
  final prev = mem['run:$mode'];
  List<String> order = prev == null ? ids : List<String>.from(prev[0]);
  if (order.isEmpty) return;
  List questions = [];
  for (String id in order) {
    final x = id.split(':').map(int.parse).toList();
    questions.add((await load(x.first))[1][4][x.last]);
  }
  await go(
    Quiz(
      order,
      questions,
      mode,
      prev == null ? [] : List<String>.from(prev[1]),
    ),
  );
}

class Quiz extends StatefulWidget {
  final List<String> ids, answers;
  final List questions;
  final String mode;
  const Quiz(this.ids, this.questions, this.mode, this.answers, {super.key});
  @override
  State<Quiz> createState() => _Quiz();
}

class _Quiz extends State<Quiz> {
  late final a = widget.answers, ids = widget.ids, qs = widget.questions;
  bool busy = false;
  bool wrong(int i) => a[i] != qs[i][2];
  @override
  void dispose() {
    halt();
    super.dispose();
  }

  Future<void> answer(String s) async {
    if (busy) return;
    busy = true;
    halt();
    int i = a.length;
    a.add(s);
    String id = ids[i], u = id.split(':').first;
    await put('tries:$u', val('tries:$u') + 1);
    if (wrong(i)) {
      await put('err:$u', val('err:$u') + 1);
      await put('due:$id', [
        for (int d in [1, 3, 7]) date(DateTime.now().add(Duration(days: d))),
      ]);
    } else if (mem['due:$id'] != null) {
      await put(
        'due:$id',
        (mem['due:$id'] as List).where((v) => v.compareTo(date()) > 0).toList(),
      );
    }
    if (a.length == ids.length) {
      int score =
          (100 * a.asMap().keys.where((j) => !wrong(j)).length / a.length)
              .round();
      await put('score:${widget.mode}', score);
      if (score >= 70 &&
          (widget.mode.startsWith('short') || widget.mode.startsWith('all'))) {
        await put('done:$u', true);
      }
      await put('run:${widget.mode}', null);
    } else {
      await put('run:${widget.mode}', [ids, a]);
    }
    busy = false;
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext c) {
    int i = a.length;
    if (i == ids.length) {
      final bad = a.asMap().keys.where(wrong).toList();
      int score = (100 * (i - bad.length) / i).round();
      return page(
        l('Natija', 'Результат', 'Result'),
        scroll([
          h('$score%    ·    ${i - bad.length} / $i', 28),
          gap,
          if (bad.isNotEmpty)
            h(
              l(
                'Takrorlash tavsiya etiladi',
                'Рекомендуется повторить',
                'Review these lessons',
              ),
              17,
            ),
          for (final u
              in bad.map((j) => int.parse(ids[j].split(':')[0])).toSet())
            tile('Unit $u · ${title(u)}', () => openUnit(u)),
          for (int j in bad)
            box(
              col([
                Text(qs[j][0].join(' ')),
                Text('×  ${qs[j][1]['ABCDE'.indexOf(a[j])]}'),
                Text(
                  '✓  ${qs[j][1]['ABCDE'.indexOf(qs[j][2])]}',
                  style: const TextStyle(
                    color: Colors.teal,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ]),
            ),
        ]),
        bottom: FilledButton(
          onPressed: () => Navigator.pop(c),
          child: Text(l('Tugatish', 'Готово', 'Finish')),
        ),
      );
    }
    List q = qs[i];
    return page(
      'Unit ${ids[i].split(':')[0]}   /   Test',
      ListView(
        key: ValueKey(i),
        padding: const EdgeInsets.all(18),
        children: [
          h('${i + 1} / ${ids.length}'),
          gap,
          LinearProgressIndicator(value: (i + 1) / ids.length, color: red),
          gap,
          content(c, q[0].join(' ')),
          for (int j = 0; j < 5; j++)
            tile(
              q[1][j].replaceFirst(RegExp(r'^[A-EАВСДЕ][.)]\s*'), ''),
              () => answer('ABCDE'[j]),
              tag: 'ABCDE'[j],
              end: audio(q[1][j]),
            ),
        ],
      ),
    );
  }
}
