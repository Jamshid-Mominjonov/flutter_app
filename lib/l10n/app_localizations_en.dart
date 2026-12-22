// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Shopin';

  @override
  String get language => 'Language';

  @override
  String get systemLanguage => 'System language';

  @override
  String get back => 'Back';

  @override
  String get next => 'Next';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get change => 'Change';

  @override
  String get save => 'Save';

  @override
  String get send => 'Send';

  @override
  String get increase => 'Increase';

  @override
  String get decrease => 'Decrease';

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get invalidEmail => 'Enter a valid email';

  @override
  String passwordTooShort(int min) {
    return 'Password must be at least $min characters';
  }

  @override
  String get passwordsDontMatch => 'Passwords do not match';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get welcomeTagline => 'Amazing shopping';

  @override
  String get welcomeSubtitle => 'Experience a new way\nof shopping';

  @override
  String get explore => 'Explore';

  @override
  String get signInTitle => 'Sign In';

  @override
  String get signInButton => 'Sign In';

  @override
  String get signInWithFacebook => 'Sign in with Facebook';

  @override
  String get noAccount => 'Don\'t have an account?';

  @override
  String get signUpLink => 'Sign Up';

  @override
  String get haveAccount => 'Already have an account?';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get wrongCredentials => 'Incorrect email or password';

  @override
  String demoHint(String email, String password) {
    return 'Demo: $email / $password';
  }

  @override
  String get facebookHeader => 'Log in With Facebook';

  @override
  String facebookPermissions(String app) {
    return '$app will receive:\nyour public profile and friends list.';
  }

  @override
  String get continueButton => 'Continue';

  @override
  String get facebookNoPost => 'This doesn\'t let the app post to Facebook';

  @override
  String get signUpTitle => 'Sign Up';

  @override
  String get signUpButton => 'Sign Up';

  @override
  String get nameLabel => 'Name';

  @override
  String get confirmPasswordLabel => 'Confirm password';

  @override
  String get emailTaken => 'This email is already registered';

  @override
  String get congratulations => 'Congratulations';

  @override
  String accountCreated(String name) {
    return '$name, your account has been\nsuccessfully created.';
  }

  @override
  String get passwordResetTitle => 'Password Reset';

  @override
  String get passwordResetBody =>
      'Enter your email address. We\'ll send\na link to reset your password.';

  @override
  String get instructionsSentTitle => 'Instructions sent!';

  @override
  String instructionsSentBody(String email) {
    return 'Check your inbox ($email) and follow the\ninstructions to reset your password.';
  }

  @override
  String get goToEmail => 'Go to Email';

  @override
  String get emailSubject => 'Recover account';

  @override
  String get inbox => 'Inbox';

  @override
  String emailTo(String email) {
    return 'to $email';
  }

  @override
  String get emailHeadline => 'Reset your Shopin\npassword';

  @override
  String emailGreeting(String name) {
    return 'Hi $name,';
  }

  @override
  String get emailBody =>
      'We\'ve received a request to reset your password. Click the button below to set up a new password.';

  @override
  String get emailExpires =>
      'This link will expire in 1 hour. If you didn\'t initiate this change, please email us.';

  @override
  String get resetPasswordButton => 'Reset Password';

  @override
  String get newPasswordTitle => 'New Password';

  @override
  String get newPasswordLabel => 'New Password';

  @override
  String get passwordSavedBody =>
      'You successfully reset your password.\nPlease use your new password to sign in.';

  @override
  String get strengthVeryWeak => 'Very weak';

  @override
  String get strengthWeak => 'Weak';

  @override
  String get strengthMedium => 'Medium';

  @override
  String get strengthGood => 'Good';

  @override
  String get strengthStrong => 'Strong';

  @override
  String get productListTitle => 'Product List';

  @override
  String get searchHint => 'Search products';

  @override
  String get categoryNew => 'New';

  @override
  String get categoryFurniture => 'Furniture';

  @override
  String get categoryElectronic => 'Electronic';

  @override
  String get categoryFashion => 'Fashion';

  @override
  String get categorySport => 'Sport';

  @override
  String get nothingFound => 'Nothing found';

  @override
  String get productOrangeChair => 'Orange Chair';

  @override
  String get productBicycle => 'City Bicycle';

  @override
  String get productSpeaker => 'Smart Speaker';

  @override
  String get productBackpack => 'Rains Backpack Pacific';

  @override
  String get productTableLamp => 'Camber Table Lamp';

  @override
  String get productHeadphones => 'Headphones';

  @override
  String get addToCart => 'Add to Cart';

  @override
  String reviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
      zero: 'No reviews',
    );
    return '$_temp0';
  }

  @override
  String reviewsTitle(int count) {
    return 'Reviews($count)';
  }

  @override
  String reviewedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Reviewed on $dateString';
  }

  @override
  String get yourCart => 'Your Cart';

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: 'No items',
    );
    return '$_temp0';
  }

  @override
  String get checkOut => 'Check Out';

  @override
  String get deleteAll => 'Delete all';

  @override
  String get emptyCartTitle => 'Empty Cart';

  @override
  String get emptyCartMessage =>
      'Are you sure you want to delete all items in your cart?';

  @override
  String deleteItemTitle(String name) {
    return 'Delete \"$name\"';
  }

  @override
  String deleteItemMessage(String name) {
    return 'Are you sure you want to delete \"$name\" from your cart?';
  }

  @override
  String get cartEmpty => 'Your cart is empty';

  @override
  String get lookingForIdeas => 'Looking for ideas?';

  @override
  String get exploreProducts => 'Explore New Products';

  @override
  String get shippingAddressTitle => 'Shipping Address';

  @override
  String get countryLabel => 'Country';

  @override
  String get cityLabel => 'Town / City';

  @override
  String get postcodeLabel => 'Postcode';

  @override
  String get streetLabel => 'Street';

  @override
  String get addressNote =>
      'We will use this address for delivery. You can change it before placing the order.';

  @override
  String get countryUzbekistan => 'Uzbekistan';

  @override
  String get countryGermany => 'Germany';

  @override
  String get countryRussia => 'Russia';

  @override
  String get countryUsa => 'United States';

  @override
  String get paymentMethodTitle => 'Payment Method';

  @override
  String get nameOnCard => 'Name on card';

  @override
  String get paypalAccount => 'PayPal account';

  @override
  String get cardNumber => 'Card number';

  @override
  String get cardNumberError => 'Enter 16 digits';

  @override
  String get expiryDate => 'Expiry date';

  @override
  String get expiryError => 'Use MM/YY format';

  @override
  String get cvvError => 'Enter 3 digits';

  @override
  String get defaultPayment => 'Set as your default payment method';

  @override
  String get checkoutTitle => 'Checkout';

  @override
  String get paymentSection => 'Payment';

  @override
  String get reviewProducts => 'Review Products';

  @override
  String get placeOrder => 'Place Order';

  @override
  String get orderPlaced => 'Your order has been successfully\nplaced.';

  @override
  String get continueShopping => 'Continue Shopping';
}
