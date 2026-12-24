import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
part 'study.dart';
part 'exercises.dart';
part 'translate.dart';
part 'quiz.dart';
part 'settings.dart';

const red = Color(0xffc82939), ink = Color(0xff212335);
final appKey = GlobalKey<NavigatorState>();
final messages = GlobalKey<ScaffoldMessengerState>();
final refresh = ValueNotifier(0);
final voice = FlutterTts();
late Database db;
List catalog = [], images = [];
Map<String, dynamic> mem = {};
final Map<int, List> cache = {};
String lang() => mem['lang'] ?? 'uz';
String l(String uz, String ru, String en) => switch (lang()) {
  'ru' => ru,
  'en' => en,
  'cy' => cyr(uz),
  _ => uz,
};
String cyr(String t) {
  const m = {
    'sh': 'ш',
    'ch': 'ч',
    'o‘': 'ў',
    'g‘': 'ғ',
    'yo': 'ё',
    'ya': 'я',
    'yu': 'ю',
    'ye': 'е',
    'a': 'а',
    'b': 'б',
    'd': 'д',
    'e': 'е',
    'f': 'ф',
    'g': 'г',
    'h': 'ҳ',
    'i': 'и',
    'j': 'ж',
    'k': 'к',
    'l': 'л',
    'm': 'м',
    'n': 'н',
    'o': 'о',
    'p': 'п',
    'q': 'қ',
    'r': 'р',
    's': 'с',
    't': 'т',
    'u': 'у',
    'v': 'в',
    'x': 'х',
    'y': 'й',
    'z': 'з',
    '’': 'ъ',
  };
  return t.replaceAllMapped(
    RegExp('sh|ch|o‘|g‘|yo|ya|yu|ye|[a-z’]', caseSensitive: false),
    (v) {
      final s = v[0]!, a = m[s.toLowerCase()] ?? s;
      return s.toUpperCase() == s ? a.toUpperCase() : a;
    },
  );
}

String latin(String t) {
  const src = 'абвгдеёжзийклмнопрстуфхцчшъьэюяўқғҳ';
  final letters = 'a b v g d e yo j z i y k l m n o p r s t u f x ts ch sh ’ _ e yu ya o‘ q g‘ h'
      .split(' ');
  return t.replaceAllMapped(RegExp('[А-Яа-яёЁўЎғҒқҚҳҲ]'), (x) {
    String c = x[0]!, v = c.toLowerCase();
    int i = src.indexOf(v);
    if (i < 0) return c;
    var r = letters[i];
    if (r == '_') return '';
    if (v == 'е' &&
        (x.start == 0 ||
            RegExp(
              '[^а-яёқғҳў]|[аиоуэ]',
              caseSensitive: false,
            ).hasMatch(t[x.start - 1]))) {
      r = 'ye';
    }
    return c == v ? r : r[0].toUpperCase() + r.substring(1);
  });
}

void toast(String s) {
  messages.currentState
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(s)));
}

String date([DateTime? d]) =>
    (d ?? DateTime.now()).toIso8601String().split('T').first;
int get last => mem['last'] ?? 1;
int val(String k) => mem[k] ?? 0;
String title(int u) => catalog[u - 1][0];
Future<void> put(String k, dynamic v) async {
  mem[k] = v;
  await db.insert('state', {
    'k': k,
    'v': jsonEncode(v),
  }, conflictAlgorithm: ConflictAlgorithm.replace);
}

Future<List> load(int u) async {
  if (cache.containsKey(u)) return cache[u]!;
  var data =
      jsonDecode(await rootBundle.loadString('assets/units/$u.json')) as List;
  if (cache.length >= 8) cache.remove(cache.keys.first);
  return cache[u] = data;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final index = jsonDecode(await rootBundle.loadString('assets/index.json'));
  catalog = index[0];
  images = index[1];
  db = await openDatabase(
    'grammar.db',
    version: 1,
    onCreate: (db, v) =>
        db.execute('CREATE TABLE state(k TEXT PRIMARY KEY,v TEXT NOT NULL)'),
  );
  for (final row in await db.query('state')) {
    mem[row['k'] as String] = jsonDecode(row['v'] as String);
  }
  if (mem['speechVersion'] != 1) {
    await put('voice', 'en-US');
    await put('speechVersion', 1);
  }
  runApp(const Grammar());
}

class Grammar extends StatefulWidget {
  const Grammar({super.key});
  @override
  State<Grammar> createState() => _Grammar();
}

class _Grammar extends State<Grammar> with WidgetsBindingObserver {
  late Timer timer;
  bool active = true;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    timer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (active) {
        final k = 'day:${date()}';
        put(k, val(k) + 10);
        refresh.value++;
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    active = s == AppLifecycleState.resumed;
  }

  @override
  void dispose() {
    timer.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: refresh,
    builder: (context, _, child) {
      bool dark = mem['dark'] == true;
      final theme = ThemeData(
        useMaterial3: true,
        brightness: dark ? Brightness.dark : Brightness.light,
        colorSchemeSeed: red,
        scaffoldBackgroundColor: dark
            ? const Color(0xff17181e)
            : const Color(0xfff7f6f3),
        cardColor: dark ? const Color(0xff292b33) : Colors.white,
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: red,
            foregroundColor: Colors.white,
            minimumSize: const Size(54, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
        ),
      );
      return MaterialApp(
        navigatorKey: appKey,
        scaffoldMessengerKey: messages,
        debugShowCheckedModeBanner: false,
        title: 'English Grammar In Use',
        theme: theme,
        builder: (c, w) => MediaQuery(
          data: MediaQuery.of(c).copyWith(
            textScaler: TextScaler.linear((mem['size'] ?? 1.0).toDouble()),
          ),
          child: w!,
        ),
        home: const Shell(),
      );
    },
  );
}

Future<void> go(Widget w) async {
  await appKey.currentState!.push(MaterialPageRoute(builder: (_) => w));
  refresh.value++;
}

Future<void> openUnit(int u) async {
  await put('last', u);
  final data = await load(u);
  await go(Unit(u, data));
}

Color accent(BuildContext c) =>
    Theme.of(c).brightness == Brightness.dark ? const Color(0xffff959e) : red;
Widget h(String s, [double size = 21]) => Text(
  s,
  style: TextStyle(fontWeight: FontWeight.w800, fontSize: size, height: 1.27),
);
Widget box(Widget w, {Color? color, EdgeInsets? padding}) => Builder(
  builder: (c) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 11),
    padding: padding ?? const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: color ?? Theme.of(c).cardColor,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Material(type: MaterialType.transparency, child: w),
  ),
);
Widget tile(
  String s,
  VoidCallback? action, {
  IconData? icon,
  String? sub,
  String? tag,
  Widget? end,
}) => Builder(
  builder: (c) => box(
    ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      leading: icon != null
          ? Icon(icon, color: accent(c))
          : tag != null
          ? Text(
              tag,
              style: TextStyle(color: accent(c), fontWeight: FontWeight.bold),
            )
          : null,
      title: h(s, 16),
      subtitle: sub == null ? null : Text(sub),
      trailing:
          end ??
          (action != null ? Icon(Icons.chevron_right, color: accent(c)) : null),
      onTap: action,
    ),
    padding: EdgeInsets.zero,
  ),
);
Widget page(String s, Widget body, {List<Widget>? actions, Widget? bottom}) =>
    Scaffold(
      appBar: AppBar(title: h(s, 18), actions: actions),
      body: SafeArea(child: body),
      bottomNavigationBar: bottom == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
                child: bottom,
              ),
            ),
    );
Widget col(List<Widget> w) =>
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: w);
Widget scroll(List<Widget> w) =>
    ListView(padding: const EdgeInsets.all(18), children: w);
const gap = SizedBox(height: 18);

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _Shell();
}

class _Shell extends State<Shell> {
  int tab = 0;
  @override
  Widget build(BuildContext c) => ValueListenableBuilder(
    valueListenable: refresh,
    builder: (context, _, child) {
      final labels = [
        l('Asosiy', 'Главная', 'Home'),
        l('Darslar', 'Уроки', 'Lessons'),
        l('Statistika', 'Статистика', 'Stats'),
        l('Sozlamalar', 'Настройки', 'Settings'),
      ];
      return Scaffold(
        body: SafeArea(
          child: [home(c), const Library(), stats(c), const Settings()][tab],
        ),
        bottomNavigationBar: NavigationBar(
          height: 72,
          indicatorColor: accent(c).withValues(alpha: .14),
          selectedIndex: tab,
          onDestinationSelected: (i) => setState(() => tab = i),
          destinations: [
            for (int i = 0; i < 4; i++)
              NavigationDestination(
                icon: Icon(
                  [
                    Icons.home_outlined,
                    Icons.menu_book,
                    Icons.bar_chart,
                    Icons.tune,
                  ][i],
                  color: tab == i ? accent(c) : null,
                ),
                label: labels[i],
              ),
          ],
        ),
      );
    },
  );
}

int get completed => List.generate(
  catalog.length,
  (i) => i + 1,
).where((u) => mem['done:$u'] == true).length;
Widget home(BuildContext c) {
  int u = last, goal = mem['goal'] ?? 10, mins = val('day:${date()}') ~/ 60;
  final due = dueList();
  return scroll([
    h('English Grammar In Use', 25),
    const SizedBox(height: 7),
    Text(
      'LEVEL 1    /    ${catalog.length} ${l("ta dars", "уроков", "lessons")}',
      style: TextStyle(color: accent(c), fontWeight: FontWeight.bold),
    ),
    gap,
    Container(
      decoration: BoxDecoration(
        color: red,
        borderRadius: BorderRadius.circular(23),
      ),
      padding: const EdgeInsets.all(20),
      child: col([
        Text(
          '${u.toString().padLeft(2, "0")}   •   ${l("Davom ettirish", "Продолжить", "Continue").toUpperCase()}',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
        gap,
        Row(
          children: [
            Expanded(
              child: Text(
                title(u),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: title(u).length < 16 ? 29 : 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Books(),
          ],
        ),
        gap,
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: red,
          ),
          onPressed: () => openUnit(u),
          child: Row(
            children: [
              Expanded(
                child: h(
                  l('Darsga qaytish', 'Продолжить урок', 'Resume lesson'),
                  16,
                ),
              ),
              const Icon(Icons.arrow_forward),
            ],
          ),
        ),
      ]),
    ),
    gap,
    gap,
    Row(
      children: [
        Expanded(
          child: h(l('Bugungi maqsad', 'Цель на сегодня', 'Daily goal'), 19),
        ),
        Text(
          '$mins / $goal min',
          style: TextStyle(color: accent(c), fontWeight: FontWeight.bold),
        ),
      ],
    ),
    gap,
    Row(
      children: [
        for (int i = 0; i < 10; i++)
          Expanded(
            child: Container(
              height: 10,
              margin: const EdgeInsets.only(right: 4),
              decoration: BoxDecoration(
                color: i * goal < mins * 10 ? red : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          ),
      ],
    ),
    const SizedBox(height: 10),
    Text(
      mins >= goal
          ? l('Maqsadga erishdingiz!', 'Цель достигнута!', 'Goal reached!')
          : '${goal - mins} ${l("daqiqa qoldi", "мин. осталось", "min left")}',
    ),
    gap,
    h(l('Mashq va nazorat', 'Практика', 'Practice')),
    gap,
    tile(
      l('Mashq qilish', 'Упражнения', 'Exercises'),
      () async => go(ExerciseBook(u, await load(u))),
      icon: Icons.edit_outlined,
      end: Text('Unit $u  →'),
    ),
    tile(
      l('Test ishlash', 'Тесты', 'Tests'),
      () => testsMenu(u),
      icon: Icons.check,
      end: const Text('→'),
    ),
    if (due.isNotEmpty)
      tile(
        '${l("Takrorlash", "Повторение", "Review")} · ${due.length}',
        () => startQuiz(due, 'review'),
        icon: Icons.repeat,
      ),
    tile(
      l('Darsga oid lug‘atlar', 'Словарь урока', 'Lesson vocabulary'),
      () async => section(u, 5, await load(u)),
      icon: Icons.translate,
    ),
    Text(
      '${l("Tugallangan darslar", "Пройдено", "Completed")}    $completed / ${catalog.length}',
    ),
  ]);
}

class Books extends StatelessWidget {
  const Books({super.key});
  @override
  Widget build(BuildContext c) => SizedBox(
    width: 93,
    height: 113,
    child: Stack(
      children: [
        for (int i = 2; i >= 0; i--)
          Positioned(
            left: i * 10,
            top: 16 - i * 8,
            child: Container(
              width: 72,
              height: 96,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(9),
                color: const [
                  Color(0xfffff2dd),
                  Color(0xffffb9b5),
                  Color(0xffeb6971),
                ][i],
              ),
              child: i > 0
                  ? null
                  : const Text(
                      'Aa',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: red,
                        decoration: TextDecoration.underline,
                        decorationColor: red,
                      ),
                    ),
            ),
          ),
      ],
    ),
  );
}

class Library extends StatefulWidget {
  const Library({super.key});
  @override
  State<Library> createState() => _Library();
}

class _Library extends State<Library> {
  String query = '';
  bool marked = false;
  @override
  Widget build(BuildContext c) {
    final ids = [
      for (int i = 1; i <= catalog.length; i++)
        if (('$i ${title(i)}').toLowerCase().contains(query) &&
            (!marked || mem['mark:$i'] == true))
          i,
    ];
    return Padding(
      padding: const EdgeInsets.all(18),
      child: col([
        Row(
          children: [
            Expanded(child: h(l('Darslar', 'Уроки', 'Lessons'), 25)),
            IconButton(
              onPressed: () => setState(() => marked = !marked),
              icon: Icon(marked ? Icons.bookmark : Icons.bookmark_border),
            ),
          ],
        ),
        TextField(
          onChanged: (q) => setState(() => query = q.toLowerCase().trim()),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            hintText: l(
              'Mavzu yoki raqam',
              'Тема или номер',
              'Topic or number',
            ),
          ),
        ),
        gap,
        Expanded(
          child: ListView.builder(
            itemCount: ids.length,
            itemBuilder: (c, i) {
              int u = ids[i];
              return tile(
                title(u),
                () => openUnit(u),
                tag: u.toString().padLeft(2, '0'),
                end: Icon(
                  mem['done:$u'] == true
                      ? Icons.check_circle
                      : mem['mark:$u'] == true
                      ? Icons.bookmark
                      : u == last
                      ? Icons.play_circle
                      : Icons.chevron_right,
                  color: accent(c),
                ),
              );
            },
          ),
        ),
      ]),
    );
  }
}

List<String> labels() => [
  l('Darsning to‘liq izohi', 'Объяснение урока', 'Full lesson'),
  l('Qoida va misollar', 'Правила и примеры', 'Rules and examples'),
  l('Nazorat savollari', 'Вопросы', 'Check yourself'),
  l('Mashqlar', 'Упражнения', 'Exercises'),
  l('Test', 'Тест', 'Test'),
  l('Darsga oid lug‘atlar', 'Словарь урока', 'Lesson vocabulary'),
];

class Unit extends StatefulWidget {
  final int u;
  final List data;
  const Unit(this.u, this.data, {super.key});
  @override
  State<Unit> createState() => _Unit();
}

class _Unit extends State<Unit> {
  @override
  Widget build(BuildContext c) {
    int u = widget.u;

    String k = 'mark:$u', n = 'note:$u', done = 'done:$u';
    return page(
      'Unit $u',
      scroll([
        h(title(u), 24),
        gap,
        tile(labels()[0], () => section(u, 0, widget.data), tag: '01'),
        tile(labels()[5], () => section(u, 5, widget.data), tag: '02'),
        tile('Exercises', () => go(ExerciseBook(u, widget.data)), tag: '03'),
        tile(modes[0], () => section(u, 2, widget.data), tag: '04'),
        tile(modes[1], () => section(u, 3, widget.data), tag: '05'),
        tile(labels()[4], () => testsMenu(u), tag: '06'),
        TextFormField(
          initialValue: mem[n],
          onChanged: (v) => put(n, v),
          maxLines: 3,
          decoration: InputDecoration(
            labelText: l('Shaxsiy eslatma', 'Заметка', 'My note'),
            border: const OutlineInputBorder(),
          ),
        ),
        gap,
        CheckboxListTile(
          value: mem[done] == true,
          onChanged: (v) => setState(() {
            put(done, v);
          }),
          title: Text(l('Dars tugallandi', 'Урок пройден', 'Completed')),
        ),
        if (u < catalog.length)
          tile('Unit ${u + 1}   →', () => openUnit(u + 1)),
      ]),
      actions: [
        IconButton(
          onPressed: () => setState(() {
            put(k, mem[k] != true);
          }),
          icon: Icon(mem[k] == true ? Icons.bookmark : Icons.bookmark_outline),
        ),
      ],
    );
  }
}

Future<void> section(int u, int i, List data) async {
  if (i == 2 || i == 3) {
    final rows = await translations(u);
    await go(TranslatePage(u, i - 2, rows[i - 2]));
    return;
  }
  List items = i == 0 ? [...data[1][0], ...data[1][1]] : data[1][i];
  if (i == 4) {
    await testsMenu(u);
    return;
  }
  await go(i == 5 ? Words(u, items) : Reader(u, i, items));
}
