// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Uzbek (`uz`).
class AppLocalizationsUz extends AppLocalizations {
  AppLocalizationsUz([String locale = 'uz']) : super(locale);

  @override
  String get appTitle => 'Shopin';

  @override
  String get language => 'Til';

  @override
  String get systemLanguage => 'Tizim tili';

  @override
  String get back => 'Orqaga';

  @override
  String get next => 'Keyingi';

  @override
  String get cancel => 'Bekor qilish';

  @override
  String get delete => 'O\'chirish';

  @override
  String get change => 'O\'zgartirish';

  @override
  String get save => 'Saqlash';

  @override
  String get send => 'Yuborish';

  @override
  String get increase => 'Ko\'paytirish';

  @override
  String get decrease => 'Kamaytirish';

  @override
  String get fieldRequired => 'Bu maydonni to\'ldiring';

  @override
  String get invalidEmail => 'To\'g\'ri email kiriting';

  @override
  String passwordTooShort(int min) {
    return 'Parol kamida $min ta belgidan iborat bo\'lsin';
  }

  @override
  String get passwordsDontMatch => 'Parollar bir xil emas';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Parol';

  @override
  String get showPassword => 'Parolni ko\'rsatish';

  @override
  String get hidePassword => 'Parolni yashirish';

  @override
  String get welcomeTagline => 'Ajoyib xaridlar';

  @override
  String get welcomeSubtitle =>
      'Xarid qilishning yangi\nusulini sinab ko\'ring';

  @override
  String get explore => 'Boshlash';

  @override
  String get signInTitle => 'Kirish';

  @override
  String get signInButton => 'Kirish';

  @override
  String get signInWithFacebook => 'Facebook orqali kirish';

  @override
  String get noAccount => 'Hisobingiz yo\'qmi?';

  @override
  String get signUpLink => 'Ro\'yxatdan o\'tish';

  @override
  String get haveAccount => 'Hisobingiz bormi?';

  @override
  String get forgotPassword => 'Parolni unutdingizmi?';

  @override
  String get wrongCredentials => 'Email yoki parol noto\'g\'ri';

  @override
  String demoHint(String email, String password) {
    return 'Sinov hisobi: $email / $password';
  }

  @override
  String get facebookHeader => 'Facebook orqali kirish';

  @override
  String facebookPermissions(String app) {
    return '$app quyidagilarni oladi:\nommaviy profilingiz va do\'stlaringiz ro\'yxati.';
  }

  @override
  String get continueButton => 'Davom etish';

  @override
  String get facebookNoPost =>
      'Bu ilovaga Facebook\'ga post joylash huquqini bermaydi';

  @override
  String get signUpTitle => 'Ro\'yxatdan o\'tish';

  @override
  String get signUpButton => 'Ro\'yxatdan o\'tish';

  @override
  String get nameLabel => 'Ism';

  @override
  String get confirmPasswordLabel => 'Parolni tasdiqlang';

  @override
  String get emailTaken => 'Bu email allaqachon ro\'yxatdan o\'tgan';

  @override
  String get congratulations => 'Tabriklaymiz';

  @override
  String accountCreated(String name) {
    return '$name, hisobingiz\nmuvaffaqiyatli yaratildi.';
  }

  @override
  String get passwordResetTitle => 'Parolni tiklash';

  @override
  String get passwordResetBody =>
      'Email manzilingizni kiriting. Parolni\ntiklash uchun havola yuboramiz.';

  @override
  String get instructionsSentTitle => 'Ko\'rsatmalar yuborildi!';

  @override
  String instructionsSentBody(String email) {
    return 'Pochtangizni ($email) tekshiring va parolni\ntiklash bo\'yicha ko\'rsatmalarga amal qiling.';
  }

  @override
  String get goToEmail => 'Pochtaga o\'tish';

  @override
  String get emailSubject => 'Hisobni tiklash';

  @override
  String get inbox => 'Kiruvchi';

  @override
  String emailTo(String email) {
    return 'kimga: $email';
  }

  @override
  String get emailHeadline => 'Shopin parolingizni\ntiklang';

  @override
  String emailGreeting(String name) {
    return 'Salom, $name!';
  }

  @override
  String get emailBody =>
      'Parolingizni tiklash bo\'yicha so\'rov oldik. Yangi parol o\'rnatish uchun quyidagi tugmani bosing.';

  @override
  String get emailExpires =>
      'Bu havola 1 soatdan keyin eskiradi. Agar bu so\'rovni siz yubormagan bo\'lsangiz, bizga yozing.';

  @override
  String get resetPasswordButton => 'Parolni tiklash';

  @override
  String get newPasswordTitle => 'Yangi parol';

  @override
  String get newPasswordLabel => 'Yangi parol';

  @override
  String get passwordSavedBody =>
      'Parolingiz muvaffaqiyatli tiklandi.\nTizimga yangi parol bilan kiring.';

  @override
  String get strengthVeryWeak => 'Juda zaif';

  @override
  String get strengthWeak => 'Zaif';

  @override
  String get strengthMedium => 'O\'rtacha';

  @override
  String get strengthGood => 'Yaxshi';

  @override
  String get strengthStrong => 'Kuchli';

  @override
  String get productListTitle => 'Mahsulotlar';

  @override
  String get searchHint => 'Mahsulot qidirish';

  @override
  String get categoryNew => 'Yangi';

  @override
  String get categoryFurniture => 'Mebel';

  @override
  String get categoryElectronic => 'Elektronika';

  @override
  String get categoryFashion => 'Moda';

  @override
  String get categorySport => 'Sport';

  @override
  String get nothingFound => 'Hech narsa topilmadi';

  @override
  String get productOrangeChair => 'To\'q sariq kreslo';

  @override
  String get productBicycle => 'Shahar velosipedi';

  @override
  String get productSpeaker => 'Aqlli karnay';

  @override
  String get productBackpack => 'Rains Pacific ryukzagi';

  @override
  String get productTableLamp => 'Camber stol chirog\'i';

  @override
  String get productHeadphones => 'Quloqchinlar';

  @override
  String get addToCart => 'Savatga qo\'shish';

  @override
  String reviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ta sharh',
      zero: 'Sharhlar yo\'q',
    );
    return '$_temp0';
  }

  @override
  String reviewsTitle(int count) {
    return 'Sharhlar ($count)';
  }

  @override
  String reviewedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString da yozilgan';
  }

  @override
  String get yourCart => 'Savatingiz';

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ta mahsulot',
      zero: 'Mahsulot yo\'q',
    );
    return '$_temp0';
  }

  @override
  String get checkOut => 'Rasmiylashtirish';

  @override
  String get deleteAll => 'Hammasini o\'chirish';

  @override
  String get emptyCartTitle => 'Savatni tozalash';

  @override
  String get emptyCartMessage =>
      'Savatdagi barcha mahsulotlarni o\'chirmoqchimisiz?';

  @override
  String deleteItemTitle(String name) {
    return '\"$name\"ni o\'chirish';
  }

  @override
  String deleteItemMessage(String name) {
    return '\"$name\"ni savatdan o\'chirmoqchimisiz?';
  }

  @override
  String get cartEmpty => 'Savatingiz bo\'sh';

  @override
  String get lookingForIdeas => 'G\'oya qidiryapsizmi?';

  @override
  String get exploreProducts => 'Yangi mahsulotlarni ko\'rish';

  @override
  String get shippingAddressTitle => 'Yetkazib berish manzili';

  @override
  String get countryLabel => 'Davlat';

  @override
  String get cityLabel => 'Shahar';

  @override
  String get postcodeLabel => 'Pochta indeksi';

  @override
  String get streetLabel => 'Ko\'cha';

  @override
  String get addressNote =>
      'Bu manzil yetkazib berish uchun ishlatiladi. Buyurtma berishdan oldin uni o\'zgartirishingiz mumkin.';

  @override
  String get countryUzbekistan => 'O\'zbekiston';

  @override
  String get countryGermany => 'Germaniya';

  @override
  String get countryRussia => 'Rossiya';

  @override
  String get countryUsa => 'AQSH';

  @override
  String get paymentMethodTitle => 'To\'lov usuli';

  @override
  String get nameOnCard => 'Karta egasi';

  @override
  String get paypalAccount => 'PayPal hisobi';

  @override
  String get cardNumber => 'Karta raqami';

  @override
  String get cardNumberError => '16 ta raqam kiriting';

  @override
  String get expiryDate => 'Amal qilish muddati';

  @override
  String get expiryError => 'MM/YY formatida kiriting';

  @override
  String get cvvError => '3 ta raqam kiriting';

  @override
  String get defaultPayment => 'Asosiy to\'lov usuli sifatida saqlash';

  @override
  String get checkoutTitle => 'Buyurtmani tasdiqlash';

  @override
  String get paymentSection => 'To\'lov';

  @override
  String get reviewProducts => 'Mahsulotlarni ko\'rib chiqing';

  @override
  String get placeOrder => 'Buyurtma berish';

  @override
  String get orderPlaced => 'Buyurtmangiz muvaffaqiyatli\nqabul qilindi.';

  @override
  String get continueShopping => 'Xaridni davom ettirish';
}
