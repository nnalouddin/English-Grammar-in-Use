part of 'main.dart';

String norm(String s) => s
    .toLowerCase()
    .replaceAll(RegExp('[’‘ʼ]'), "'")
    .replaceAll("won't", "will not")
    .replaceAll("can't", "cannot")
    .replaceAll("n't", " not")
    .replaceAll("'m", " am")
    .replaceAll("'re", " are")
    .replaceAll("'ll", " will")
    .replaceAll("'ve", " have")
    .replaceAll("'s", " is")
    .replaceAll(RegExp('[^a-z0-9а-яёҳўғқ]+'), ' ')
    .replaceAll('favourite', 'favorite')
    .replaceAll('colour', 'color')
    .trim();
int speechId = 0;
void halt() {
  speechId++;
  voice.stop();
}

Future<bool> speak(String s) async {
  if (!RegExp('[a-zA-Z]').hasMatch(s)) return false;
  try {
    await voice.stop();
    final list = await voice.getVoices as List;
    final local = list
        .where(
          (v) =>
              v['locale'].toString().startsWith('en') &&
              (!Platform.isAndroid || v['network_required'] == '0'),
        )
        .toList();
    final v = local.firstWhere(
      (v) =>
          v['locale'].toString().replaceAll('_', '-') ==
              (mem['voice'] ?? 'en-US') &&
          !v['features'].toString().contains('notInstalled'),
    );
    if (await voice.setVoice({'name': v['name'], 'locale': v['locale']}) != 1 &&
        Platform.isAndroid) {
      throw StateError('voice');
    }
    await voice.setSpeechRate(.5 * (mem['speed'] ?? 1.0));
    await voice.awaitSpeakCompletion(true);
    return await voice.speak(
          s.replaceAll(RegExp('[а-яёқғўҳА-ЯЁҚҒЎҲ]+'), ' '),
        ) ==
        1;
  } catch (_) {
    toast(
      l(
        mem['voice'] == 'en-GB'
            ? 'English (UK) offline ovozini o‘rnating'
            : 'Telefon sozlamalaridan English (US) offline ovozini o‘rnating',
        'Установите английский голос офлайн',
        'Install an offline English voice',
      ),
    );
    return false;
  }
}

Widget audio(String s) => IconButton(
  tooltip: 'Listen',
  onPressed: () {
    speechId++;
    speak(s);
  },
  icon: const Icon(Icons.volume_up_outlined),
);
Future<void> lookup(BuildContext c, String token) async {
  String w = norm(token);
  List? found;
  for (int i = 0; i < 114; i++) {
    final v = (await load((last - 1 + i) % 114 + 1))[1][5] as List;
    for (List a in v) {
      if (norm(a[0]) == w ||
          norm(a[0].toString().replaceAll(RegExp(r'\(.*?\)'), '')) == w) {
        found = a;
        break;
      }
    }
    if (found != null) break;
  }
  if (!c.mounted) return;
  final a = found;
  showModalBottomSheet(
    context: c,
    builder: (_) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(child: h(token)),
                audio(token),
              ],
            ),
            Text(
              a == null
                  ? l(
                      'Lug‘atda topilmadi',
                      'Нет в словаре',
                      'Not in dictionary',
                    )
                  : '${a[1]} · ${a[2]}\n${a[3]}\n${a[4]}',
            ),
          ],
        ),
      ),
    ),
  );
}

Widget content(BuildContext c, dynamic item, {bool active = false}) {
  if (item is int) {
    final path = 'assets/pics/${images[item]}';
    return box(
      InkWell(
        onTap: () => go(
          page(
            'Unit $last',
            InteractiveViewer(
              maxScale: 8,
              child: Center(child: Image.asset(path)),
            ),
          ),
        ),
        child: Image.asset(path, fit: BoxFit.contain, cacheWidth: 1200),
      ),
    );
  }
  if (item is List) {
    final n = item.fold<int>(1, (a, r) => max(a, r.length as int));
    return box(
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Table(
          defaultColumnWidth: FixedColumnWidth(
            n == 3 && item.first.isNotEmpty && item.first.first == "Subject"
                ? 94
                : n == 1
                ? 295
                : n == 2
                ? 145
                : 130,
          ),
          border: TableBorder.all(color: Colors.grey.withValues(alpha: .25)),
          children: [
            for (final row in item)
              TableRow(
                children: [
                  for (int i = 0; i < n; i++)
                    Padding(
                      padding: const EdgeInsets.all(9),
                      child: InkWell(
                        onTap: i < row.length ? () => speak(row[i]) : null,
                        child: Text(
                          i < row.length ? row[i] : '',
                          style: TextStyle(
                            fontWeight: i == 0 ? FontWeight.w600 : null,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
      padding: const EdgeInsets.all(8),
    );
  }
  String s = item.toString();
  bool en = RegExp(r'[a-zA-Z]{2}').hasMatch(s);
  return box(
    col([
      if (RegExp('[ўқғҳЎҚҒҲ]').hasMatch(s) && lang() == 'uz') ...[
        Text(latin(s), style: const TextStyle(fontSize: 17, height: 1.45)),
        const Divider(),
      ],
      if (en)
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final word in s.split(' '))
              InkWell(
                onTap: RegExp('[a-zA-Z]').hasMatch(word)
                    ? () => lookup(c, word)
                    : null,
                child: Text(
                  '$word ',
                  style: const TextStyle(fontSize: 17, height: 1.55),
                ),
              ),
            audio(s),
          ],
        )
      else
        SelectableText(s, style: const TextStyle(fontSize: 16, height: 1.5)),
    ]),
    color: active ? accent(c).withValues(alpha: .18) : null,
  );
}

class Reader extends StatefulWidget {
  final int u, i;
  final List items;
  const Reader(this.u, this.i, this.items, {super.key});
  @override
  State<Reader> createState() => _Reader();
}

class _Reader extends State<Reader> {
  int pos = 0;
  bool playing = false, repeat = false;
  final sc = ScrollController();
  late final keys = List.generate(widget.items.length, (_) => GlobalKey());
  @override
  void dispose() {
    halt();
    sc.dispose();
    super.dispose();
  }

  Future<void> play() async {
    if (playing) {
      halt();
      setState(() => playing = false);
      return;
    }
    final id = ++speechId;
    setState(() => playing = true);
    while (mounted && id == speechId && pos < widget.items.length) {
      final v = widget.items[pos];
      if (v is! int && RegExp('[a-zA-Z]{2}').hasMatch('$v')) {
        final k = keys[pos].currentContext;
        if (k != null && k.mounted) {
          Scrollable.ensureVisible(
            k,
            duration: const Duration(milliseconds: 250),
            alignment: .2,
          );
        }
        if (!await speak(
          v is List ? v.expand((r) => r as List).join('. ') : '$v',
        )) {
          break;
        }
        if (id != speechId || !mounted) break;
        if (repeat) continue;
      }
      if (mounted) setState(() => pos++);
    }
    if (mounted) {
      setState(() {
        playing = false;
        if (pos >= widget.items.length) pos = 0;
      });
    }
  }

  @override
  Widget build(BuildContext c) => page(
    labels()[widget.i],
    SingleChildScrollView(
      controller: sc,
      padding: const EdgeInsets.all(16),
      child: col([
        if (widget.i == 0) ...[
          const Text('Level 1'),
          h('Unit ${widget.u}'),
          h(
            widget.u == 1
                ? 'Verb to be in Present Simple (Indefinite)'
                : title(widget.u),
          ),
        ] else
          h(title(widget.u)),
        gap,
        for (int j = 0; j < widget.items.length; j++)
          KeyedSubtree(
            key: keys[j],
            child: content(c, widget.items[j], active: playing && j == pos),
          ),
      ]),
    ),
    bottom: Row(
      children: [
        IconButton(
          onPressed: () {
            halt();
            setState(() {
              pos = 0;
              playing = false;
            });
            sc.jumpTo(0);
          },
          icon: const Icon(Icons.skip_previous),
        ),
        Expanded(
          child: FilledButton.icon(
            onPressed: play,
            icon: Icon(playing ? Icons.pause : Icons.play_arrow),
            label: Text(playing ? 'Pause' : l('Tinglash', 'Слушать', 'Listen')),
          ),
        ),
        IconButton(
          onPressed: () => setState(() => repeat = !repeat),
          icon: Icon(Icons.repeat_one, color: repeat ? accent(c) : null),
        ),
        TextButton(
          onPressed: () => setState(() {
            double v = mem['speed'] ?? 1.0;
            put('speed', v >= 1.25 ? .75 : v + .25);
          }),
          child: Text('${mem['speed'] ?? 1.0}×'),
        ),
      ],
    ),
  );
}

const unitOneStarts = [0, 6, 14, 21, 28, 34, 43];
const roman = ['I', 'II', 'III', 'IV', 'V', 'VI'];
bool unitOneCorrect(int index, String input, List answers) {
  if (index < 6) {
    String clean(String s) => s
        .trim()
        .toLowerCase()
        .replaceAll(RegExp('[’‘ʼ]'), "'")
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(RegExp(r'[.!?]+$'), '');
    return answers.any((s) => clean(s) == clean(input));
  }
  if (index >= 21 && index < 28) return false;
  return answers.any((s) => norm(s) == norm(input));
}
