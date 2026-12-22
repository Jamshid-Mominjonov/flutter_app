// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Shopin';

  @override
  String get language => 'Язык';

  @override
  String get systemLanguage => 'Язык системы';

  @override
  String get back => 'Назад';

  @override
  String get next => 'Далее';

  @override
  String get cancel => 'Отмена';

  @override
  String get delete => 'Удалить';

  @override
  String get change => 'Изменить';

  @override
  String get save => 'Сохранить';

  @override
  String get send => 'Отправить';

  @override
  String get increase => 'Увеличить';

  @override
  String get decrease => 'Уменьшить';

  @override
  String get fieldRequired => 'Заполните это поле';

  @override
  String get invalidEmail => 'Введите корректный email';

  @override
  String passwordTooShort(int min) {
    return 'Пароль должен содержать не менее $min символов';
  }

  @override
  String get passwordsDontMatch => 'Пароли не совпадают';

  @override
  String get emailLabel => 'Эл. почта';

  @override
  String get passwordLabel => 'Пароль';

  @override
  String get showPassword => 'Показать пароль';

  @override
  String get hidePassword => 'Скрыть пароль';

  @override
  String get welcomeTagline => 'Удивительные покупки';

  @override
  String get welcomeSubtitle => 'Откройте новый способ\nделать покупки';

  @override
  String get explore => 'Начать';

  @override
  String get signInTitle => 'Вход';

  @override
  String get signInButton => 'Войти';

  @override
  String get signInWithFacebook => 'Войти через Facebook';

  @override
  String get noAccount => 'Нет аккаунта?';

  @override
  String get signUpLink => 'Регистрация';

  @override
  String get haveAccount => 'Уже есть аккаунт?';

  @override
  String get forgotPassword => 'Забыли пароль?';

  @override
  String get wrongCredentials => 'Неверный email или пароль';

  @override
  String demoHint(String email, String password) {
    return 'Демо: $email / $password';
  }

  @override
  String get facebookHeader => 'Вход через Facebook';

  @override
  String facebookPermissions(String app) {
    return '$app получит:\nваш публичный профиль и список друзей.';
  }

  @override
  String get continueButton => 'Продолжить';

  @override
  String get facebookNoPost => 'Приложение не сможет публиковать в Facebook';

  @override
  String get signUpTitle => 'Регистрация';

  @override
  String get signUpButton => 'Зарегистрироваться';

  @override
  String get nameLabel => 'Имя';

  @override
  String get confirmPasswordLabel => 'Подтвердите пароль';

  @override
  String get emailTaken => 'Этот email уже зарегистрирован';

  @override
  String get congratulations => 'Поздравляем';

  @override
  String accountCreated(String name) {
    return '$name, ваш аккаунт\nуспешно создан.';
  }

  @override
  String get passwordResetTitle => 'Сброс пароля';

  @override
  String get passwordResetBody =>
      'Введите email. Мы отправим\nссылку для сброса пароля.';

  @override
  String get instructionsSentTitle => 'Инструкции отправлены!';

  @override
  String instructionsSentBody(String email) {
    return 'Проверьте почту ($email) и следуйте\nинструкциям для сброса пароля.';
  }

  @override
  String get goToEmail => 'Перейти в почту';

  @override
  String get emailSubject => 'Восстановление аккаунта';

  @override
  String get inbox => 'Входящие';

  @override
  String emailTo(String email) {
    return 'кому: $email';
  }

  @override
  String get emailHeadline => 'Сбросьте пароль\nShopin';

  @override
  String emailGreeting(String name) {
    return 'Здравствуйте, $name!';
  }

  @override
  String get emailBody =>
      'Мы получили запрос на сброс пароля. Нажмите кнопку ниже, чтобы задать новый пароль.';

  @override
  String get emailExpires =>
      'Ссылка действительна 1 час. Если вы не запрашивали сброс, напишите нам.';

  @override
  String get resetPasswordButton => 'Сбросить пароль';

  @override
  String get newPasswordTitle => 'Новый пароль';

  @override
  String get newPasswordLabel => 'Новый пароль';

  @override
  String get passwordSavedBody =>
      'Пароль успешно сброшен.\nВойдите с новым паролем.';

  @override
  String get strengthVeryWeak => 'Очень слабый';

  @override
  String get strengthWeak => 'Слабый';

  @override
  String get strengthMedium => 'Средний';

  @override
  String get strengthGood => 'Хороший';

  @override
  String get strengthStrong => 'Надёжный';

  @override
  String get productListTitle => 'Товары';

  @override
  String get searchHint => 'Поиск товаров';

  @override
  String get categoryNew => 'Новинки';

  @override
  String get categoryFurniture => 'Мебель';

  @override
  String get categoryElectronic => 'Электроника';

  @override
  String get categoryFashion => 'Мода';

  @override
  String get categorySport => 'Спорт';

  @override
  String get nothingFound => 'Ничего не найдено';

  @override
  String get productOrangeChair => 'Оранжевое кресло';

  @override
  String get productBicycle => 'Городской велосипед';

  @override
  String get productSpeaker => 'Умная колонка';

  @override
  String get productBackpack => 'Рюкзак Rains Pacific';

  @override
  String get productTableLamp => 'Настольная лампа Camber';

  @override
  String get productHeadphones => 'Наушники';

  @override
  String get addToCart => 'В корзину';

  @override
  String reviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count отзыва',
      many: '$count отзывов',
      few: '$count отзыва',
      one: '$count отзыв',
      zero: 'Нет отзывов',
    );
    return '$_temp0';
  }

  @override
  String reviewsTitle(int count) {
    return 'Отзывы ($count)';
  }

  @override
  String reviewedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Отзыв от $dateString';
  }

  @override
  String get yourCart => 'Ваша корзина';

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count товара',
      many: '$count товаров',
      few: '$count товара',
      one: '$count товар',
      zero: 'Нет товаров',
    );
    return '$_temp0';
  }

  @override
  String get checkOut => 'Оформить';

  @override
  String get deleteAll => 'Удалить всё';

  @override
  String get emptyCartTitle => 'Очистить корзину';

  @override
  String get emptyCartMessage => 'Удалить все товары из корзины?';

  @override
  String deleteItemTitle(String name) {
    return 'Удалить «$name»';
  }

  @override
  String deleteItemMessage(String name) {
    return 'Удалить «$name» из корзины?';
  }

  @override
  String get cartEmpty => 'Корзина пуста';

  @override
  String get lookingForIdeas => 'Ищете идеи?';

  @override
  String get exploreProducts => 'Смотреть новинки';

  @override
  String get shippingAddressTitle => 'Адрес доставки';

  @override
  String get countryLabel => 'Страна';

  @override
  String get cityLabel => 'Город';

  @override
  String get postcodeLabel => 'Почтовый индекс';

  @override
  String get streetLabel => 'Улица';

  @override
  String get addressNote =>
      'Этот адрес будет использован для доставки. Его можно изменить до оформления заказа.';

  @override
  String get countryUzbekistan => 'Узбекистан';

  @override
  String get countryGermany => 'Германия';

  @override
  String get countryRussia => 'Россия';

  @override
  String get countryUsa => 'США';

  @override
  String get paymentMethodTitle => 'Способ оплаты';

  @override
  String get nameOnCard => 'Имя на карте';

  @override
  String get paypalAccount => 'Аккаунт PayPal';

  @override
  String get cardNumber => 'Номер карты';

  @override
  String get cardNumberError => 'Введите 16 цифр';

  @override
  String get expiryDate => 'Срок действия';

  @override
  String get expiryError => 'Формат ММ/ГГ';

  @override
  String get cvvError => 'Введите 3 цифры';

  @override
  String get defaultPayment => 'Сделать основным способом оплаты';

  @override
  String get checkoutTitle => 'Оформление заказа';

  @override
  String get paymentSection => 'Оплата';

  @override
  String get reviewProducts => 'Проверьте товары';

  @override
  String get placeOrder => 'Оформить заказ';

  @override
  String get orderPlaced => 'Ваш заказ успешно\nоформлен.';

  @override
  String get continueShopping => 'Продолжить покупки';
}
