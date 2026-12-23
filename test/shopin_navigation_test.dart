import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task/shopin/routes.dart';
import 'package:task/shopin/state.dart';

String? open(String name, [Object? arguments]) {
  final route = AppRouter.onGenerateRoute(
    RouteSettings(name: name, arguments: arguments),
  );
  return route.settings.name;
}

void main() {
  group('Shopin navigation', () {
    test('Signed-out user is sent to Sign In', () {
      expect(shop.signedIn, isFalse);
      expect(open(Routes.products), Routes.signIn);
      expect(open(Routes.cart), Routes.signIn);
      expect(open(Routes.checkout), Routes.signIn);
    });

    test('Public routes open directly', () {
      expect(open(Routes.welcome), Routes.welcome);
      expect(open(Routes.signUp), Routes.signUp);
      expect(open(Routes.passwordReset, 'a@b.com'), Routes.passwordReset);
    });

    test('Unknown route falls back to Welcome', () {
      expect(open('/nowhere'), Routes.welcome);
    });

    test('Signed-in user reaches shop routes', () {
      expect(shop.signIn('demo@shopin.com', '123456'), isTrue);
      expect(open(Routes.products), Routes.products);
      expect(open(Routes.cart), Routes.cart);
      expect(open(Routes.productDetails), Routes.welcome);
      expect(open(Routes.productDetails, kProducts.first), Routes.productDetails);
      expect(open(Routes.reviews, kProducts.first), Routes.reviews);
    });
  });
}
