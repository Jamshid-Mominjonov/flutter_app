import 'package:flutter/material.dart';

void main() {
  runApp(const PasswordResetApp());
}

const Color kIndigo = Color(0xFF3B33C7);
const Color kNavy = Color(0xFF2B2A8C);
const Color kPeach = Color(0xFFFDE9DC);
const Color kOrange = Color(0xFFFF6B3D);
const Color kYellow = Color(0xFFFFB81C);
const Color kTextDark = Color(0xFF1C1C28);
const Color kTextGrey = Color(0xFF6E6E7A);
const Color kLine = Color(0xFFE9D4C7);

const String kResetStartRoute = '/password-reset';

ThemeData passwordResetTheme() {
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

class PasswordResetApp extends StatelessWidget {
  const PasswordResetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Password Reset',
      debugShowCheckedModeBanner: false,
      theme: passwordResetTheme(),
      home: const PasswordResetScreen(),
    );
  }
}

Route<T> themedRoute<T>(Widget page) {
  return MaterialPageRoute<T>(
    builder: (_) => Theme(data: passwordResetTheme(), child: page),
  );
}

String nameFromEmail(String email) {
  final part = email.split('@').first.split(RegExp(r'[._-]')).first;
  if (part.isEmpty) return 'there';
  return part[0].toUpperCase() + part.substring(1);
}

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

class BackAppBar extends StatelessWidget implements PreferredSizeWidget {
  const BackAppBar({super.key, this.background = kPeach});

  final Color background;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: background,
      surfaceTintColor: background,
      automaticallyImplyLeading: false,
      leadingWidth: 90,
      leading: Navigator.of(context).canPop()
          ? TextButton.icon(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(foregroundColor: kTextDark),
              icon: const Icon(Icons.arrow_back_ios_new, size: 16),
              label: const Text('Back'),
            )
          : null,
    );
  }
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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
        child: Text(text),
      ),
    );
  }
}

class CenteredPage extends StatelessWidget {
  const CenteredPage({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: children,
        ),
      ),
    );
  }
}

const TextStyle kTitle = TextStyle(color: kNavy, fontSize: 26);
const TextStyle kBody = TextStyle(color: kNavy, fontSize: 13, height: 1.6);

class PasswordResetScreen extends StatefulWidget {
  const PasswordResetScreen({super.key});

  @override
  State<PasswordResetScreen> createState() => _PasswordResetScreenState();
}

class _PasswordResetScreenState extends State<PasswordResetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _sending = true);
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() => _sending = false);
    Navigator.of(context).push(
      themedRoute(InstructionsSentScreen(email: _email.text.trim())),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const BackAppBar(),
      body: Form(
        key: _formKey,
        child: CenteredPage(
          children: [
            const Text('Password Reset', style: kTitle),
            const SizedBox(height: 12),
            const Text(
              'Enter your email address. We\'ll send\na link to reset your password.',
              textAlign: TextAlign.center,
              style: kBody,
            ),
            const SizedBox(height: 28),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              onFieldSubmitted: (_) => _send(),
              decoration: lineDecoration('Email'),
              validator: (v) =>
                  RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch((v ?? '').trim())
                      ? null
                      : 'To\'g\'ri email kiriting',
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              text: _sending ? 'Sending...' : 'Send',
              onPressed: _sending ? null : _send,
            ),
          ],
        ),
      ),
    );
  }
}

class InstructionsSentScreen extends StatelessWidget {
  const InstructionsSentScreen({super.key, required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const BackAppBar(),
      body: CenteredPage(
        children: [
          const BlobIllustration(),
          const SizedBox(height: 16),
          const Text('Instructions sent!', style: kTitle),
          const SizedBox(height: 12),
          Text(
            'Check your inbox ($email) and follow the\ninstructions to reset your password.',
            textAlign: TextAlign.center,
            style: kBody,
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            text: 'Go to Email',
            onPressed: () => Navigator.of(context).push(
              themedRoute(ResetEmailScreen(email: email)),
            ),
          ),
        ],
      ),
    );
  }
}

class BlobIllustration extends StatelessWidget {
  const BlobIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 110,
      height: 80,
      child: Stack(
        children: [
          Positioned(
            left: 4,
            top: 6,
            child: _blob(const Color(0xFFF9CDB8), 46, 50),
          ),
          Positioned(
            right: 2,
            top: 16,
            child: Transform.rotate(
              angle: 0.6,
              child: _blob(kYellow, 46, 40),
            ),
          ),
          Positioned(
            left: 26,
            top: 8,
            child: Transform.rotate(
              angle: -0.3,
              child: _blob(kOrange, 50, 64),
            ),
          ),
        ],
      ),
    );
  }

  Widget _blob(Color color, double width, double height) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(width / 2),
      ),
    );
  }
}

class ResetEmailScreen extends StatelessWidget {
  const ResetEmailScreen({super.key, required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    final name = nameFromEmail(email);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
        ),
        actions: const [
          Icon(Icons.archive_outlined, size: 20),
          SizedBox(width: 16),
          Icon(Icons.delete_outline, size: 20),
          SizedBox(width: 16),
          Icon(Icons.mail_outline, size: 20),
          SizedBox(width: 16),
          Icon(Icons.more_horiz, size: 20),
          SizedBox(width: 12),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          Row(
            children: [
              const Text('Recover account 🔑', style: TextStyle(fontSize: 16)),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFEDEDED),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text('Inbox', style: TextStyle(fontSize: 10)),
              ),
              const Spacer(),
              const Icon(Icons.star_border, color: kTextGrey, size: 20),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const CircleAvatar(
                radius: 16,
                backgroundColor: kOrange,
                child: Text(
                  'S',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Shopin  ·  now',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      'to $email',
                      style: const TextStyle(fontSize: 11, color: kTextGrey),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.reply, size: 18, color: kTextGrey),
              const SizedBox(width: 12),
              const Icon(Icons.more_horiz, size: 18, color: kTextGrey),
            ],
          ),
          const SizedBox(height: 32),
          const Text(
            'Reset your Shopin\npassword',
            style: TextStyle(fontSize: 26, color: kTextDark, height: 1.3),
          ),
          const SizedBox(height: 20),
          Text('Hi $name,', style: const TextStyle(fontSize: 14)),
          const SizedBox(height: 16),
          const Text(
            'We\'ve received a request to reset your password.',
            style: TextStyle(fontSize: 14, height: 1.5),
          ),
          const SizedBox(height: 16),
          const Text(
            'Click the button below to setup a new password.',
            style: TextStyle(fontSize: 14, height: 1.5),
          ),
          const SizedBox(height: 16),
          RichText(
            text: const TextSpan(
              style: TextStyle(fontSize: 14, height: 1.5, color: kTextDark),
              children: [
                TextSpan(text: 'This link will expire in 1 hour.\n'),
                TextSpan(text: 'If you didn\'t initiate this change, please '),
                TextSpan(text: 'email us', style: TextStyle(color: kIndigo)),
                TextSpan(text: ' and let us know.'),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton(
              onPressed: () => Navigator.of(context).push(
                themedRoute(NewPasswordScreen(email: email)),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: kIndigo,
                minimumSize: const Size(150, 44),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              child: const Text('Reset Password'),
            ),
          ),
        ],
      ),
    );
  }
}

class NewPasswordScreen extends StatefulWidget {
  const NewPasswordScreen({super.key, required this.email});

  final String email;

  @override
  State<NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends State<NewPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    _password.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  int get _strength {
    final p = _password.text;
    var score = 0;
    if (p.length >= 8) score++;
    if (RegExp(r'[A-Z]').hasMatch(p) && RegExp(r'[a-z]').hasMatch(p)) score++;
    if (RegExp(r'\d').hasMatch(p)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(p)) score++;
    return score;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).push(themedRoute(const PasswordSavedScreen()));
  }

  @override
  Widget build(BuildContext context) {
    const labels = ['Juda zaif', 'Zaif', 'O\'rtacha', 'Yaxshi', 'Kuchli'];
    const colors = [
      Colors.red,
      Colors.deepOrange,
      Colors.amber,
      Colors.lightGreen,
      Colors.green,
    ];
    final strength = _strength;
    return Scaffold(
      appBar: const BackAppBar(),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(28, 40, 28, 24),
          children: [
            const Text('New Password', style: kTitle),
            const SizedBox(height: 20),
            TextFormField(
              controller: _password,
              obscureText: _obscure,
              textInputAction: TextInputAction.next,
              decoration: lineDecoration('New Password').copyWith(
                suffixIcon: IconButton(
                  onPressed: () => setState(() => _obscure = !_obscure),
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 20,
                  ),
                ),
              ),
              validator: (v) =>
                  (v ?? '').length >= 8 ? null : 'Kamida 8 ta belgi',
            ),
            if (_password.text.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  for (var i = 0; i < 4; i++)
                    Expanded(
                      child: Container(
                        height: 4,
                        margin: const EdgeInsets.only(right: 4),
                        decoration: BoxDecoration(
                          color: i < strength
                              ? colors[strength]
                              : Colors.black12,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  const SizedBox(width: 8),
                  Text(
                    labels[strength],
                    style: TextStyle(color: colors[strength], fontSize: 12),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            TextFormField(
              controller: _confirm,
              obscureText: _obscure,
              onFieldSubmitted: (_) => _save(),
              decoration: lineDecoration('Confirm Password'),
              validator: (v) =>
                  v == _password.text ? null : 'Parollar bir xil emas',
            ),
            const SizedBox(height: 28),
            PrimaryButton(text: 'Save', onPressed: _save),
          ],
        ),
      ),
    );
  }
}

class PasswordSavedScreen extends StatelessWidget {
  const PasswordSavedScreen({super.key});

  void _signIn(BuildContext context) {
    Navigator.of(context).popUntil(
      (route) => route.isFirst || route.settings.name == kResetStartRoute,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Yangi parol bilan tizimga kiring')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const BackAppBar(),
      body: CenteredPage(
        children: [
          const Icon(Icons.verified, color: kIndigo, size: 56),
          const SizedBox(height: 12),
          const Text('New Password', style: kTitle),
          const SizedBox(height: 12),
          const Text(
            'You successfully reset your password.\n'
            'Please use your new password to sign in.',
            textAlign: TextAlign.center,
            style: kBody,
          ),
          const SizedBox(height: 24),
          PrimaryButton(text: 'Sign In', onPressed: () => _signIn(context)),
        ],
      ),
    );
  }
}
