import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/busy_button.dart';
import '../../core/widgets/mascot.dart';
import '../../core/widgets/pieces.dart';
import 'auth_layout.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _emailInput = TextEditingController();
  final _passwordInput = TextEditingController();
  final _submit = GlobalKey<BusyButtonState>();

  @override
  void dispose() {
    _emailInput.dispose();
    _passwordInput.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_form.currentState!.validate()) return;
    await AppScope.of(context).session
        .login(_emailInput.text.trim(), _passwordInput.text);
  }

  @override
  Widget build(BuildContext context) {
    final notice = AppScope.of(context).session.notice;
    return AuthLayout(
      title: 'Cari brand, kamu yang memutuskan',
      subtitle: 'Agent bekerja, tidak ada yang terkirim tanpa izinmu.',
      mood: Mood.ready,
      children: [
        if (notice != null) Note(notice, tone: TagTone.wait),
        Form(
          key: _form,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                LabeledField(
                  label: 'Email',
                  child: TextFormField(
                    controller: _emailInput,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autocorrect: false,
                    autofillHints: const [AutofillHints.email],
                    validator: validateEmail,
                    decoration: const InputDecoration(
                      hintText: 'nama@email.com',
                      prefixIcon: Icon(Icons.mail_rounded, size: 20),
                    ),
                  ),
                ),
                LabeledField(
                  label: 'Kata sandi',
                  child: PasswordField(
                    controller: _passwordInput,
                    isNew: false,
                    onSubmitted: () => _submit.currentState?.press(),
                  ),
                ),
              ],
            ),
          ),
        ),
        BusyButton(key: _submit, label: 'Masuk', onPressed: _login),
        BusyButton(
          label: 'Coba tanpa daftar',
          look: ButtonLook.soft,
          onPressed: () async {
            unawaited(showSheet<void>(context, (_) => const _GuestSheet()));
          },
        ),
        Text(
          'Akun coba berisi ruang kerja kosong dan dihapus setelah 7 hari.',
          textAlign: TextAlign.center,
          style: context.text.bodySmall,
        ),
        TextButton(
          onPressed: () => context.go('/daftar'),
          child: const Text('Belum punya akun? Daftar'),
        ),
      ],
    );
  }
}

class _GuestSheet extends StatefulWidget {
  const _GuestSheet();

  @override
  State<_GuestSheet> createState() => _GuestSheetState();
}

class _GuestSheetState extends State<_GuestSheet> {
  final _name = TextEditingController();
  final _submit = GlobalKey<BusyButtonState>();
  String? _problem;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _enter() async {
    final name = _name.text.trim();
    if (name.length < 2) {
      setState(() => _problem = 'Tulis minimal 2 huruf.');
      return;
    }
    await AppScope.of(context).session.enterAsGuest(name);
    // Lembar ini bisa sudah tertutup sendiri karena halamannya berganti.
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Siapa namamu?', style: context.text.titleLarge),
      const SizedBox(height: 4),
      Text(
        'Dipakai agent untuk memperkenalkanmu di proposal.',
        style: context.text.bodyMedium,
      ),
      const SizedBox(height: 16),
      LabeledField(
        label: 'Nama atau nama akunmu',
        child: TextField(
          controller: _name,
          autofocus: true,
          maxLength: 60,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          onChanged: (_) => setState(() => _problem = null),
          onSubmitted: (_) => _submit.currentState?.press(),
          decoration: InputDecoration(
            errorText: _problem,
            counterText: '',
            prefixIcon: const Icon(Icons.person_rounded, size: 20),
          ),
        ),
      ),
      const SizedBox(height: 16),
      BusyButton(key: _submit, label: 'Mulai mencoba', onPressed: _enter),
    ],
  );
}
