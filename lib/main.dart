import 'dart:async';

import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

const Color kBlue = Color(0xFF2B52C4);
const Color kGreen = Color(0xFF00C97A);
const Color kNavy = Color(0xFF0D1F5C);
const Color kSky = Color(0xFF12A4F0);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'User Flow',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: kBlue,
        colorScheme: ColorScheme.fromSeed(seedColor: kBlue),
      ),
      home: const SplashScreen(),
    );
  }
}

void goTo(BuildContext context, Widget screen) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
}

void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

class FlowScaffold extends StatelessWidget {
  const FlowScaffold({super.key, required this.body, this.bottom});

  final Widget body;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBlue,
      appBar: Navigator.of(context).canPop()
          ? AppBar(
              backgroundColor: kBlue,
              foregroundColor: Colors.white,
              elevation: 0,
            )
          : null,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(32, 24, 32, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: body),
              if (bottom != null) Center(child: bottom),
            ],
          ),
        ),
      ),
    );
  }
}

class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.color = kGreen,
  });

  final String text;
  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
      height: 52,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: const StadiumBorder(),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class PillField extends StatelessWidget {
  const PillField({
    super.key,
    required this.controller,
    this.hint,
    this.obscure = false,
    this.autofocus = false,
    this.keyboardType = TextInputType.text,
  });

  final TextEditingController controller;
  final String? hint;
  final bool obscure;
  final bool autofocus;
  final TextInputType keyboardType;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        obscuringCharacter: '*',
        autofocus: autofocus,
        keyboardType: keyboardType,
        style: const TextStyle(fontSize: 16, color: kNavy),
        decoration: InputDecoration(
          hintText: hint,
          border: InputBorder.none,
          isDense: true,
        ),
      ),
    );
  }
}

const TextStyle kTitle = TextStyle(
  color: Colors.white,
  fontSize: 20,
  fontWeight: FontWeight.w600,
);

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const OnboardingScreen(page: 0)),
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: kBlue,
      body: Center(
        child: SizedBox(
          width: 44,
          height: 44,
          child: CircularProgressIndicator(color: kGreen, strokeWidth: 3),
        ),
      ),
    );
  }
}

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key, required this.page});

  final int page;

  static const List<String> _texts = [
    'Enjoy a seamless\nexperience.',
    'Simplify your\ndaily life.',
    'Access benefits.',
  ];

  @override
  Widget build(BuildContext context) {
    return FlowScaffold(
      body: Center(
        child: Text(_texts[page], textAlign: TextAlign.center, style: kTitle),
      ),
      bottom: PillButton(
        text: 'Next',
        onPressed: () => goTo(
          context,
          page < _texts.length - 1
              ? OnboardingScreen(page: page + 1)
              : const WelcomeScreen(),
        ),
      ),
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FlowScaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Welcome',
            style: TextStyle(color: Colors.white, fontSize: 30),
          ),
          const SizedBox(height: 48),
          PillButton(
            text: 'Login',
            onPressed: () => Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const HomeScreen()),
              (route) => false,
            ),
          ),
          const SizedBox(height: 16),
          PillButton(
            text: 'Register',
            color: kNavy,
            onPressed: () => goTo(context, const UsernameScreen()),
          ),
        ],
      ),
    );
  }
}

class UsernameScreen extends StatefulWidget {
  const UsernameScreen({super.key});

  @override
  State<UsernameScreen> createState() => _UsernameScreenState();
}

class _UsernameScreenState extends State<UsernameScreen> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FlowScaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Username', style: kTitle),
          const SizedBox(height: 16),
          PillField(controller: _controller, hint: 'name', autofocus: true),
        ],
      ),
      bottom: _controller.text.trim().isEmpty
          ? null
          : PillButton(
              text: 'Register',
              color: kNavy,
              onPressed: () => goTo(context, const PasswordScreen()),
            ),
    );
  }
}

class PasswordScreen extends StatefulWidget {
  const PasswordScreen({super.key});

  @override
  State<PasswordScreen> createState() => _PasswordScreenState();
}

class _PasswordScreenState extends State<PasswordScreen> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void initState() {
    super.initState();
    _password.addListener(() => setState(() {}));
    _confirm.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _done() {
    if (_password.text.length < 6) {
      showMessage(context, 'Parol kamida 6 ta belgidan iborat bo\'lsin');
    } else if (_password.text != _confirm.text) {
      showMessage(context, 'Parollar bir xil emas');
    } else {
      goTo(context, const EmailScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    final filled = _password.text.isNotEmpty && _confirm.text.isNotEmpty;
    return FlowScaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Password', style: kTitle),
          const SizedBox(height: 16),
          PillField(controller: _password, obscure: true, autofocus: true),
          const SizedBox(height: 16),
          PillField(controller: _confirm, obscure: true),
          const SizedBox(height: 16),
          if (filled) Center(child: PillButton(text: 'Done', onPressed: _done)),
        ],
      ),
    );
  }
}

class EmailScreen extends StatefulWidget {
  const EmailScreen({super.key});

  @override
  State<EmailScreen> createState() => _EmailScreenState();
}

class _EmailScreenState extends State<EmailScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _register() {
    final email = _controller.text.trim();
    final valid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
    if (!valid) {
      showMessage(context, 'To\'g\'ri email kiriting');
      return;
    }
    goTo(context, LinkSentScreen(email: email));
  }

  @override
  Widget build(BuildContext context) {
    return FlowScaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Email', style: kTitle),
          const SizedBox(height: 16),
          PillField(
            controller: _controller,
            hint: 'name@email.com',
            autofocus: true,
            keyboardType: TextInputType.emailAddress,
          ),
        ],
      ),
      bottom: PillButton(text: 'Register', color: kNavy, onPressed: _register),
    );
  }
}

class LinkSentScreen extends StatelessWidget {
  const LinkSentScreen({super.key, required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    return FlowScaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('We sent you a link.', style: kTitle),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: () => showMessage(context, 'Havola $email ga qayta yuborildi'),
            child: const Text(
              'Resend',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                decoration: TextDecoration.underline,
                decorationColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
      bottom: PillButton(
        text: 'Go to Email',
        onPressed: () => goTo(context, const CongratsScreen()),
      ),
    );
  }
}

class CongratsScreen extends StatelessWidget {
  const CongratsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FlowScaffold(
      body: const Center(
        child: Text(
          'Congrats!',
          style: TextStyle(
            color: Colors.white,
            fontSize: 30,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      bottom: PillButton(
        text: 'Choose your\npreferences',
        color: kSky,
        onPressed: () => goTo(context, const PreferencesScreen()),
      ),
    );
  }
}

class PreferencesScreen extends StatefulWidget {
  const PreferencesScreen({super.key});

  @override
  State<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends State<PreferencesScreen> {
  static const List<IconData> _icons = [
    Icons.music_note,
    Icons.sports_soccer,
    Icons.movie,
    Icons.restaurant,
    Icons.flight,
    Icons.menu_book,
    Icons.brush,
    Icons.computer,
    Icons.fitness_center,
    Icons.pets,
  ];

  final Set<int> _selected = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBlue,
      appBar: AppBar(
        backgroundColor: kBlue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: Stack(
          children: [
            GridView.builder(
              padding: const EdgeInsets.fromLTRB(32, 8, 32, 110),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
              ),
              itemCount: _icons.length,
              itemBuilder: (context, index) {
                final selected = _selected.contains(index);
                final fade = 1.0 - (index ~/ 2) * 0.12;
                return GestureDetector(
                  onTap: () => setState(() {
                    selected ? _selected.remove(index) : _selected.add(index);
                  }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: selected
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.6 * fade),
                      borderRadius: BorderRadius.circular(18),
                      border: selected
                          ? Border.all(color: kGreen, width: 3)
                          : null,
                    ),
                    child: Icon(
                      _icons[index],
                      size: 40,
                      color: selected ? kGreen : kBlue,
                    ),
                  ),
                );
              },
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 32,
              child: Center(
                child: PillButton(
                  text: 'Done',
                  onPressed: () {
                    if (_selected.isEmpty) {
                      showMessage(context, 'Kamida bittasini tanlang');
                      return;
                    }
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const HomeScreen()),
                      (route) => false,
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: kBlue,
      body: Center(
        child: Icon(Icons.home, color: Colors.white, size: 110),
      ),
    );
  }
}
