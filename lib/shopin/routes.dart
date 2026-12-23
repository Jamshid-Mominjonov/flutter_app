import 'package:flutter/material.dart';

import 'auth_screens.dart';
import 'cart_screens.dart';
import 'checkout_screens.dart';
import 'password_reset_screens.dart';
import 'product_screens.dart';
import 'state.dart';
import 'welcome_screen.dart';

abstract final class Routes {
  static const welcome = '/';

  static const signIn = '/sign-in';
  static const facebookSignIn = '/sign-in/facebook';
  static const signUp = '/sign-up';
  static const accountCreated = '/sign-up/created';

  static const passwordReset = '/password-reset';
  static const instructionsSent = '/password-reset/sent';
  static const resetEmail = '/password-reset/email';
  static const newPassword = '/password-reset/new';
  static const passwordSaved = '/password-reset/saved';

  static const products = '/products';
  static const productDetails = '/products/details';
  static const reviews = '/products/reviews';

  static const cart = '/cart';

  static const shippingAddress = '/checkout/address';
  static const paymentMethod = '/checkout/payment';
  static const checkout = '/checkout';
  static const orderPlaced = '/checkout/placed';

  static const signedInOnly = {
    products,
    productDetails,
    reviews,
    cart,
    shippingAddress,
    paymentMethod,
    checkout,
    orderPlaced,
  };
}

abstract final class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final name = settings.name ?? Routes.welcome;
    if (Routes.signedInOnly.contains(name) && !shop.signedIn) {
      return _page(
        const RouteSettings(name: Routes.signIn),
        const SignInScreen(),
      );
    }
    final page = _build(name, settings.arguments);
    if (page == null) {
      return _page(
        const RouteSettings(name: Routes.welcome),
        const WelcomeScreen(),
      );
    }
    return _page(settings, page);
  }

  static MaterialPageRoute<dynamic> _page(
    RouteSettings settings,
    Widget page,
  ) {
    return MaterialPageRoute<dynamic>(
      settings: settings,
      builder: (_) => page,
    );
  }

  static Widget? _build(String name, Object? args) {
    final text = args is String ? args : '';
    final product = args is Product ? args : null;
    final editing = args == true;
    return switch (name) {
      Routes.welcome => const WelcomeScreen(),
      Routes.signIn => SignInScreen(initialEmail: text),
      Routes.facebookSignIn => const FacebookSignInScreen(),
      Routes.signUp => const SignUpScreen(),
      Routes.accountCreated => AccountCreatedScreen(name: text),
      Routes.passwordReset => PasswordResetScreen(initialEmail: text),
      Routes.instructionsSent => InstructionsSentScreen(email: text),
      Routes.resetEmail => ResetEmailScreen(email: text),
      Routes.newPassword => NewPasswordScreen(email: text),
      Routes.passwordSaved => PasswordSavedScreen(email: text),
      Routes.products => const ProductListScreen(),
      Routes.productDetails when product != null =>
        ProductDetailsScreen(product: product),
      Routes.reviews when product != null => ReviewsScreen(product: product),
      Routes.cart => const CartScreen(),
      Routes.shippingAddress => ShippingAddressScreen(editing: editing),
      Routes.paymentMethod => PaymentMethodScreen(editing: editing),
      Routes.checkout => const CheckoutScreen(),
      Routes.orderPlaced => const OrderPlacedScreen(),
      _ => null,
    };
  }
}

extension ShopinNavigation on BuildContext {
  NavigatorState get _navigator => Navigator.of(this);

  Future<Object?> _push(String route, [Object? arguments]) {
    return _navigator.pushNamed<Object?>(route, arguments: arguments);
  }

  void explore() => _push(Routes.products);

  void openSignIn({String email = ''}) => _push(Routes.signIn, email);

  void restartAtSignIn(String email) {
    _navigator.pushNamedAndRemoveUntil(
      Routes.signIn,
      (route) => route.isFirst,
      arguments: email,
    );
  }

  Future<bool> openFacebookSignIn() async {
    return await _push(Routes.facebookSignIn) == true;
  }

  Future<String?> openSignUp() async {
    final email = await _push(Routes.signUp);
    return email is String ? email : null;
  }

  Future<bool> openAccountCreated(String name) async {
    return await _push(Routes.accountCreated, name) == true;
  }

  void openPasswordReset(String email) => _push(Routes.passwordReset, email);

  void openInstructionsSent(String email) {
    _push(Routes.instructionsSent, email);
  }

  void openResetEmail(String email) => _push(Routes.resetEmail, email);

  void openNewPassword(String email) => _push(Routes.newPassword, email);

  void openPasswordSaved(String email) => _push(Routes.passwordSaved, email);

  void openProductList() {
    _navigator.pushNamedAndRemoveUntil(
      Routes.products,
      (route) => route.isFirst,
    );
  }

  void backToProductList() {
    _navigator.popUntil(
      (route) => route.isFirst || route.settings.name == Routes.products,
    );
  }

  void openProductDetails(Product product) {
    _push(Routes.productDetails, product);
  }

  void openReviews(Product product) => _push(Routes.reviews, product);

  void openCart() => _push(Routes.cart);

  void openShippingAddress() => _push(Routes.shippingAddress);

  void openPaymentMethod() => _push(Routes.paymentMethod);

  Future<void> editShippingAddress() => _push(Routes.shippingAddress, true);

  Future<void> editPaymentMethod() => _push(Routes.paymentMethod, true);

  void openCheckout() => _push(Routes.checkout);

  void openOrderPlaced() => _push(Routes.orderPlaced);
}
