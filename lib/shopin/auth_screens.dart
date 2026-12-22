import 'package:flutter/material.dart';

import 'cart_screens.dart';
import 'password_reset_screens.dart';
import 'product_screens.dart';
import 'state.dart';
import 'widgets.dart';

void openProductList(BuildContext context) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(
      settings: const RouteSettings(name: kProductListRoute),
      builder: (_) => const ProductListScreen(),
    ),
    (route) => route.isFirst,
  );
}

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key, this.initialEmail = ''});

  final String initialEmail;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail);
  final _password = TextEditingController();
  bool _obscure = true;
  bool _wrong = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _signIn() {
    setState(() => _wrong = false);
    if (!_formKey.currentState!.validate()) return;
    if (shop.signIn(_email.text, _password.text)) {
      openProductList(context);
    } else {
      setState(() => _wrong = true);
    }
  }

  Future<void> _facebook() async {
    final ok = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const FacebookSignInScreen()),
    );
    if (ok == true && mounted) {
      shop.signInWithFacebook();
      openProductList(context);
    }
  }

  Future<void> _signUp() async {
    final email = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const SignUpScreen()),
    );
    if (email != null) {
      _email.text = email;
      _password.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final validate = Validators(l10n);
    return Scaffold(
      backgroundColor: kPeach,
      appBar: backAppBar(context, background: kPeach),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              l10n.signInTitle,
              style: const TextStyle(color: kNavy, fontSize: 30),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              decoration: lineDecoration(l10n.emailLabel),
              validator: validate.email,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _password,
              obscureText: _obscure,
              onFieldSubmitted: (_) => _signIn(),
              decoration: lineDecoration(l10n.passwordLabel).copyWith(
                suffixIcon: IconButton(
                  tooltip: _obscure ? l10n.showPassword : l10n.hidePassword,
                  onPressed: () => setState(() => _obscure = !_obscure),
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 20,
                  ),
                ),
              ),
              validator: validate.password,
            ),
            if (_wrong)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  l10n.wrongCredentials,
                  style: const TextStyle(color: Colors.red, fontSize: 13),
                ),
              ),
            const SizedBox(height: 32),
            PrimaryButton(text: l10n.signInButton, onPressed: _signIn),
            const SizedBox(height: 12),
            SizedBox(
              height: 50,
              child: OutlinedButton(
                onPressed: _facebook,
                style: OutlinedButton.styleFrom(
                  foregroundColor: kIndigo,
                  side: const BorderSide(color: kIndigo),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: Text(l10n.signInWithFacebook),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(l10n.noAccount, style: const TextStyle(fontSize: 13)),
                TextButton(
                  onPressed: _signUp,
                  style: TextButton.styleFrom(foregroundColor: kIndigo),
                  child: Text(l10n.signUpLink),
                ),
              ],
            ),
            const SizedBox(height: 48),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        PasswordResetScreen(initialEmail: _email.text),
                  ),
                ),
                style: TextButton.styleFrom(foregroundColor: kIndigo),
                child: Text(l10n.forgotPassword),
              ),
            ),
            Text(
              l10n.demoHint('demo@shopin.com', '123456'),
              textAlign: TextAlign.center,
              style: const TextStyle(color: kTextGrey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class FacebookSignInScreen extends StatelessWidget {
  const FacebookSignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(l10n.cancel),
                  ),
                  const Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.lock, size: 14),
                        SizedBox(width: 4),
                        Text('facebook.com'),
                      ],
                    ),
                  ),
                  const SizedBox(width: 64),
                ],
              ),
            ),
            Container(
              color: const Color(0xFF3B5998),
              height: 36,
              alignment: Alignment.center,
              child: Text(
                l10n.facebookHeader,
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
            ),
            const SizedBox(height: 32),
            Container(
              width: 52,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: kNavy,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'S',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                l10n.facebookPermissions(l10n.appTitle),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13),
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                width: double.infinity,
                height: 44,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF4267F0),
                  ),
                  child: Text(l10n.continueButton),
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(foregroundColor: kTextGrey),
              child: Text(l10n.cancel),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                l10n.facebookNoPost,
                textAlign: TextAlign.center,
                style: const TextStyle(color: kTextGrey, fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    shop.signUp(_name.text, _email.text, _password.text);
    final goSignIn = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AccountCreatedScreen(name: _name.text.trim()),
      ),
    );
    if (goSignIn == true && mounted) {
      Navigator.pop(context, _email.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final validate = Validators(l10n);
    return Scaffold(
      backgroundColor: kPeach,
      appBar: backAppBar(context, background: kPeach),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              l10n.signUpTitle,
              style: const TextStyle(color: kNavy, fontSize: 30),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _name,
              decoration: lineDecoration(l10n.nameLabel),
              validator: validate.required,
            ),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: lineDecoration(l10n.emailLabel),
              validator: (v) =>
                  validate.email(v) ??
                  (shop.emailTaken(v!) ? l10n.emailTaken : null),
            ),
            TextFormField(
              controller: _password,
              obscureText: true,
              decoration: lineDecoration(l10n.passwordLabel),
              validator: validate.password,
            ),
            TextFormField(
              controller: _confirm,
              obscureText: true,
              decoration: lineDecoration(l10n.confirmPasswordLabel),
              validator: (v) =>
                  v == _password.text ? null : l10n.passwordsDontMatch,
            ),
            const SizedBox(height: 32),
            PrimaryButton(text: l10n.signUpButton, onPressed: _submit),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(l10n.haveAccount, style: const TextStyle(fontSize: 13)),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(foregroundColor: kIndigo),
                  child: Text(l10n.signInTitle),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class AccountCreatedScreen extends StatelessWidget {
  const AccountCreatedScreen({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: kPeach,
      body: Stack(
        children: [
          const Positioned(
            top: -30,
            right: -20,
            child: Blob(color: kOrange, width: 110, height: 260),
          ),
          const Positioned(
            bottom: 140,
            right: -50,
            child: Blob(color: kYellow, width: 160, height: 140, angle: -0.5),
          ),
          const Positioned(
            bottom: 30,
            left: -60,
            child: Blob(color: Color(0xFFF9D9C8), width: 220, height: 200),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: Column(
                children: [
                  const Spacer(),
                  Text(
                    l10n.congratulations,
                    style: const TextStyle(color: kNavy, fontSize: 28),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.accountCreated(name),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: kNavy, fontSize: 15),
                  ),
                  const Spacer(),
                  PrimaryButton(
                    text: l10n.signInButton,
                    onPressed: () => Navigator.pop(context, true),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
