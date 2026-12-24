# English Grammar In Use

Ingliz tili grammatikasini telefonda o‘rganish uchun Flutter ilovasi. Darsni o‘qing, inglizcha gaplarni tinglang, mashqlarni bajaring va xatolaringizni takrorlang. Natijalar telefondagi SQLite bazasida saqlanadi. Hisob ochish va server kerak emas.

**Ochiq demo** bitta mustaqil darsni o‘z ichiga oladi. Unda `am / is / are` mavzusi, uchta lug‘at kartochkasi, ikkita mashq, ikkita tarjima topshirig‘i va o‘nta test savoli bor. Shaxsiy 114 darslik to‘plam, kitob fayllari, tayyor APK va imzolash kalitlari repozitoriyga kiritilmagan. Bu mustaqil loyiha.

[Androidga o‘rnatish](#androidga-ornatish) · [Birinchi dars](#birinchi-dars) · [Ovoz](#ovoz) · [Zaxira nusxa](#zaxira-nusxa) · [Yangi dars](#yangi-dars) · [Muammolar](#muammolar)

## Androidga o‘rnatish

Birinchi yig‘ish uchun kompyuter va paketlarni yuklashga internet kerak bo‘lishi mumkin. Darslar APK ichida saqlanadi. Telefon Android 8.0 yoki yangiroq versiyada ishlashi kerak.

### 1. Ish muhitini tayyorlash

Git, Flutter SDK va Android Studio o‘rnating. [Flutter o‘rnatish yo‘riqnomasi](https://docs.flutter.dev/install) orqali operatsion tizimingizni tanlang. Loyiha Dart 3.13.4 yoki undan yangi 3.x, Flutter 3.44 yoki yangiroq mos versiya va Android SDK Platform 37 bilan ishlashga sozlangan. Gradle uchun Android Studio tarkibidagi JDKdan foydalaning.

Android Studio → SDK Manager oynasida Android SDK Platform 37, Platform-Tools va Command-line Tools o‘rnatilganini tekshiring. Terminalda quyidagilarni bajaring.

```sh
flutter --version
flutter doctor -v
flutter doctor --android-licenses
```

Android litsenziyalarini o‘qib chiqing. So‘ng `flutter doctor -v` orqali Android toolchain holatini qayta tekshiring.

### 2. Loyihani olish

```sh
git clone https://github.com/nnalouddin/English-Grammar-in-Use.git
cd English-Grammar-in-Use
flutter pub get
flutter analyze
flutter test
```

Buyruqlarni `pubspec.yaml` joylashgan papkada bajaring. ZIP yuklasangiz, avval arxivni oching.

### 3. Telefonda ishga tushirish

1. Telefonda dasturchi sozlamalarini va USB debugging rejimini yoqing. USB orqali kompyuterga ulang va faqat o‘zingiz ishonadigan kompyuterga ruxsat bering.
2. Emulyatordan foydalansangiz, Android Studio → Device Manager orqali virtual telefonni ishga tushiring.
3. Terminalda qurilmalarni ko‘ring va ilovani oching.

```sh
flutter devices
flutter run
```

Bir nechta qurilma bo‘lsa, masalan, `flutter run -d emulator-5554` buyrug‘idagi identifikatorni o‘zingizning qurilmangizga almashtiring. Android menyusida ilova **Grammar Demo** nomi bilan chiqadi. Uning identifikatori `uz.grammar.grammar_mobile.demo`.

### 4. APK faylini olish

```sh
flutter build apk --debug
```

Natija `build/app/outputs/flutter-apk/app-debug.apk` fayliga yoziladi. Uni Android telefoniga ko‘chirib oching. USB orqali o‘rnatish uchun quyidagi buyruq ham ishlaydi.

```sh
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```

Bu sinov uchun yig‘ilgan APK. Release yaratishda o‘z kalitingiz bilan imzolang. Mavjud Gradle sozlamasi `android/owner.jks` va `android/private.properties` fayllarini kutadi. Kalit nomi `grammar`, mahalliy konfiguratsiya satri `password=...`. Ushbu sozlamada kalit va ombor paroli bir xil bo‘lishi kerak. Ularni Gitga qo‘shmang. Imzolashni sozlagach, `flutter build apk --release` buyrug‘ini bajaring. Oldingi o‘rnatmani yangilash uchun ilova identifikatori va imzolash kaliti mos bo‘lishi kerak.

### iPhone

`ios/` papkasida Flutter iOS loyihasi bor. Mac, Xcode va mos Apple imzolash sozlamalari kerak. `flutter pub get` dan so‘ng Xcode’da `ios/Runner.xcworkspace` ni oching. Runner → Signing & Capabilities bo‘limida jamoani hamda o‘zingizning Bundle Identifier qiymatingizni tanlang. Qurilmani tanlab Run tugmasini bosing. Ushbu demo iPhone’da sinovdan o‘tkazilmagan.

## Birinchi dars

**Darslar → Unit 1** ni oching. Dars menyusida oltita bo‘lim bor.

| Bo‘lim | Qanday foydalaniladi |
| --- | --- |
| 01 · Darsning to‘liq izohi | Jadvalni o‘qing. `I` bilan `am`, `he / she / it` bilan `is` ishlatilishiga e’tibor bering. |
| 02 · Darsga oid lug‘atlar | Kartochkani tanlang, ma’nosini eslang va tarjimani oching. `darvoza` uchun `gate` deb yozing. Xato so‘zlar takrorlashga qaytadi. |
| 03 · Exercises | 1.1 kartasida barcha javoblarni tartib bilan `am`, `is`, `are` deb kiriting. **Tekshirish** tugmasi butun kartani baholaydi. 1.2 da qisqa shakllarni yozing. |
| 04 · Questions for checking | “Darvoza ochiqmi?” savolini `Is the gate open?` deb tarjima qiling. |
| 05 · Translate into English | “Biz tayyormiz” uchun `We are ready.` yoki `We're ready.` ni sinab ko‘ring. |
| 06 · Test | O‘nta savolga javob bering. Kamida 7 ta to‘g‘ri javob 70% beradi. Yakunda xatolarni ko‘ring. |

Mashq raqami butun kartani bildiradi. Kartani pastga surib barcha bandlarni ko‘rasiz. Xato javob ostida namuna chiqadi. Erkin javobli bandlar ballga kirmaydi. Tarjima tekshiruvi saqlangan javoblar bilan taqqoslaydi. Mazmunan to‘g‘ri boshqa tarjima ham ro‘yxatda bo‘lmasa, farq sifatida ko‘rsatilishi mumkin.

Dars menyusida xatcho‘p qo‘ying, shaxsiy eslatma yozing va tugatgach **Dars tugallandi** belgisini yoqing. Statistikada natijani kuzating. Xato test savollari 1, 3 va 7 kundan keyin takrorlash uchun qaytadi. 30 savollik bo‘lim testi kamida 10 ta dars bo‘lganda ko‘rinadi.

## Ovoz

1. Telefon sozlamalarida “Text-to-speech” yoki “Matnni ovozga aylantirish” bo‘limini toping.
2. Ovoz xizmatida **English (United States)** paketini yuklab oling. Menyu nomlari telefon modeliga qarab farq qiladi.
3. Ilovaning **Sozlamalar → Offline ovoz** bo‘limida English · US ni tanlang. UK uchun alohida Britaniya ovoz paketi kerak.
4. Samolyot rejimini yoqing va darsdagi karnay belgisini bosing. Zarur bo‘lsa, tezlikni o‘zgartiring.

**Sozlamalar** orqali o‘zbek lotin yoki kirill yozuvini, ruscha yoki inglizcha interfeysni, shrift hajmini, tungi rejimni va kunlik maqsadni tanlash mumkin. Ayrim izohlar manba tilida qoladi. Mahalliy eslatmalar uchun bildirishnoma ruxsati kerak.

## Zaxira nusxa

**Sozlamalar → Zaxira nusxa olish** orqali `grammar-YYYY-MM-DD.json` faylini alohida saqlang. Telefonni almashtirish yoki ilovani o‘chirishdan oldin buni bajaring.

Tiklash uchun mos darslar to‘plamini o‘rnating. **Sozlamalar → Nusxadan tiklash** orqali faylni tanlang. Tasdiqlash joriy natijalarni almashtiradi. Darslar va rasmlar zaxiraga kirmaydi. Faylda shaxsiy eslatma va javoblar bo‘lishi mumkin. Uni ochiq repozitoriyga yuklamang.

## Yangi dars

O‘zingiz yaratgan yoki foydalanishga ruxsatingiz bo‘lgan matn va rasmlarni qo‘shing. Barcha JSON fayllari UTF-8 formatida yoziladi.

1. [Birinchi dars](assets/units/1.json) nusxasini `assets/units/2.json` sifatida saqlang. Sarlavha, izohlar, testlar, lug‘at va mashqlarni almashtiring.
2. [Katalog](assets/index.json) ichidagi birinchi ro‘yxatga yangi dars satrini qo‘shing. Fayl nomlari 1 dan boshlanadi va ketma-ket bo‘ladi. Satr shakli `[sarlavha, izohlar, misollar, 0, 0, testlar, so‘zlar, 0, 0, 0]`. Sarlavhadan keyingi sonlar tegishli ro‘yxatlar uzunligidir.
3. [Tarjimalar](assets/units/translations.json) fayliga `"2"` kaliti ostida ikkita bo‘sh bo‘lmagan ro‘yxat qo‘shing. Birinchisi nazorat, ikkinchisi tarjima mashqlari uchun.
4. Mahalliy dars fayllari tasodifan ommaga chiqmasligi uchun yangi raqamli fayllar Git tomonidan e’tiborsiz qoldiriladi. Ochiq namuna qo‘shmoqchi bo‘lsangiz, `.gitignore` ga `!/assets/units/2.json` satrini qo‘shing.
5. `flutter test` va `flutter analyze` ni bajaring. Aktivlar yangilanishi uchun ilovani to‘xtatib, `flutter run` orqali qayta oching.

### Ma’lumotlar shakli

Dars fayli `[sarlavha, bo‘limlar, [], mashqKartalari]` ko‘rinishida. `bo‘limlar` ro‘yxatining 0 va 1 indekslarida izoh va misollar, 4 da testlar, 5 da lug‘at turadi. Qolgan indekslar uchun bo‘sh ro‘yxatlarni saqlang. Dars ichidagi oddiy satr matnni, ikki o‘lchamli ro‘yxat jadvalni, butun son rasm indeksini bildiradi.

**Bitta mashq kartasi**

```json
["I", "Fill in am or is.", [], [
  ["I … ready.", ["am"], false],
  ["The gate … open.", ["is"], false]
]]
```

Birinchi qiymat dars ichidagi barqaror identifikator. Uchinchi qiymatda umumiy ko‘rsatmalar, jadval yoki rasm bo‘lishi mumkin. Oxirgi qiymat bandlar ro‘yxati. Banddagi `true` erkin javobni, `false` avtomatik tekshirishni bildiradi. Har bir bandga kamida bitta namuna yozing.

**Tarjima satri**

```json
["Biz tayyormiz.", "Биз тайёрмиз.", "Мы готовы.", ["We are ready.", "We're ready."]]
```

**Lug‘at satri**

```json
["gate", "darvoza", "дарвоза", "ворота", "", ""]
```

Oxirgi ikkita maydon talaffuz va qo‘shimcha izoh uchun.

**Test savoli**

```json
[["I … ready."], ["am", "is", "are", "be", "being"], "A"]
```

Har bir darsga kamida 10 ta savol qo‘shing. Besh variant va A–E oralig‘idagi bitta to‘g‘ri javob kerak. Savollar va kartalar tartibini o‘zgartirish oldingi natijalar bilan bog‘lanishga ta’sir qilishi mumkin.

**Rasm qo‘shish** uchun `assets/pics/` papkasini yarating, rasmni joylang va `pubspec.yaml` dagi `flutter → assets` ro‘yxatiga `- assets/pics/` qo‘shing. `assets/index.json` ning ikkinchi ro‘yxatiga faqat fayl nomini kiriting. Masalan, `["gate.png"]` uchun `0` raqami shu rasmga murojaat qiladi.

## Kod tuzilishi

| Fayl | Vazifa |
| --- | --- |
| [main.dart](lib/main.dart) | Ishga tushirish, SQLite, navigatsiya va darslar |
| [study.dart](lib/study.dart) | Matn, jadval, rasm va offline ovoz |
| [exercises.dart](lib/exercises.dart) | Mashq kartalari va javoblar |
| [translate.dart](lib/translate.dart) | Tarjimalarni solishtirish va xatolarni ko‘rsatish |
| [quiz.dart](lib/quiz.dart) | Testlar, takrorlash va lug‘at |
| [settings.dart](lib/settings.dart) | Statistika, sozlamalar, zaxira nusxa |
| [demo_test.dart](test/demo_test.dart) | Katalog va ekran sinovlari |

## Muammolar

| Holat | Amal |
| --- | --- |
| Telefon topilmadi | `flutter devices` orqali tekshiring. USB kabel ma’lumot almashishini va telefon ruxsatini tekshiring. |
| Android SDK topilmadi | `flutter doctor -v` natijasidagi Android toolchain bo‘limini tekshiring. SDK Platform 37 o‘rnatilgan bo‘lsin. |
| Ovoz chiqmayapti | Media ovozini va tegishli offline paketni tekshiring. Tanlangan ovozni telefon sozlamasida sinab ko‘ring. |
| Dars ochilmayapti | Katalogdagi tartib, fayl nomi va tarjima kaliti mosligini tekshiring. `flutter test` ni bajaring. |
| Yangi APK avvalgisi ustiga o‘rnatilmayapti | Paket identifikatori va imzolash kalitini solishtiring. Zaxira olmasdan ilovani o‘chirmang. |

Xato haqida [Issues](https://github.com/nnalouddin/English-Grammar-in-Use/issues) bo‘limiga yozishda qurilma modeli, tizim versiyasi, dars raqami, bajarilgan qadamlar va kutilgan natijani kiriting. Shaxsiy ma’lumotlar, imzo kalitlari va zaxira fayllarini biriktirmang.
