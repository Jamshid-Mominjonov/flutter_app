import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const TolkiApp());
}

const Color kPurple = Color(0xFF6168F0);
const Color kPurpleLight = Color(0xFFEEEFFE);
const Color kTextDark = Color(0xFF111827);
const Color kTextGrey = Color(0xFF8A8FA3);
const Color kFieldBg = Color(0xFFF2F3F7);

ThemeData tolkiTheme() {
  return ThemeData(
    scaffoldBackgroundColor: Colors.white,
    colorScheme: ColorScheme.fromSeed(seedColor: kPurple),
    textSelectionTheme: const TextSelectionThemeData(cursorColor: kPurple),
  );
}

class TolkiApp extends StatelessWidget {
  const TolkiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tolki',
      debugShowCheckedModeBanner: false,
      theme: tolkiTheme(),
      home: const TolkiStartScreen(),
    );
  }
}

class Country {
  const Country(this.flag, this.name, this.code, this.length);

  final String flag;
  final String name;
  final String code;
  final int length;
}

const List<Country> kCountries = [
  Country('🇮🇩', 'Indonesia', '+62', 10),
  Country('🇺🇿', 'O\'zbekiston', '+998', 9),
  Country('🇰🇿', 'Qozog\'iston', '+7', 10),
  Country('🇹🇷', 'Turkiya', '+90', 10),
  Country('🇺🇸', 'AQSH', '+1', 10),
];

class TolkiLogo extends StatelessWidget {
  const TolkiLogo({super.key, this.size = 26});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size * 0.8,
          height: size * 0.8,
          decoration: BoxDecoration(
            color: kPurple,
            borderRadius: BorderRadius.circular(size * 0.22),
          ),
          child: Icon(Icons.waves, color: Colors.white, size: size * 0.55),
        ),
        SizedBox(width: size * 0.3),
        Text(
          'Tolki',
          style: TextStyle(
            color: kTextDark,
            fontSize: size,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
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
      height: 52,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: kPurple,
          disabledBackgroundColor: const Color(0xFFC5C8F8),
          disabledForegroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(
          text,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class TolkiStartScreen extends StatelessWidget {
  const TolkiStartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: Column(
            children: [
              const TolkiLogo(),
              const Spacer(),
              Image.asset('assets/images/tolki_chat.png', height: 300),
              const Spacer(),
              const Text(
                'Let\'s start the chat!',
                style: TextStyle(
                  color: kTextDark,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Connect with friends and familly securely\nand and private, enjoy!',
                textAlign: TextAlign.center,
                style: TextStyle(color: kTextGrey, fontSize: 14, height: 1.5),
              ),
              const SizedBox(height: 36),
              PrimaryButton(
                text: 'Get started',
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const PhoneScreen()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PhoneScreen extends StatefulWidget {
  const PhoneScreen({super.key});

  @override
  State<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends State<PhoneScreen> {
  final _phone = TextEditingController();
  Country _country = kCountries.first;

  @override
  void initState() {
    super.initState();
    _phone.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  bool get _valid => _phone.text.length >= _country.length - 1;

  void _next() {
    final full = '${_country.code}${_phone.text}';
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => VerifyScreen(phone: full)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        foregroundColor: kTextDark,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const TolkiLogo(size: 22),
              const SizedBox(height: 28),
              const Text(
                'Hi! welcome to Tolki',
                style: TextStyle(
                  color: kTextDark,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Create your account',
                style: TextStyle(color: kTextGrey, fontSize: 13),
              ),
              const SizedBox(height: 40),
              const Text(
                'Enter your phone number',
                style: TextStyle(
                  color: kTextDark,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _countryPicker(),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      height: 52,
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: kFieldBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: TextField(
                        controller: _phone,
                        autofocus: true,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(_country.length),
                        ],
                        style: const TextStyle(color: kTextDark, fontSize: 15),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                          prefixText: '${_country.code} ',
                          prefixStyle: const TextStyle(
                            color: kTextGrey,
                            fontSize: 15,
                          ),
                          hintText: 'Phone number',
                          hintStyle: const TextStyle(color: kTextGrey),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'Securing your personal information is our priority.',
                style: TextStyle(color: kTextGrey, fontSize: 12),
              ),
              const Spacer(),
              PrimaryButton(text: 'Next', onPressed: _valid ? _next : null),
            ],
          ),
        ),
      ),
    );
  }

  Widget _countryPicker() {
    return PopupMenuButton<Country>(
      onSelected: (country) => setState(() {
        _country = country;
        _phone.clear();
      }),
      color: Colors.white,
      itemBuilder: (context) => kCountries
          .map(
            (c) => PopupMenuItem(
              value: c,
              child: Text('${c.flag}  ${c.name}  ${c.code}'),
            ),
          )
          .toList(),
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: kFieldBg,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Text(_country.flag, style: const TextStyle(fontSize: 20)),
            const Icon(Icons.arrow_drop_down, color: kPurple),
          ],
        ),
      ),
    );
  }
}

class VerifyScreen extends StatefulWidget {
  const VerifyScreen({super.key, required this.phone});

  final String phone;

  @override
  State<VerifyScreen> createState() => _VerifyScreenState();
}

class _VerifyScreenState extends State<VerifyScreen> {
  static const int _length = 4;

  final _code = TextEditingController();
  final _focus = FocusNode();
  final _random = Random();
  late String _sentCode;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _code.addListener(() => setState(() => _error = false));
    _focus.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) => _sendCode());
  }

  @override
  void dispose() {
    _code.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _sendCode() {
    _sentCode = (1000 + _random.nextInt(9000)).toString();
    _code.clear();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('From Messages: Tolki code $_sentCode'),
          duration: const Duration(seconds: 6),
        ),
      );
  }

  void _verify() {
    if (_code.text == _sentCode) {
      FocusScope.of(context).unfocus();
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => ChatsReadyScreen(phone: widget.phone)),
        (route) => route.isFirst,
      );
    } else {
      setState(() => _error = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        foregroundColor: kTextDark,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            children: [
              const Text(
                'Verify Phone',
                style: TextStyle(
                  color: kTextDark,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Code has been sent to ${widget.phone}',
                style: const TextStyle(
                  color: kTextDark,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 28),
              _otpBoxes(),
              if (_error)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Text(
                    'Kod noto\'g\'ri, qaytadan kiriting',
                    style: TextStyle(color: Color(0xFFE5484D), fontSize: 13),
                  ),
                ),
              const SizedBox(height: 28),
              const Text(
                'Didn\'t get OTP Code ?',
                style: TextStyle(
                  color: kTextDark,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              TextButton(
                onPressed: _sendCode,
                style: TextButton.styleFrom(foregroundColor: kPurple),
                child: const Text(
                  'Resend Code',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
              const Spacer(),
              PrimaryButton(
                text: 'Verify',
                onPressed: _code.text.length == _length ? _verify : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _otpBoxes() {
    final text = _code.text;
    return GestureDetector(
      onTap: () => _focus.requestFocus(),
      child: Stack(
        children: [
          Opacity(
            opacity: 0,
            child: SizedBox(
              height: 1,
              child: TextField(
                controller: _code,
                focusNode: _focus,
                autofocus: true,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(_length),
                ],
                onSubmitted: (_) {
                  if (_code.text.length == _length) _verify();
                },
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < _length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: _box(
                    digit: i < text.length ? text[i] : null,
                    active: _focus.hasFocus && i == text.length,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _box({String? digit, required bool active}) {
    final filled = digit != null;
    final Color background;
    final Color borderColor;
    if (_error) {
      background = const Color(0xFFFDECEC);
      borderColor = const Color(0xFFE5484D);
    } else if (filled) {
      background = kPurple;
      borderColor = kPurple;
    } else if (active) {
      background = Colors.white;
      borderColor = kPurple;
    } else {
      background = kFieldBg;
      borderColor = kFieldBg;
    }
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 64,
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: Text(
        digit ?? (active ? '|' : '-'),
        style: TextStyle(
          color: filled
              ? (_error ? const Color(0xFFE5484D) : Colors.white)
              : (active ? kPurple : kTextGrey),
          fontSize: 20,
          fontWeight: active && !filled ? FontWeight.w300 : FontWeight.w600,
        ),
      ),
    );
  }
}

class ChatsReadyScreen extends StatelessWidget {
  const ChatsReadyScreen({super.key, required this.phone});

  final String phone;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: const TolkiLogo(size: 22),
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
              radius: 40,
              backgroundColor: kPurpleLight,
              child: Icon(Icons.check, color: kPurple, size: 44),
            ),
            const SizedBox(height: 20),
            const Text(
              'Telefon tasdiqlandi!',
              style: TextStyle(
                color: kTextDark,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(phone, style: const TextStyle(color: kTextGrey)),
          ],
        ),
      ),
    );
  }
}
