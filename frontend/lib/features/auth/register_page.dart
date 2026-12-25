import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_scope.dart';
import '../../core/widgets/busy_button.dart';
import '../../core/widgets/mascot.dart';
import '../../core/widgets/pieces.dart';
import 'auth_layout.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _emailInput = TextEditingController();
  final _passwordInput = TextEditingController();
  final _submit = GlobalKey<BusyButtonState>();

  @override
  void dispose() {
    _name.dispose();
    _emailInput.dispose();
    _passwordInput.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_form.currentState!.validate()) return;
    await AppScope.of(context).session.register(
      _name.text.trim(),
      _emailInput.text.trim(),
      _passwordInput.text,
    );
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) context.go('/masuk');
    },
    child: AuthLayout(
      title: 'Buat akun',
      subtitle: 'Namamu dipakai agent saat memperkenalkanmu ke brand.',
      mood: Mood.done,
      children: [
        Form(
          key: _form,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                LabeledField(
                  label: 'Nama yang tampil di proposal',
                  child: TextFormField(
                    controller: _name,
                    maxLength: 60,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.name],
                    validator: (value) => (value?.trim().length ?? 0) < 2
                        ? 'Tulis minimal 2 huruf.'
                        : null,
                    decoration: const InputDecoration(
                      hintText: 'Nama atau nama akunmu',
                      counterText: '',
                      prefixIcon: Icon(Icons.person_rounded, size: 20),
                    ),
                  ),
                ),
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
                    isNew: true,
                    onSubmitted: () => _submit.currentState?.press(),
                  ),
                ),
              ],
            ),
          ),
        ),
        BusyButton(key: _submit, label: 'Buat akun', onPressed: _register),
        TextButton(
          onPressed: () => context.go('/masuk'),
          child: const Text('Sudah punya akun? Masuk'),
        ),
      ],
    ),
  );
}
