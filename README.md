# English Grammar In Use · Level 1

[![Android APK yuklab olish](https://img.shields.io/badge/Android-APK_yuklab_olish_v1.2.6-BA2034?style=for-the-badge&logo=android&logoColor=white)](https://github.com/nnalouddin/English-Grammar-in-Use/releases/download/v1.2.6/English-Grammar-In-Use-1.2.6.apk)

**[APKni bevosita yuklab olish](https://github.com/nnalouddin/English-Grammar-in-Use/releases/download/v1.2.6/English-Grammar-In-Use-1.2.6.apk)** · [Releases](https://github.com/nnalouddin/English-Grammar-in-Use/releases/tag/v1.2.6)

Android 8.0+ · 114 ta dars · 437 ta mashq kartasi · 8 379 ta lug‘at kartochkasi · 3 586 ta test savoli

Ingliz tili grammatikasini telefonda o‘rganish uchun Flutter ilovasi. Darsni o‘qing, inglizcha gaplarni tinglang, mashqlarni bajaring va xatolaringizni takrorlang. Natijalar telefondagi SQLite bazasida saqlanadi. Hisob ochish va server kerak emas.

## Androidga o‘rnatish

1. Android telefoningizda yuqoridagi **APKni bevosita yuklab olish** havolasini bosing. Kompyuter kerak emas.
2. Yuklangan **English-Grammar-In-Use-1.2.6.apk** faylini oching. Android ruxsat so‘rasa, faqat faylni ochgan dastur uchun o‘rnatishga vaqtincha ruxsat bering. O‘rnatgach ruxsatni o‘chirishingiz mumkin.
3. **O‘rnatish** yoki **Yangilash** tugmasini bosing. Oldingi versiyada natijalar bo‘lsa, avval zaxira oling. Grammar Demo alohida ilova. Uning ma’lumotlari avtomatik ko‘chmaydi.
4. Ilovani oching va **Darslar → Unit 1** ni tanlang. Ovoz uchun [English US paketini sozlang](#ovoz).

SHA-256 · `1b1708fd7d7024e1c135e9efc3415aa9ed550c477ede2e2e3a20493e8103c07c`

[Dars menyusi](docs/Menyu.png) · [Mashq kartasi](docs/Mashq.png) · [Zaxira nusxa](#zaxira-nusxa)

## Dasturchilar uchun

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

Bir nechta qurilma bo‘lsa, masalan, `flutter run -d emulator-5554` buyrug‘idagi identifikatorni o‘zingizning qurilmangizga almashtiring. Android menyusida ilova **English Grammar In Use** nomi bilan chiqadi. Uning identifikatori `uz.grammar.grammar_mobile`.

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

`ios/` papkasida Flutter iOS loyihasi bor. Mac, Xcode va mos Apple imzolash sozlamalari kerak. `flutter pub get` dan so‘ng Xcode’da `ios/Runner.xcworkspace` ni oching. Runner → Signing & Capabilities bo‘limida jamoani hamda o‘zingizning Bundle Identifier qiymatingizni tanlang. Qurilmani tanlab Run tugmasini bosing. Ushbu versiya iPhone’da sinovdan o‘tkazilmagan.

## Birinchi dars

**Darslar → Unit 1** ni oching. Dars menyusida oltita bo‘lim bor.

| Bo‘lim | Qanday foydalaniladi |
| --- | --- |
| 01 · Darsning to‘liq izohi | Jadvalni o‘qing. `I` bilan `am`, `he / she / it` bilan `is` ishlatilishiga e’tibor bering. |
| 02 · Darsga oid lug‘atlar | Kartochkani tanlang, ma’nosini eslang va tarjimani oching. `haqida` uchun `about` deb yozing. Xato so‘zlar takrorlashga qaytadi. |
| 03 · Exercises | 1.1 da qisqa shakllarni yozing. Masalan, `she is` → `she’s`. 1.2 da am, is yoki are ni yozing. **Tekshirish** butun kartani baholaydi. |
| 04 · Questions for checking | 2-bandda “Jennifer sichqonlardan qo‘rqadi” uchun `Jennifer is afraid of mice.` yozing. |
| 05 · Translate into English | O‘zbekcha yoki ruscha matnni tanlang va barcha gaplarni inglizchaga tarjima qiling. |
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

## Darslarni tahrirlash

Loyihada 114 ta dars bor. Misol uchun [2-dars](assets/units/2.json), [katalog](assets/index.json) va [tarjimalar](assets/units/translations.json) fayllarini oching. Tarjimalarda har bir dars uchun birinchi ro‘yxat nazorat savollarini, ikkinchisi tarjima mashqlarini saqlaydi. Katalogda test va so‘zlar sonini ham yangilang.

Quyidagi mashq shakli 2–114-darslarga tegishli. 1-dars [alohida o‘qiladi](lib/exercises.dart). Darslar sonini o‘zgartirsangiz, koddagi 114 darsga mos chegaralar, test tanlash va sinovlarni ham moslang. Tahrirdan keyin `flutter analyze` va `flutter test` ni bajaring.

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

**Rasm qo‘shish** uchun `assets/pics/` papkasiga o‘ting, rasmni joylang. `assets/index.json` ning ikkinchi ro‘yxatiga faqat fayl nomini kiriting. Masalan, `["gate.png"]` uchun `0` raqami shu rasmga murojaat qiladi.

## Kod tuzilishi

| Fayl | Vazifa |
| --- | --- |
| [main.dart](lib/main.dart) | Ishga tushirish, SQLite, navigatsiya va darslar |
| [study.dart](lib/study.dart) | Matn, jadval, rasm va offline ovoz |
| [exercises.dart](lib/exercises.dart) | Mashq kartalari va javoblar |
| [translate.dart](lib/translate.dart) | Tarjimalarni solishtirish va xatolarni ko‘rsatish |
| [quiz.dart](lib/quiz.dart) | Testlar, takrorlash va lug‘at |
| [settings.dart](lib/settings.dart) | Statistika, sozlamalar, zaxira nusxa |
| [widget_test.dart](test/widget_test.dart) | Katalog va ekran sinovlari |

## Muammolar

| Holat | Amal |
| --- | --- |
| Telefon topilmadi | `flutter devices` orqali tekshiring. USB kabel ma’lumot almashishini va telefon ruxsatini tekshiring. |
| Android SDK topilmadi | `flutter doctor -v` natijasidagi Android toolchain bo‘limini tekshiring. SDK Platform 37 o‘rnatilgan bo‘lsin. |
| Ovoz chiqmayapti | Media ovozini va tegishli offline paketni tekshiring. Tanlangan ovozni telefon sozlamasida sinab ko‘ring. |
| Dars ochilmayapti | Katalogdagi tartib, fayl nomi va tarjima kaliti mosligini tekshiring. `flutter test` ni bajaring. |
| Yangi APK avvalgisi ustiga o‘rnatilmayapti | Paket identifikatori va imzolash kalitini solishtiring. Zaxira olmasdan ilovani o‘chirmang. |

Xato haqida [Issues](https://github.com/nnalouddin/English-Grammar-in-Use/issues) bo‘limiga yozishda qurilma modeli, tizim versiyasi, dars raqami, bajarilgan qadamlar va kutilgan natijani kiriting. Shaxsiy ma’lumotlar, imzo kalitlari va zaxira fayllarini biriktirmang.

