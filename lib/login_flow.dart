import 'package:flutter/material.dart';

void main() {
  runApp(const LoginFlowApp());
}

const Color kBackground = Color(0xFF0B0B0C);
const Color kField = Color(0xFF1C1C1E);
const Color kFieldFocusBorder = Color(0xFF3A3A3E);
const Color kPurple = Color(0xFF7536E2);
const Color kPurpleText = Color(0xFF8B5CF6);
const Color kPurpleDark = Color(0xFF34205E);
const Color kLabel = Color(0xFF6E6E73);
const Color kHint = Color(0xFF55555A);
const Color kText = Color(0xFFE5E5EA);
const Color kErrorText = Color(0xFFE5484D);
const Color kErrorField = Color(0xFF2A1416);
const Color kErrorBorder = Color(0xFF7A2A2E);

ThemeData loginTheme() {
  return ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: kBackground,
    colorScheme: ColorScheme.fromSeed(
      seedColor: kPurple,
      brightness: Brightness.dark,
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: kPurpleText,
      selectionColor: Color(0x557536E2),
      selectionHandleColor: kPurpleText,
    ),
  );
}

class LoginFlowApp extends StatelessWidget {
  const LoginFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Login Process',
      debugShowCheckedModeBanner: false,
      theme: loginTheme(),
      home: const LoginScreen(),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  bool _isRegister = false;
  bool _obscure = true;
  bool _loading = false;
  String? _emailError;
  String? _passwordError;

  @override
  void initState() {
    super.initState();
    for (final listenable in [_email, _password, _emailFocus, _passwordFocus]) {
      listenable.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _name.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  bool get _keyboardOpen => MediaQuery.of(context).viewInsets.bottom > 0;

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final email = _email.text.trim();
    final emailValid = RegExp(
      r'^[\w.+-]+@[\w-]+\.[a-zA-Z]{2,}$',
    ).hasMatch(email);
    final passwordValid = _password.text.length >= 8;
    setState(() {
      _emailError = emailValid ? null : 'Invalid email address';
      _passwordError = passwordValid ? null : 'Invalid password';
    });
    if (!emailValid || !passwordValid) return;

    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _loading = false);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WelcomeScreen(
          email: email,
          isNewUser: _isRegister,
        ),
      ),
    );
  }

  void _say(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 32, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.keyboard_double_arrow_left,
                        color: kPurpleText,
                        size: 44,
                      ),
                      const SizedBox(height: 20),
                      _tabs(),
                      const SizedBox(height: 28),
                      if (_isRegister) ...[
                        _label('Full name'),
                        _PlainField(controller: _name, hint: 'Your name'),
                        const SizedBox(height: 18),
                      ],
                      _label('Email address'),
                      _emailField(),
                      if (_emailError != null) _errorText(_emailError!),
                      const SizedBox(height: 18),
                      _label('Password'),
                      _passwordField(),
                      if (_passwordError != null) _errorText(_passwordError!),
                      const SizedBox(height: 28),
                      _signInButton(),
                      if (!_keyboardOpen && !_isRegister) ...[
                        const SizedBox(height: 22),
                        Center(
                          child: TextButton(
                            onPressed: () => _say(
                              'Parolni tiklash havolasi emailingizga yuborildi',
                            ),
                            style: TextButton.styleFrom(
                              foregroundColor: kPurpleText,
                            ),
                            child: const Text(
                              'Forgot password?',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (!_keyboardOpen) _socialLogin(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tabs() {
    Widget tab(String text, bool register) {
      final selected = _isRegister == register;
      return GestureDetector(
        onTap: () => setState(() {
          _isRegister = register;
          _emailError = null;
          _passwordError = null;
        }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 72,
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF2C2C2F) : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            text,
            style: TextStyle(
              color: selected ? kText : kLabel,
              fontSize: 13,
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: kField,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [tab('Log in', false), tab('Register', true)],
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: const TextStyle(color: kLabel, fontSize: 12)),
    );
  }

  Widget _errorText(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        text,
        style: const TextStyle(color: kErrorText, fontSize: 12),
      ),
    );
  }

  Widget _emailField() {
    final hasError = _emailError != null;
    return _FieldBox(
      focused: _emailFocus.hasFocus,
      hasError: hasError,
      child: TextField(
        controller: _email,
        focusNode: _emailFocus,
        enabled: !_loading,
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.next,
        onChanged: (_) {
          if (_emailError != null) setState(() => _emailError = null);
        },
        onSubmitted: (_) => _passwordFocus.requestFocus(),
        style: TextStyle(color: hasError ? kErrorText : kText, fontSize: 14),
        decoration: _decoration(
          hint: 'you@example.com',
          suffix: _email.text.isNotEmpty && _emailFocus.hasFocus
              ? _iconButton(Icons.close, () => _email.clear())
              : null,
        ),
      ),
    );
  }

  Widget _passwordField() {
    final hasError = _passwordError != null;
    final focused = _passwordFocus.hasFocus;
    final showEye = focused || _password.text.isNotEmpty;
    return _FieldBox(
      focused: focused,
      hasError: hasError,
      child: TextField(
        controller: _password,
        focusNode: _passwordFocus,
        enabled: !_loading,
        obscureText: _obscure,
        obscuringCharacter: '•',
        textInputAction: TextInputAction.done,
        onChanged: (_) {
          if (_passwordError != null) setState(() => _passwordError = null);
        },
        onSubmitted: (_) => _submit(),
        style: TextStyle(color: hasError ? kErrorText : kText, fontSize: 14),
        decoration: _decoration(
          hint: 'Your password',
          suffix: showEye
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_password.text.isNotEmpty && focused)
                      _iconButton(Icons.close, () => _password.clear()),
                    _iconButton(
                      _obscure ? Icons.visibility : Icons.visibility_off,
                      () => setState(() => _obscure = !_obscure),
                      color: hasError ? kErrorText : kLabel,
                    ),
                  ],
                )
              : null,
        ),
      ),
    );
  }

  InputDecoration _decoration({required String hint, Widget? suffix}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: kHint, fontSize: 14),
      border: InputBorder.none,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      suffixIcon: suffix,
    );
  }

  Widget _iconButton(IconData icon, VoidCallback onTap, {Color color = kLabel}) {
    return IconButton(
      onPressed: onTap,
      visualDensity: VisualDensity.compact,
      icon: Icon(icon, size: 16, color: color),
    );
  }

  Widget _signInButton() {
    return SizedBox(
      width: double.infinity,
      height: 44,
      child: FilledButton(
        onPressed: _loading ? null : _submit,
        style: FilledButton.styleFrom(
          backgroundColor: kPurple,
          disabledBackgroundColor: kPurpleDark,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
        child: _loading
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white70,
                ),
              )
            : Text(
                _isRegister ? 'Create account' : 'Sign In',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }

  Widget _socialLogin() {
    Widget button(Widget child, String name) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Material(
          color: kField,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => _say('$name orqali kirish'),
            child: SizedBox(width: 30, height: 30, child: Center(child: child)),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        children: [
          const Text(
            'Sign in with',
            style: TextStyle(color: kLabel, fontSize: 12),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              button(const Icon(Icons.apple, size: 16, color: kLabel), 'Apple'),
              button(
                const Icon(Icons.facebook, size: 16, color: kLabel),
                'Facebook',
              ),
              button(
                const Text(
                  '𝕏',
                  style: TextStyle(color: kLabel, fontSize: 14),
                ),
                'X (Twitter)',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FieldBox extends StatelessWidget {
  const _FieldBox({
    required this.child,
    required this.focused,
    required this.hasError,
  });

  final Widget child;
  final bool focused;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final Color borderColor;
    if (hasError) {
      borderColor = kErrorBorder;
    } else if (focused) {
      borderColor = kFieldFocusBorder;
    } else {
      borderColor = kField;
    }
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      decoration: BoxDecoration(
        color: hasError ? kErrorField : kField,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: borderColor),
      ),
      child: child,
    );
  }
}

class _PlainField extends StatefulWidget {
  const _PlainField({required this.controller, required this.hint});

  final TextEditingController controller;
  final String hint;

  @override
  State<_PlainField> createState() => _PlainFieldState();
}

class _PlainFieldState extends State<_PlainField> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _FieldBox(
      focused: _focus.hasFocus,
      hasError: false,
      child: TextField(
        controller: widget.controller,
        focusNode: _focus,
        textInputAction: TextInputAction.next,
        style: const TextStyle(color: kText, fontSize: 14),
        decoration: InputDecoration(
          hintText: widget.hint,
          hintStyle: const TextStyle(color: kHint, fontSize: 14),
          border: InputBorder.none,
          isDense: true,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        ),
      ),
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, required this.email, required this.isNewUser});

  final String email;
  final bool isNewUser;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: kBackground),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle, color: kPurpleText, size: 72),
              const SizedBox(height: 20),
              Text(
                isNewUser ? 'Hisob yaratildi!' : 'Xush kelibsiz!',
                style: const TextStyle(
                  color: kText,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(email, style: const TextStyle(color: kLabel)),
            ],
          ),
        ),
      ),
    );
  }
}
