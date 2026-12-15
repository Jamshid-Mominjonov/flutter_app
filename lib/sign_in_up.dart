import 'package:flutter/material.dart';

void main() {
  runApp(const SignInUpApp());
}

const Color kIndigo = Color(0xFF3B33C7);
const Color kNavy = Color(0xFF2B2A8C);
const Color kPeach = Color(0xFFFDE9DC);
const Color kOrange = Color(0xFFFF6B3D);
const Color kYellow = Color(0xFFFFB81C);
const Color kTextDark = Color(0xFF1C1C28);
const Color kTextGrey = Color(0xFF8E8E9A);
const Color kLine = Color(0xFFE9D4C7);
const Color kFacebook = Color(0xFF3B5998);
const Color kFacebookButton = Color(0xFF4267F0);

ThemeData signInUpTheme() {
  return ThemeData(
    scaffoldBackgroundColor: kPeach,
    colorScheme: ColorScheme.fromSeed(seedColor: kIndigo),
    appBarTheme: const AppBarTheme(
      backgroundColor: kPeach,
      surfaceTintColor: kPeach,
      foregroundColor: kTextDark,
      elevation: 0,
    ),
  );
}

class SignInUpApp extends StatelessWidget {
  const SignInUpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sign In / Sign Up',
      debugShowCheckedModeBanner: false,
      theme: signInUpTheme(),
      home: const SignInScreen(),
    );
  }
}

Route<T> themedRoute<T>(Widget page) {
  return MaterialPageRoute<T>(
    builder: (_) => Theme(data: signInUpTheme(), child: page),
  );
}

class UserAccount {
  const UserAccount(this.name, this.email, this.password);

  final String name;
  final String email;
  final String password;
}

class AuthService {
  static final Map<String, UserAccount> _users = {
    'demo@shopin.com': const UserAccount('Demo User', 'demo@shopin.com', '123456'),
  };

  static UserAccount? signIn(String email, String password) {
    final user = _users[email.trim().toLowerCase()];
    if (user == null || user.password != password) return null;
    return user;
  }

  static bool exists(String email) =>
      _users.containsKey(email.trim().toLowerCase());

  static UserAccount signUp(String name, String email, String password) {
    final user = UserAccount(name.trim(), email.trim().toLowerCase(), password);
    _users[user.email] = user;
    return user;
  }
}

String? validateEmail(String? value) {
  final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch((value ?? '').trim());
  return ok ? null : 'To\'g\'ri email kiriting';
}

String? validatePassword(String? value) =>
    (value ?? '').length >= 6 ? null : 'Kamida 6 ta belgi';

InputDecoration lineDecoration(String label) {
  return InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: kTextDark, fontSize: 13),
    floatingLabelStyle: const TextStyle(color: kIndigo),
    enabledBorder: const UnderlineInputBorder(
      borderSide: BorderSide(color: kLine),
    ),
    focusedBorder: const UnderlineInputBorder(
      borderSide: BorderSide(color: kIndigo, width: 2),
    ),
  );
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.text, required this.onPressed});

  final String text;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: kIndigo,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
        child: Text(text),
      ),
    );
  }
}

class LinkRow extends StatelessWidget {
  const LinkRow({
    super.key,
    required this.text,
    required this.link,
    required this.onTap,
  });

  final String text;
  final String link;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(text, style: const TextStyle(color: kTextDark, fontSize: 13)),
        TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            foregroundColor: kIndigo,
            padding: const EdgeInsets.symmetric(horizontal: 4),
          ),
          child: Text(link, style: const TextStyle(fontSize: 13)),
        ),
      ],
    );
  }
}

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    final user = AuthService.signIn(_email.text, _password.text);
    setState(() => _loading = false);
    if (user == null) {
      setState(() => _error = 'Email yoki parol noto\'g\'ri');
      return;
    }
    _openHome(user.name);
  }

  void _openHome(String name) {
    Navigator.of(context).push(themedRoute(HomeScreen(name: name)));
  }

  Future<void> _facebook() async {
    final name = await Navigator.of(context).push<String>(
      themedRoute(const FacebookSignInScreen()),
    );
    if (name != null && mounted) _openHome(name);
  }

  Future<void> _signUp() async {
    final email = await Navigator.of(context).push<String>(
      themedRoute(const SignUpScreen()),
    );
    if (email != null) {
      _email.text = email;
      _password.clear();
    }
  }

  void _forgotPassword() {
    Navigator.of(context).push(
      themedRoute(ForgotPasswordScreen(initialEmail: _email.text)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          children: [
            const Text(
              'Sign In',
              style: TextStyle(color: kNavy, fontSize: 30),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              decoration: lineDecoration('Email'),
              validator: validateEmail,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _password,
              obscureText: _obscure,
              onFieldSubmitted: (_) => _signIn(),
              decoration: lineDecoration('Password').copyWith(
                suffixIcon: IconButton(
                  onPressed: () => setState(() => _obscure = !_obscure),
                  icon: Icon(
                    _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                    size: 20,
                  ),
                ),
              ),
              validator: validatePassword,
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  _error!,
                  style: const TextStyle(color: Colors.red, fontSize: 13),
                ),
              ),
            const SizedBox(height: 32),
            PrimaryButton(
              text: _loading ? 'Signing in...' : 'Sign In',
              onPressed: _loading ? null : _signIn,
            ),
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
                child: const Text('Sign in with Facebook'),
              ),
            ),
            const SizedBox(height: 8),
            LinkRow(
              text: 'Don\'t have an account?',
              link: 'Sign Up',
              onTap: _signUp,
            ),
            const SizedBox(height: 80),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _forgotPassword,
                style: TextButton.styleFrom(foregroundColor: kIndigo),
                child: const Text('Forgot password?'),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Demo: demo@shopin.com / 123456',
              textAlign: TextAlign.center,
              style: TextStyle(color: kTextGrey, fontSize: 12),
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
                    child: const Text('Cancel'),
                  ),
                  const Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.lock, size: 14, color: kTextDark),
                        SizedBox(width: 4),
                        Text('facebook.com', style: TextStyle(fontSize: 14)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 64),
                ],
              ),
            ),
            Container(
              color: kFacebook,
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: const Row(
                children: [
                  Icon(Icons.facebook, color: Colors.white, size: 20),
                  Expanded(
                    child: Text(
                      'Log in With Facebook',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ),
                  SizedBox(width: 20),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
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
                    const Text(
                      'Shopin will receive:\nyour public profile and friends list.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: kTextDark, fontSize: 13),
                    ),
                    const Spacer(),
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: FilledButton(
                        onPressed: () => Navigator.pop(context, 'Facebook User'),
                        style: FilledButton.styleFrom(
                          backgroundColor: kFacebookButton,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        child: const Text('Continue'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(foregroundColor: kTextGrey),
                      child: const Text('Cancel'),
                    ),
                    const Spacer(),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.lock_outline, size: 12, color: kTextGrey),
                        SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            'This doesn\'t let the app post to Facebook',
                            style: TextStyle(color: kTextGrey, fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.chevron_left, color: kFacebookButton),
                  ),
                  const IconButton(
                    onPressed: null,
                    icon: Icon(Icons.chevron_right),
                  ),
                  const Spacer(),
                  const IconButton(
                    onPressed: null,
                    icon: Icon(Icons.ios_share),
                  ),
                ],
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

  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) return;
    final user = AuthService.signUp(_name.text, _email.text, _password.text);
    final signIn = await Navigator.of(context).push<bool>(
      themedRoute(AccountCreatedScreen(name: user.name)),
    );
    if (signIn == true && mounted) Navigator.pop(context, user.email);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          children: [
            const Text(
              'Sign Up',
              style: TextStyle(color: kNavy, fontSize: 30),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _name,
              textInputAction: TextInputAction.next,
              decoration: lineDecoration('Name'),
              validator: (v) =>
                  (v ?? '').trim().length >= 2 ? null : 'Ismingizni kiriting',
            ),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              decoration: lineDecoration('Email'),
              validator: (v) => validateEmail(v) ??
                  (AuthService.exists(v!) ? 'Bu email band' : null),
            ),
            TextFormField(
              controller: _password,
              obscureText: true,
              textInputAction: TextInputAction.next,
              decoration: lineDecoration('Password'),
              validator: validatePassword,
            ),
            TextFormField(
              controller: _confirm,
              obscureText: true,
              onFieldSubmitted: (_) => _signUp(),
              decoration: lineDecoration('Confirm password'),
              validator: (v) =>
                  v == _password.text ? null : 'Parollar bir xil emas',
            ),
            const SizedBox(height: 32),
            PrimaryButton(text: 'Sign Up', onPressed: _signUp),
            const SizedBox(height: 8),
            LinkRow(
              text: 'Already have an account?',
              link: 'Sign In',
              onTap: () => Navigator.pop(context),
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
    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: -30,
            right: -20,
            child: _blob(kOrange, 110, 260, 55),
          ),
          Positioned(
            top: 40,
            left: -40,
            child: _blob(const Color(0xFFF9D9C8), 130, 220, 65),
          ),
          Positioned(
            top: 10,
            left: 120,
            child: _blob(const Color(0xFFFAE0D2), 90, 180, 45),
          ),
          Positioned(
            bottom: 140,
            right: -50,
            child: Transform.rotate(
              angle: -0.5,
              child: _blob(kYellow, 160, 140, 50),
            ),
          ),
          Positioned(
            bottom: 30,
            left: -60,
            child: _blob(const Color(0xFFF9D9C8), 220, 200, 90),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: Column(
                children: [
                  const Spacer(),
                  const Text(
                    'Congratulations',
                    style: TextStyle(color: kNavy, fontSize: 28),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$name, your account has been\nsuccessfully created.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: kNavy, fontSize: 15),
                  ),
                  const Spacer(),
                  PrimaryButton(
                    text: 'Sign In',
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

  Widget _blob(Color color, double width, double height, double radius) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, this.initialEmail = ''});

  final String initialEmail;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail);
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _send() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Text(
              'Forgot password',
              style: TextStyle(color: kNavy, fontSize: 30),
            ),
            const SizedBox(height: 12),
            Text(
              _sent
                  ? 'Parolni tiklash havolasi ${_email.text} manziliga yuborildi.'
                  : 'Emailingizni kiriting, parolni tiklash havolasini yuboramiz.',
              style: const TextStyle(color: kTextGrey),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: lineDecoration('Email'),
              validator: validateEmail,
            ),
            const SizedBox(height: 32),
            PrimaryButton(
              text: _sent ? 'Back to Sign In' : 'Send link',
              onPressed: _sent ? () => Navigator.pop(context) : _send,
            ),
          ],
        ),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shopin')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle, color: kIndigo, size: 72),
              const SizedBox(height: 16),
              Text(
                'Xush kelibsiz, $name!',
                textAlign: TextAlign.center,
                style: const TextStyle(color: kNavy, fontSize: 22),
              ),
              const SizedBox(height: 24),
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Sign out'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
