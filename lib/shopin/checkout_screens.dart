import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';
import 'cart_screens.dart';
import 'state.dart';
import 'widgets.dart';

const List<String> kCountryCodes = ['UZ', 'DE', 'RU', 'US'];

String countryName(AppLocalizations l10n, String code) {
  switch (code) {
    case 'UZ':
      return l10n.countryUzbekistan;
    case 'DE':
      return l10n.countryGermany;
    case 'RU':
      return l10n.countryRussia;
    default:
      return l10n.countryUsa;
  }
}

String paymentName(PaymentType type) {
  switch (type) {
    case PaymentType.paypal:
      return 'PayPal';
    case PaymentType.mastercard:
      return 'Mastercard';
    case PaymentType.visa:
      return 'Visa';
  }
}

class ShippingAddressScreen extends StatefulWidget {
  const ShippingAddressScreen({super.key, this.editing = false});

  final bool editing;

  @override
  State<ShippingAddressScreen> createState() => _ShippingAddressScreenState();
}

class _ShippingAddressScreenState extends State<ShippingAddressScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _country = shop.address?.countryCode ?? 'UZ';
  late final _city = TextEditingController(text: shop.address?.city);
  late final _postcode = TextEditingController(text: shop.address?.postcode);
  late final _street = TextEditingController(text: shop.address?.street);

  @override
  void dispose() {
    _city.dispose();
    _postcode.dispose();
    _street.dispose();
    super.dispose();
  }

  void _next() {
    if (!_formKey.currentState!.validate()) return;
    shop.address = ShippingAddress(
      countryCode: _country,
      city: _city.text.trim(),
      postcode: _postcode.text.trim(),
      street: _street.text.trim(),
    );
    if (widget.editing) {
      Navigator.pop(context);
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const PaymentMethodScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final validate = Validators(l10n);
    return Scaffold(
      appBar: backAppBar(context),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            Text(l10n.shippingAddressTitle, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _country,
              decoration: lineDecoration(l10n.countryLabel),
              items: [
                for (final code in kCountryCodes)
                  DropdownMenuItem(
                    value: code,
                    child: Text(countryName(l10n, code)),
                  ),
              ],
              onChanged: (v) => setState(() => _country = v!),
            ),
            TextFormField(
              controller: _city,
              decoration: lineDecoration(l10n.cityLabel),
              validator: validate.required,
            ),
            TextFormField(
              controller: _postcode,
              keyboardType: TextInputType.number,
              decoration: lineDecoration(l10n.postcodeLabel),
              validator: validate.required,
            ),
            TextFormField(
              controller: _street,
              decoration: lineDecoration(l10n.streetLabel),
              validator: validate.required,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.addressNote,
              style: const TextStyle(color: kTextGrey, fontSize: 12),
            ),
            const SizedBox(height: 40),
            PrimaryButton(text: l10n.next, onPressed: _next),
          ],
        ),
      ),
    );
  }
}

class PaymentMethodScreen extends StatefulWidget {
  const PaymentMethodScreen({super.key, this.editing = false});

  final bool editing;

  @override
  State<PaymentMethodScreen> createState() => _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends State<PaymentMethodScreen> {
  final _formKey = GlobalKey<FormState>();
  PaymentType _type = shop.payment?.type ?? PaymentType.mastercard;
  late final _holder = TextEditingController(text: shop.payment?.holder);
  final _number = TextEditingController();
  final _expiry = TextEditingController();
  final _cvv = TextEditingController();
  bool _default = true;

  @override
  void dispose() {
    _holder.dispose();
    _number.dispose();
    _expiry.dispose();
    _cvv.dispose();
    super.dispose();
  }

  void _next() {
    if (!_formKey.currentState!.validate()) return;
    final digits = _number.text.replaceAll(' ', '');
    shop.payment = PaymentInfo(
      type: _type,
      holder: _holder.text.trim(),
      last4: digits.length >= 4 ? digits.substring(digits.length - 4) : '',
    );
    if (widget.editing) {
      Navigator.pop(context);
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const CheckoutScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final card = _type != PaymentType.paypal;
    return Scaffold(
      appBar: backAppBar(context),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            Text(l10n.paymentMethodTitle, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 16),
            SegmentedButton<PaymentType>(
              segments: [
                for (final type in PaymentType.values)
                  ButtonSegment(value: type, label: Text(paymentName(type))),
              ],
              selected: {_type},
              onSelectionChanged: (v) => setState(() => _type = v.first),
            ),
            TextFormField(
              controller: _holder,
              decoration: lineDecoration(
                card ? l10n.nameOnCard : l10n.paypalAccount,
              ),
              validator: Validators(l10n).required,
            ),
            if (card) ...[
              TextFormField(
                controller: _number,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(16),
                ],
                decoration: lineDecoration(l10n.cardNumber),
                validator: (v) =>
                    (v ?? '').length == 16 ? null : l10n.cardNumberError,
              ),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _expiry,
                      keyboardType: TextInputType.datetime,
                      decoration: lineDecoration(l10n.expiryDate, hint: 'MM/YY'),
                      validator: (v) =>
                          RegExp(r'^(0[1-9]|1[0-2])/\d\d$').hasMatch(v ?? '')
                              ? null
                              : l10n.expiryError,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: TextFormField(
                      controller: _cvv,
                      obscureText: true,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(3),
                      ],
                      decoration: lineDecoration('CVV'),
                      validator: (v) =>
                          (v ?? '').length == 3 ? null : l10n.cvvError,
                    ),
                  ),
                ],
              ),
            ],
            CheckboxListTile(
              value: _default,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(l10n.defaultPayment, style: const TextStyle(fontSize: 13)),
              onChanged: (v) => setState(() => _default = v!),
            ),
            const SizedBox(height: 24),
            PrimaryButton(text: l10n.next, onPressed: _next),
          ],
        ),
      ),
    );
  }
}

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  Future<void> _edit(Widget screen) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    if (mounted) setState(() {});
  }

  void _placeOrder() {
    shop.clearCart();
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const OrderPlacedScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final address = shop.address;
    final payment = shop.payment;
    return Scaffold(
      appBar: backAppBar(context),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Text(l10n.checkoutTitle, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 12),
          _section(
            l10n.shippingAddressTitle,
            onChange: () => _edit(const ShippingAddressScreen(editing: true)),
            body: address == null
                ? '-'
                : '${address.street}, ${address.postcode} ${address.city}, '
                    '${countryName(l10n, address.countryCode)}',
          ),
          const Divider(height: 28),
          _section(
            l10n.paymentSection,
            onChange: () => _edit(const PaymentMethodScreen(editing: true)),
            body: payment == null
                ? '-'
                : payment.type == PaymentType.paypal
                    ? 'PayPal · ${payment.holder}'
                    : '${paymentName(payment.type)} •••• ${payment.last4}\n'
                        '${payment.holder}',
          ),
          const Divider(height: 28),
          Text(
            l10n.reviewProducts,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final item in shop.cart)
                Badge(
                  isLabelVisible: item.quantity > 1,
                  label: Text('${item.quantity}'),
                  child: ProductThumb(product: item.product, size: 64),
                ),
            ],
          ),
          const SizedBox(height: 40),
          PrimaryButton(
            text: l10n.placeOrder,
            subtitle: formatPrice(context, shop.total),
            onPressed: shop.cart.isEmpty ? null : _placeOrder,
          ),
        ],
      ),
    );
  }

  Widget _section(
    String title, {
    required VoidCallback onChange,
    required String body,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            TextButton(onPressed: onChange, child: Text(context.l10n.change)),
          ],
        ),
        Text(body, style: const TextStyle(color: kTextGrey, fontSize: 13)),
      ],
    );
  }
}

class OrderPlacedScreen extends StatelessWidget {
  const OrderPlacedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) backToProductList(context);
      },
      child: Scaffold(
        backgroundColor: kPeach,
        body: Stack(
          children: [
            const Positioned(
              top: -30,
              right: -20,
              child: Blob(color: kOrange, width: 120, height: 260),
            ),
            const Positioned(
              bottom: 120,
              right: -40,
              child: Blob(color: kYellow, width: 150, height: 130, angle: -0.6),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(32, 0, 32, 32),
                child: Column(
                  children: [
                    const Spacer(),
                    Text(
                      l10n.congratulations,
                      style: const TextStyle(color: kIndigo, fontSize: 28),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l10n.orderPlaced,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: kIndigo, fontSize: 15),
                    ),
                    const Spacer(),
                    PrimaryButton(
                      text: l10n.continueShopping,
                      onPressed: () => backToProductList(context),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
