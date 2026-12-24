part of 'main.dart';

const modes = ['Questions for checking', 'Translate into English'];
Future<Map>? _bundle;
Future<List> translations(int u) async {
  final all = await (_bundle ??= rootBundle
      .loadString('assets/units/translations.json')
      .then((s) => jsonDecode(s) as Map));
  return all['$u'];
}

String canonical(String input) {
  final t = input
      .toLowerCase()
      .replaceAll(RegExp(r"\b(?:twenty[- ]one)\b"), '21')
      .replaceAll(RegExp(r"\bforty[- ]five\b"), '45')
      .replaceAll(RegExp(r"\bforty[- ]six\b"), '46')
      .replaceAll(RegExp(r"\btwenty[- ]five\b"), '25')
      .replaceAll(RegExp('[’‘ʼ]'), "'")
      .replaceAll(RegExp(r"\blet's\b"), 'let us')
      .replaceAll(RegExp(r"\bshan't\b"), 'shall not')
      .replaceAllMapped(
        RegExp(
          r"\b(i|you|he|she|we|they)'d (?=(?:already |just |never )?(?:been|gone|had|seen|done|read|written|eaten|left|finished|taken|met|lost|bought|brought|shown|forgotten|better)\b)",
        ),
        (m) => "${m[1]} had ",
      )
      .replaceAllMapped(
        RegExp(
          r"\b(he|she|it|there|who|what|[a-z]+)'s (?=(?:just |already |never )?(?:got|been|gone|had|seen|written|taken|bought|brought|shown|sold|lost|finished|come|stolen|broken|visited|started|arrived)\b)",
        ),
        (m) => "${m[1]} has",
      )
      .replaceAllMapped(
        RegExp(r"\b(i|you|he|she|we|they)'d\b"),
        (m) => "${m[1]} would",
      );
  const map = {
    'one': '1',
    'two': '2',
    'three': '3',
    'four': '4',
    'five': '5',
    'six': '6',
    'seven': '7',
    'eight': '8',
    'nine': '9',
    'ten': '10',
    'eleven': '11',
    'twelve': '12',
    'thirteen': '13',
    'fourteen': '14',
    'fifteen': '15',
    'sixteen': '16',
    'seventeen': '17',
    'eighteen': '18',
    'nineteen': '19',
    'twenty': '20',
    'centre': 'center',
    'centres': 'centers',
    'kilometres': 'kilometers',
    'travelling': 'traveling',
    'travelled': 'traveled',
    'neighbours': 'neighbors',
    'recognise': 'recognize',
    'recognised': 'recognized',
    'organise': 'organize',
    'organised': 'organized',
    'grey': 'gray',
    'holidaymaker': 'vacationer',
    'aeroplane': 'airplane',
    'learnt': 'learned',
    'dreamt': 'dreamed',
    'burnt': 'burned',
    'practise': 'practice',
    'theater': 'theatre',
    'neighbor': 'neighbour',
    'license': 'licence',
    'anna': 'ann',
    'dad': 'father',
    'mum': 'mother',
    'mom': 'mother',
    'telephone': 'phone',
    'thanks': 'thank you',
  };
  return norm(t)
      .replaceAll('can not', 'cannot')
      .replaceAll(RegExp(r'\bo clock\b'), '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim()
      .split(' ')
      .map((w) => map[w] ?? w)
      .join(' ');
}

class Difference {
  final String sample;
  final List<String> errors;
  Difference(this.sample, this.errors);
}

String ruleFor(String word, int pos, List<String> expected) {
  if (word == 'has' || word == 'have') {
    return 'Hozirgi zamonda he, she, it bilan has, I, we, you, they bilan have ishlatiladi.';
  }
  if (word == 'will') {
    return 'Kelasi zamondagi harakatni ifodalash uchun will va fe’lning asosiy shaklini ishlating.';
  }
  if (word == 'than') {
    return 'Ikki narsani qiyoslaganda qiyosiy sifatdan keyin than keladi.';
  }
  if (word == 'since') {
    return 'Since davomiylikning boshlanish vaqtini bildiradi.';
  }
  if (word == 'an' && pos > 0 && expected[pos - 1] == 'is') {
    return 'Kasb nomi birlikda kelganda artikl kerak. Unli tovush oldidan an qo‘yiladi.';
  }
  if (word == 'her' || word == 'him') {
    return word == 'her'
        ? 'Ayol yoki qizga nisbatan to‘ldiruvchi shaklida her ishlatiladi. Her ot oldidan ham kelishi mumkin.'
        : 'Erkak yoki o‘g‘il bolaga nisbatan to‘ldiruvchi shaklida him ishlatiladi.';
  }
  if (word == 'know' && pos > 0 && expected[pos - 1] == 'you') {
    return 'Do you so‘rog‘idan keyin asosiy fe’l kerak. Bu yerda know «tanimoq» yoki «bilmoq» degani.';
  }
  final prev = pos == 0 ? '' : expected[pos - 1];
  if (word == 'am') return 'Hozirgi zamonda I bilan am ishlatiladi.';
  if (word == 'is') {
    return 'Hozirgi zamonda he, she, it yoki birlikdagi ot bilan is ishlatiladi.';
  }
  if (word == 'are') {
    return 'You, we, they va ko‘plikdagi otlar bilan are ishlatiladi.';
  }
  if (word == 'a' || word == 'an') {
    return 'Birlikdagi sanaladigan ot oldidan artikl kerak. Unli tovush oldidan an, undosh tovush oldidan a keladi.';
  }
  if (word == 'the') {
    return 'Namunada aniq narsa nazarda tutilgani uchun the ishlatilgan.';
  }
  if (word == 'does' || word == 'do') {
    return 'Hozirgi oddiy zamonda so‘roq va inkor uchun he, she, it bilan does, boshqa shaxslar bilan do keladi.';
  }
  if (word == 'did') {
    return 'O‘tgan oddiy zamonda did dan keyin fe’l asosiy shaklda keladi.';
  }
  if (word == 'not') {
    return 'Not inkor bildiradi. Uni tushirib qoldirsangiz, gapning ma’nosi o‘zgaradi.';
  }
  if (word == 'was' || word == 'were') {
    return 'O‘tgan zamonda I, he, she, it bilan was, you, we, they bilan were ishlatiladi.';
  }
  if (word == 'of' && prev == 'afraid') {
    return 'Afraid of birikmasi kimdan yoki nimadan qo‘rqishni bildiradi.';
  }
  if (word == 'in' && prev == 'interested') {
    return 'Qiziqish interested in birikmasi bilan ifodalanadi.';
  }
  if (word == 'mice') return 'Mouse so‘zining ko‘plik shakli mice bo‘ladi.';
  if (['did', 'does', 'can', 'will', 'must', 'should'].contains(prev)) {
    return '$prev dan keyin asosiy fe’l qo‘shimchasiz keladi.';
  }
  if (word.endsWith('ing') &&
      ['am', 'is', 'are', 'was', 'were'].contains(prev)) {
    return 'Davom etayotgan harakat uchun be dan keyin fe’lga -ing qo‘shiladi.';
  }
  return 'Namunada ${prev.isEmpty ? "gap boshida" : "«$prev» dan keyin"} «$word» keladi. Ma’no va so‘z tartibini solishtiring.';
}

Difference compareEnglish(String input, List answers) {
  final got = canonical(input).split(' ')..removeWhere((s) => s.isEmpty);
  Difference? best;
  for (final String sample in answers) {
    final a = canonical(sample).split(' ');
    final n = a.length, m = got.length;
    final d = List.generate(n + 1, (i) => List.generate(m + 1, (j) => i + j));
    for (int i = 1; i <= n; i++) {
      for (int j = 1; j <= m; j++) {
        final sub = d[i - 1][j - 1] + (a[i - 1] == got[j - 1] ? 0 : 1);
        final del = d[i - 1][j] + 1, add = d[i][j - 1] + 1;
        d[i][j] = [sub, del, add].reduce((x, y) => x < y ? x : y);
      }
    }
    if (d[n][m] == 0) return Difference(sample, []);
    if (best != null && best.errors.length <= d[n][m]) continue;
    int i = n, j = m;
    final errs = <String>[];
    while (i > 0 || j > 0) {
      if (i > 0 && j > 0 && a[i - 1] == got[j - 1]) {
        i--;
        j--;
        continue;
      }
      if (j > 0 && d[i][j] == d[i][j - 1] + 1) {
        j--;
        errs.add(
          '«${got[j]}» bu joyda ${a.contains(got[j]) ? "boshqa o‘rinda kelishi kerak" : "namunada yo‘q"}.',
        );
        continue;
      }
      final missing = j == 0 || d[i][j] == d[i - 1][j] + 1;
      i--;
      final msg = missing
          ? '«${a[i]}» yetishmayapti.'
          : '«${got[--j]}» o‘rniga «${a[i]}».';
      errs.add('$msg ${ruleFor(a[i], i, a)}');
    }
    best = Difference(sample, errs.reversed.toList());
  }
  return best!;
}

class TranslatePage extends StatefulWidget {
  final int u, mode;
  final List rows;
  const TranslatePage(this.u, this.mode, this.rows, {super.key});
  @override
  State<TranslatePage> createState() => _TranslatePageState();
}

class _TranslatePageState extends State<TranslatePage> {
  final field = TextEditingController(), sc = ScrollController();
  String get base => 'tr:${widget.u}:${widget.mode}';
  late int index = val(base).clamp(0, widget.rows.length - 1);
  String get id => '$base:$index';
  int language = lang() == 'cy'
      ? 1
      : lang() == 'ru'
      ? 2
      : 0;
  Difference? diff;
  bool hint = false;
  String uz(String s) => language == 1 ? cyr(s) : s;
  @override
  void initState() {
    super.initState();
    field.text = mem['draft:$id'] ?? '';
  }

  @override
  void dispose() {
    field.dispose();
    sc.dispose();
    halt();
    super.dispose();
  }

  void jump(int x) {
    halt();
    FocusScope.of(context).unfocus();
    setState(() {
      index = x;
      diff = null;
      hint = false;
      field.text = mem['draft:$id'] ?? '';
    });
    put(base, index);
    sc.jumpTo(0);
  }

  @override
  Widget build(BuildContext c) {
    final List row = widget.rows[index], keys = row[3];
    final wrong = [
      for (int i = 0; i < widget.rows.length; i++)
        if (val('score:$base:$i') == -1) i,
    ];
    final count = [
      for (int i = 0; i < widget.rows.length; i++)
        if (val('score:$base:$i') == 1) i,
    ].length;
    final good = diff?.errors.isEmpty == true;
    return page(
      'Unit ${widget.u}   ·   ${index + 1} / ${widget.rows.length}',
      ListView(
        controller: sc,
        padding: const EdgeInsets.all(18),
        children: [
          h(modes[widget.mode], 22),
          gap,
          LinearProgressIndicator(
            value: count / widget.rows.length,
            minHeight: 6,
            borderRadius: BorderRadius.circular(5),
          ),
          gap,
          Wrap(
            spacing: 6,
            children: [
              for (int i = 0; i < 3; i++)
                ChoiceChip(
                  label: Text(['Lotin', 'Кирилл', 'Русский'][i]),
                  selected: language == i,
                  onSelected: (_) => setState(() => language = i),
                ),
            ],
          ),
          gap,
          box(
            col([
              Text(uz('Ingliz tiliga tarjima qiling')),
              gap,
              h(row[language], 19),
            ]),
          ),
          TextField(
            controller: field,
            minLines: 3,
            maxLines: 15,
            maxLength: 2500,
            autocorrect: false,
            enableSuggestions: false,
            decoration: const InputDecoration(
              hintText: 'Write in English…',
              border: OutlineInputBorder(),
            ),
            onChanged: (v) {
              put('draft:$id', v);
              setState(() => diff = null);
            },
          ),
          if (diff == null) ...[
            if (hint)
              Text('${uz('Birinchi so‘z')} · ${keys.first.split(" ").first}'),
            TextButton(
              onPressed: () => setState(() => hint = !hint),
              child: Text(uz(hint ? 'Yashirish' : 'Yordam')),
            ),
            FilledButton(
              onPressed: field.text.trim().isEmpty
                  ? null
                  : () {
                      FocusScope.of(c).unfocus();
                      setState(() => diff = compareEnglish(field.text, keys));
                      put('score:$id', diff!.errors.isEmpty ? 1 : -1);
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (sc.hasClients) {
                          sc.animateTo(
                            sc.position.maxScrollExtent.clamp(
                              0,
                              sc.offset + 220,
                            ),
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeOut,
                          );
                        }
                      });
                    },
              child: Text(uz('Tekshirish')),
            ),
          ] else ...[
            box(
              col([
                Text(
                  uz(good ? '✓  To‘g‘ri!' : 'Namuna bilan farqlar'),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: good ? Colors.teal : red,
                  ),
                ),
                for (final err in diff!.errors)
                  Padding(
                    padding: const EdgeInsets.only(top: 9),
                    child: Text(uz(err)),
                  ),
                gap,
                Row(
                  children: [
                    Expanded(child: h(diff!.sample, 17)),
                    audio(diff!.sample),
                  ],
                ),
                if (keys.length > 1)
                  ExpansionTile(
                    key: ValueKey(index),
                    tilePadding: EdgeInsets.zero,
                    title: Text(uz('Boshqa to‘g‘ri javoblar')),
                    children: [
                      for (final String s in keys)
                        if (s != diff!.sample)
                          Row(
                            children: [
                              Expanded(child: Text(s)),
                              audio(s),
                            ],
                          ),
                    ],
                  ),
                if (!good)
                  Text(uz('Boshqa to‘g‘ri tarjimalar ham bo‘lishi mumkin.')),
              ]),
            ),
            if (!good)
              FilledButton(
                onPressed: () => setState(() => diff = null),
                child: Text(uz('Qayta urinish')),
              ),
          ],
          gap,
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              IconButton(
                onPressed: index == 0 ? null : () => jump(index - 1),
                icon: const Icon(Icons.arrow_back),
              ),

              Text('✓  $count / ${widget.rows.length}'),

              TextButton(
                onPressed: () {
                  if (index + 1 < widget.rows.length) {
                    jump(index + 1);
                  } else if (wrong.isNotEmpty) {
                    jump(wrong.first);
                  } else {
                    Navigator.pop(c);
                  }
                },
                child: Text(
                  uz(
                    index + 1 < widget.rows.length
                        ? 'Keyingi →'
                        : wrong.isEmpty
                        ? 'Yakunlash'
                        : 'Takrorlash',
                  ),
                ),
              ),
            ],
          ),
          if (wrong.isNotEmpty)
            Wrap(
              spacing: 5,
              children: [
                Text(uz('Qayta ishlash  ')),
                for (final w in wrong)
                  ActionChip(label: Text('${w + 1}'), onPressed: () => jump(w)),
              ],
            ),
        ],
      ),
    );
  }
}
