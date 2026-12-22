import 'package:flutter/material.dart';

import 'auth_screens.dart';
import 'state.dart';
import 'widgets.dart';

class PasswordResetScreen extends StatefulWidget {
  const PasswordResetScreen({super.key, this.initialEmail = ''});

  final String initialEmail;

  @override
  State<PasswordResetScreen> createState() => _PasswordResetScreenState();
}

class _PasswordResetScreenState extends State<PasswordResetScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail);

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _send() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => InstructionsSentScreen(email: _email.text.trim()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: kPeach,
      appBar: backAppBar(context, background: kPeach),
      body: Form(
        key: _formKey,
        child: _CenteredColumn(
          children: [
            Text(l10n.passwordResetTitle, style: _title),
            const SizedBox(height: 12),
            Text(l10n.passwordResetBody, textAlign: TextAlign.center, style: _body),
            const SizedBox(height: 24),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: lineDecoration(l10n.emailLabel),
              validator: Validators(l10n).email,
            ),
            const SizedBox(height: 24),
            PrimaryButton(text: l10n.send, onPressed: _send),
          ],
        ),
      ),
    );
  }
}

const TextStyle _title = TextStyle(color: kNavy, fontSize: 26);
const TextStyle _body = TextStyle(color: kNavy, fontSize: 13, height: 1.6);

class _CenteredColumn extends StatelessWidget {
  const _CenteredColumn({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
        child: Column(mainAxisSize: MainAxisSize.min, children: children),
      ),
    );
  }
}

class InstructionsSentScreen extends StatelessWidget {
  const InstructionsSentScreen({super.key, required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: kPeach,
      appBar: backAppBar(context, background: kPeach),
      body: _CenteredColumn(
        children: [
          const SizedBox(
            width: 100,
            height: 70,
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  top: 4,
                  child: Blob(color: Color(0xFFF9CDB8), width: 44, height: 50),
                ),
                Positioned(
                  right: 0,
                  top: 14,
                  child: Blob(color: kYellow, width: 44, height: 40, angle: 0.6),
                ),
                Positioned(
                  left: 24,
                  top: 4,
                  child: Blob(color: kOrange, width: 48, height: 60, angle: -0.3),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(l10n.instructionsSentTitle, style: _title),
          const SizedBox(height: 12),
          Text(
            l10n.instructionsSentBody(email),
            textAlign: TextAlign.center,
            style: _body,
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            text: l10n.goToEmail,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => ResetEmailScreen(email: email)),
            ),
          ),
        ],
      ),
    );
  }
}

class ResetEmailScreen extends StatelessWidget {
  const ResetEmailScreen({super.key, required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = email.split('@').first;
    return Scaffold(
      appBar: AppBar(
        actions: const [
          Icon(Icons.archive_outlined, size: 20),
          SizedBox(width: 16),
          Icon(Icons.delete_outline, size: 20),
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
              Flexible(
                child: Text(
                  '${l10n.emailSubject} 🔑',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                color: const Color(0xFFEDEDED),
                child: Text(l10n.inbox, style: const TextStyle(fontSize: 10)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(
              backgroundColor: kOrange,
              child: Text('S', style: TextStyle(color: Colors.white)),
            ),
            title: Text(l10n.appTitle),
            subtitle: Text(l10n.emailTo(email)),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.emailHeadline,
            style: const TextStyle(fontSize: 26, height: 1.3),
          ),
          const SizedBox(height: 20),
          Text(l10n.emailGreeting(name)),
          const SizedBox(height: 16),
          Text(l10n.emailBody, style: const TextStyle(height: 1.5)),
          const SizedBox(height: 16),
          Text(l10n.emailExpires, style: const TextStyle(height: 1.5)),
          const SizedBox(height: 28),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => NewPasswordScreen(email: email)),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: kIndigo,
                minimumSize: const Size(160, 44),
              ),
              child: Text(l10n.resetPasswordButton),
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
    shop.resetPassword(widget.email, _password.text);
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => PasswordSavedScreen(email: widget.email)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final labels = [
      l10n.strengthVeryWeak,
      l10n.strengthWeak,
      l10n.strengthMedium,
      l10n.strengthGood,
      l10n.strengthStrong,
    ];
    const colors = [
      Colors.red,
      Colors.deepOrange,
      Colors.amber,
      Colors.lightGreen,
      Colors.green,
    ];
    final strength = _strength;
    return Scaffold(
      backgroundColor: kPeach,
      appBar: backAppBar(context, background: kPeach),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(28, 40, 28, 24),
          children: [
            Text(l10n.newPasswordTitle, style: _title),
            const SizedBox(height: 20),
            TextFormField(
              controller: _password,
              obscureText: true,
              decoration: lineDecoration(l10n.newPasswordLabel),
              validator: (v) => Validators(l10n).password(v, min: 8),
            ),
            if (_password.text.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    for (var i = 0; i < 4; i++)
                      Expanded(
                        child: Container(
                          height: 4,
                          margin: const EdgeInsets.only(right: 4),
                          color: i < strength ? colors[strength] : Colors.black12,
                        ),
                      ),
                    const SizedBox(width: 8),
                    Text(
                      labels[strength],
                      style: TextStyle(color: colors[strength], fontSize: 12),
                    ),
                  ],
                ),
              ),
            TextFormField(
              controller: _confirm,
              obscureText: true,
              decoration: lineDecoration(l10n.confirmPasswordLabel),
              validator: (v) =>
                  v == _password.text ? null : l10n.passwordsDontMatch,
            ),
            const SizedBox(height: 28),
            PrimaryButton(text: l10n.save, onPressed: _save),
          ],
        ),
      ),
    );
  }
}

class PasswordSavedScreen extends StatelessWidget {
  const PasswordSavedScreen({super.key, required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: kPeach,
      appBar: backAppBar(context, background: kPeach),
      body: _CenteredColumn(
        children: [
          Text(l10n.newPasswordTitle, style: _title),
          const SizedBox(height: 12),
          Text(l10n.passwordSavedBody, textAlign: TextAlign.center, style: _body),
          const SizedBox(height: 24),
          PrimaryButton(
            text: l10n.signInButton,
            onPressed: () => Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => SignInScreen(initialEmail: email)),
              (route) => route.isFirst,
            ),
          ),
        ],
      ),
    );
  }
}
