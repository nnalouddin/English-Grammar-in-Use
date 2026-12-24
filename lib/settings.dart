part of 'main.dart';

Widget stats(BuildContext c) {
  int days = 0;
  DateTime now = DateTime.now();
  if (val('day:${date()}') == 0) now = now.subtract(const Duration(days: 1));
  while (val('day:${date(now.subtract(Duration(days: days)))}') > 0) {
    days++;
  }
  final units = List.generate(
    catalog.length,
    (i) => i + 1,
  ).where((u) => val('tries:$u') > 0).toList();
  int count(String prefix) => units.fold(0, (a, u) => a + val('$prefix:$u'));
  final total = count('tries'), ok = total - count('err');
  units.sort(
    (a, b) => (val('err:$b') / val('tries:$b')).compareTo(
      val('err:$a') / val('tries:$a'),
    ),
  );
  return scroll([
    h(l('Statistika', 'Статистика', 'Statistics'), 26),
    gap,
    box(
      col([
        h('$completed / ${catalog.length}'),
        gap,
        LinearProgressIndicator(value: completed / catalog.length, color: red),
        gap,
        Text('${l("Ketma-ket kunlar", "Дней подряд", "Day streak")} · $days'),
        Text('${l("To‘g‘ri javoblar", "Верно", "Correct")} · $ok / $total'),
        Text(
          '${l("Yodlangan so‘zlar", "Выучено слов", "Words learned")} · ${mem.entries.where((e) => e.key.startsWith("word:") && e.value == 1).length}',
        ),
        if (completed > 0 || days >= 3 || ok >= 10)
          const Icon(Icons.emoji_events, color: Colors.orange, size: 44),
      ]),
    ),
    gap,
    h(l('Oxirgi 7 kun', 'Последние 7 дней', 'Last 7 days')),
    gap,
    box(
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (int i = 6; i >= 0; i--)
            bar(DateTime.now().subtract(Duration(days: i))),
        ],
      ),
    ),
    gap,
    h(l('Takrorlash kerak', 'Повторить', 'Needs practice')),
    gap,
    for (final u in units)
      if (val('err:$u') > 0)
        tile(
          title(u),
          () => openUnit(u),
          tag: '$u',
          sub:
              '${val("err:$u")} / ${val("tries:$u")}   ${l("xato", "ошибок", "errors")}',
        ),
  ]);
}

Widget bar(DateTime d) {
  int m = val('day:${date(d)}') ~/ 60;
  return Column(
    children: [
      Text('$m'),
      Container(
        width: 18,
        height: min(100, 4 + m * 4).toDouble(),
        decoration: BoxDecoration(
          color: red,
          borderRadius: BorderRadius.circular(6),
        ),
      ),
      Text('${d.day}'),
    ],
  );
}

final alerts = FlutterLocalNotificationsPlugin();
Future<void> reminder(TimeOfDay? time) async {
  try {
    await alerts.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
    );
    if (time == null) {
      await alerts.cancel(id: 1);
      await put('alert', null);
      return;
    }
    final allowed = await alerts
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
    if (allowed == false) throw Exception();
    tzdata.initializeTimeZones();
    final zone = await FlutterTimezone.getLocalTimezone();
    final loc = tz.getLocation(zone.identifier);
    final now = tz.TZDateTime.now(loc);
    var when = tz.TZDateTime(
      loc,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );
    if (!when.isAfter(now)) {
      when = tz.TZDateTime(
        loc,
        now.year,
        now.month,
        now.day + 1,
        time.hour,
        time.minute,
      );
    }
    await alerts.zonedSchedule(
      id: 1,
      scheduledDate: when,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'practice',
          'Grammar',
          importance: Importance.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      title: 'English Grammar In Use',
      body: l(
        'Bugungi darsni davom ettiring',
        'Продолжите урок',
        'Continue your lesson',
      ),
    );
    await put(
      'alert',
      '${time.hour.toString().padLeft(2, "0")}:${time.minute.toString().padLeft(2, "0")}',
    );
  } catch (_) {
    toast(
      l(
        'Eslatma sozlanmadi. Ruxsatni tekshiring.',
        'Проверьте разрешения',
        'Check notification permissions',
      ),
    );
  }
}

Future<void> backup(BuildContext c, bool restore) async {
  try {
    if (!restore) {
      final uri = await FilePicker.saveFile(
        fileName: 'grammar-${date()}.json',
        bytes: Uint8List.fromList(
          utf8.encode(jsonEncode({'format': 'grammar-v1', 'progress': mem})),
        ),
        mimeType: 'application/json',
      );
      if (uri == null) return;
    } else {
      final files = await FilePicker.pickFiles();
      if (files.isEmpty) return;
      final data = jsonDecode(utf8.decode(await files.first.readAsBytes()));
      if (data['format'] != 'grammar-v1' ||
          data['progress'] is! Map<String, dynamic>) {
        throw const FormatException();
      }
      final v = Map<String, dynamic>.from(data['progress']);
      if ((v['last'] ?? 1) < 1 || (v['last'] ?? 1) > catalog.length) {
        throw const FormatException();
      }
      if (!c.mounted) return;
      if (await showDialog<bool>(
            context: c,
            builder: (c) => AlertDialog(
              title: Text(
                l(
                  'Natijalarni nusxadan tiklaysizmi?',
                  'Заменить данные копией?',
                  'Replace progress with backup?',
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(c, false),
                  child: const Icon(Icons.close),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(c, true),
                  child: const Icon(Icons.check),
                ),
              ],
            ),
          ) !=
          true) {
        return;
      }
      v['alert'] = mem['alert'];
      await db.transaction((t) async {
        await t.delete('state');
        final b = t.batch();
        v.forEach((k, x) => b.insert('state', {'k': k, 'v': jsonEncode(x)}));
        await b.commit(noResult: true);
      });
      mem = v;
      refresh.value++;
    }
    toast(l('Tayyor', 'Готово', 'Done'));
  } catch (e) {
    toast(l('Faylni tekshiring', 'Проверьте файл', 'Check the file'));
  }
}

class Settings extends StatefulWidget {
  const Settings({super.key});
  @override
  State<Settings> createState() => _Settings();
}

class _Settings extends State<Settings> {
  Widget choice(String key, String label, Map<dynamic, String> values) => box(
    col([
      h(label, 16),
      DropdownButton<dynamic>(
        isExpanded: true,
        value: mem[key] ?? values.keys.first,
        items: [
          for (var k in values.keys)
            DropdownMenuItem(value: k, child: Text(values[k]!)),
        ],
        onChanged: (v) {
          put(key, v);
          refresh.value++;
        },
      ),
    ]),
  );
  @override
  Widget build(BuildContext c) => scroll([
    h(l('Sozlamalar', 'Настройки', 'Settings'), 25),
    gap,
    choice('lang', l('Til va yozuv', 'Язык', 'Language'), {
      'uz': 'O‘zbekcha',
      'cy': 'Ўзбекча',
      'ru': 'Русский',
      'en': 'English',
    }),
    box(
      SwitchListTile(
        title: Text(l('Tungi rejim', 'Тёмная тема', 'Dark theme')),
        value: mem['dark'] == true,
        onChanged: (v) {
          put('dark', v);
          refresh.value++;
        },
      ),
    ),
    choice('size', l('Shrift', 'Шрифт', 'Text size'), {
      1.0: '100%',
      1.15: '115%',
      1.3: '130%',
    }),
    choice('goal', l('Kunlik maqsad', 'Цель на день', 'Daily goal'), {
      10: '10 min',
      5: '5 min',
      15: '15 min',
      20: '20 min',
      30: '30 min',
      60: '60 min',
    }),
    choice('voice', l('Offline ovoz', 'Голос', 'Speech'), {
      'en-US': 'English · US',
      'en-GB': 'English · UK',
    }),
    choice('speed', l('Tezlik', 'Скорость', 'Speed'), {
      1.0: '1×',
      0.75: '0.75×',
      1.25: '1.25×',
    }),
    tile(
      l('Ovozni sinash', 'Проверить голос', 'Test voice'),
      () => speak('Welcome to English Grammar in Use.'),
      icon: Icons.volume_up,
    ),
    tile(
      l('Eslatma', 'Напоминание', 'Reminder'),
      () async {
        final time = await showTimePicker(
          context: c,
          initialTime: const TimeOfDay(hour: 19, minute: 30),
        );
        if (time != null) {
          await reminder(time);
          refresh.value++;
        }
      },
      sub: mem['alert'],
      icon: Icons.alarm,
    ),
    if (mem['alert'] != null)
      tile(l('Eslatmani o‘chirish', 'Выключить', 'Disable reminder'), () async {
        await reminder(null);
        refresh.value++;
      }),
    tile(
      l('Zaxira nusxa olish', 'Сохранить копию', 'Export backup'),
      () => backup(c, false),
      icon: Icons.save_outlined,
    ),
    tile(
      l('Nusxadan tiklash', 'Восстановить', 'Restore backup'),
      () => backup(c, true),
      icon: Icons.restore,
    ),
  ]);
}
