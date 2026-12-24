# My English Vocabulary — texnik hujjat

## 1. Maqsad
Ingliz tilidagi so'zlarni shaxsiy lug'atga yig'ish, ularni flashcard va test orqali takrorlash hamda o'rganish progressini kuzatish uchun mobil ilova. Barcha ma'lumotlar qurilmadagi **SQLite** bazasida saqlanadi, internet talab qilinmaydi.

## 2. Texnologiyalar
| Vazifa | Paket |
|---|---|
| UI | Flutter, Material 3 |
| Ma'lumotlar bazasi | `sqflite` (Android/iOS), `sqflite_common_ffi` (Windows/Linux/macOS) |
| Fayl yo'li | `path` |
| Holatni boshqarish | `provider` (`ChangeNotifier`) |
| Sana formati | `intl` |

Kirish nuqtasi: `lib/vocabulary/main.dart`

## 3. Arxitektura
```
lib/vocabulary/
├── main.dart                     ilovani ishga tushirish, SQLite factory tanlash
├── data/
│   ├── word.dart                 modellar: Word, CategoryProgress, QuizResult, VocabularyStats
│   └── vocabulary_database.dart  SQLite bilan ishlovchi yagona qatlam (SQL so'rovlar)
├── state/
│   └── vocabulary_controller.dart  Provider controller: UI ↔ baza
└── ui/
    ├── home_page.dart            pastki navigatsiya: Lug'at / O'rganish / Progress
    ├── words_page.dart           ro'yxat, qidiruv, filtrlar, so'z kartasi
    ├── word_form_page.dart       qo'shish / tahrirlash formasi
    ├── study_page.dart           mashg'ulot sozlamalari, natija oynasi
    ├── flashcards_page.dart      flashcard rejimi
    ├── quiz_page.dart            test rejimi (4 variant)
    └── progress_page.dart        statistika
```
Oqim: **UI → VocabularyController → VocabularyDatabase → SQLite**. UI to'g'ridan-to'g'ri SQL bilan ishlamaydi.

## 4. Ma'lumotlar bazasi
Fayl: `my_vocabulary.db`, versiya: 1.

### `words` jadvali
| Ustun | Turi | Izoh |
|---|---|---|
| id | INTEGER PK AUTOINCREMENT | |
| english | TEXT NOT NULL | katta-kichik harfdan qat'i nazar takrorlanmaydi (UNIQUE NOCASE indeks) |
| uzbek | TEXT NOT NULL | tarjima |
| transcription | TEXT | masalan `/ˈæp.əl/` |
| example | TEXT | misol gap |
| category | TEXT | standart: `Umumiy` (indekslangan) |
| is_learned | INTEGER 0/1 | o'rganilganmi |
| is_favorite | INTEGER 0/1 | sevimli |
| streak | INTEGER | ketma-ket to'g'ri javoblar soni |
| correct_count | INTEGER | jami to'g'ri javoblar |
| wrong_count | INTEGER | jami xato javoblar |
| created_at | TEXT (ISO 8601) | qo'shilgan vaqt |
| last_reviewed_at | TEXT (ISO 8601) | oxirgi takrorlash |

### `quiz_results` jadvali
| Ustun | Turi | Izoh |
|---|---|---|
| id | INTEGER PK AUTOINCREMENT | |
| taken_at | TEXT (ISO 8601) | mashg'ulot vaqti |
| mode | TEXT | `Flashcards` yoki `Test` |
| total | INTEGER | savollar soni |
| correct | INTEGER | to'g'ri javoblar |

Birinchi ishga tushishda 5 kategoriyada (Ovqat, Kundalik, Sayohat, Ish, IT) 20 ta namunaviy so'z qo'shiladi.

## 5. Funksionallik
### 5.1. Lug'at (CRUD)
- **Create:** so'z qo'shish (inglizcha va tarjima majburiy; transkripsiya, misol, kategoriya ixtiyoriy). Bir xil so'z qayta qo'shilsa xabar chiqadi.
- **Read:** alifbo tartibidagi ro'yxat, so'z kartasi (bottom sheet).
- **Update:** tahrirlash, "o'rganildi" / "sevimli" belgilari.
- **Delete:** o'chirish va "Qaytarish" (undo).
- **Qidiruv:** inglizcha yoki o'zbekcha bo'yicha (`LIKE`).
- **Filtrlar:** kategoriya; Hammasi / O'rganilmoqda / O'rganilgan / Sevimli.

### 5.2. O'rganish
- Sozlamalar: kategoriya va so'zlar soni (5 / 10 / 20).
- So'zlar tanlash tartibi: avval o'rganilmaganlar, keyin tasodifiy (`ORDER BY is_learned, RANDOM()`).
- **Flashcards:** karta bosilganda aylanadi (inglizcha → tarjima + misol), "Bilaman" / "Bilmayman".
- **Test:** inglizcha so'z uchun 4 ta variant (1 to'g'ri + bazadan 3 ta tasodifiy tarjima), javob rangi bilan ko'rsatiladi. Kamida 4 ta so'z kerak.
- Mashg'ulot yakunida natija foizi ko'rsatiladi va `quiz_results` ga yoziladi.

### 5.3. O'rganildi qoidasi
- To'g'ri javob: `streak + 1`, `correct_count + 1`.
- `streak >= 3` bo'lsa so'z avtomatik **o'rganilgan** bo'ladi.
- Xato javob: `streak = 0`, `wrong_count + 1`, so'z yana **o'rganilmoqda** holatiga qaytadi.
- Foydalanuvchi holatni qo'lda ham o'zgartira oladi.

### 5.4. Progress
- O'rganilgan so'zlar ulushi (umumiy aylana diagramma).
- Aniqlik (to'g'ri / jami javob), bugun takrorlangan so'zlar, to'g'ri/xato soni, sevimlilar.
- Kategoriyalar bo'yicha o'rganilganlik.
- Oxirgi 10 ta mashg'ulot natijasi.

Barcha statistika SQL agregatlar (`COUNT`, `SUM`, `GROUP BY`) orqali hisoblanadi.

## 6. Ishga tushirish
```
flutter pub get
flutter run -t lib/vocabulary/main.dart
flutter test test/vocabulary_test.dart
```
Testlar `sqflite_common_ffi` va xotiradagi (`inMemoryDatabasePath`) bazada ishlaydi: boshlang'ich ma'lumotlar, CRUD, qidiruv, takrorlanish tekshiruvi, "o'rganildi" qoidasi va statistika.

## 7. Cheklovlar
- Web platformasi qo'llab-quvvatlanmaydi (SQLite fayl bazasi).
- Talaffuz (audio) va bulutga zaxira nusxa yo'q — keyingi versiyalar uchun.
