import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/brand_mark.dart';
import '../../core/widgets/kios_scene.dart';
import '../../core/widgets/mascot.dart';
import '../../core/widgets/status_bar.dart';

/// Papan hijau berisi logo, judul, dan maskot, dengan formulir di bawahnya.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    required this.title,
    required this.subtitle,
    required this.mood,
    required this.children,
    super.key,
  });

  final String title;
  final String subtitle;
  final Mood mood;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            StatusBarStyle(
              onDark: true,
              child: ColoredBox(
                color: c.board,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: BrandMark(
                            size: 40,
                            ring: c.onBoard,
                            background: c.board,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          title,
                          style: context.text.headlineMedium!.copyWith(
                            color: c.onBoard,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          subtitle,
                          style: context.text.bodyMedium!.copyWith(
                            color: c.onBoardMuted,
                          ),
                        ),
                        KiosScene(
                          mood: mood,
                          height: (MediaQuery.sizeOf(context).height * 0.2)
                              .clamp(110, 180),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                24,
                20,
                32 + MediaQuery.paddingOf(context).bottom,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 16,
                    children: children,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PasswordField extends StatefulWidget {
  const PasswordField({
    required this.controller,
    required this.isNew,
    required this.onSubmitted,
    super.key,
  });

  final TextEditingController controller;
  final bool isNew;
  final VoidCallback onSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: widget.controller,
    obscureText: _hidden,
    autocorrect: false,
    enableSuggestions: false,
    textInputAction: TextInputAction.done,
    autofillHints: [
      widget.isNew ? AutofillHints.newPassword : AutofillHints.password,
    ],
    onFieldSubmitted: (_) => widget.onSubmitted(),
    validator: (value) => switch (value ?? '') {
      '' => 'Isi kata sandi dulu.',
      final text when widget.isNew && text.length < 8 =>
        'Kata sandi minimal 8 karakter.',
      _ => null,
    },
    decoration: InputDecoration(
      hintText: widget.isNew ? 'Minimal 8 karakter' : 'Kata sandimu',
      prefixIcon: const Icon(Icons.lock_rounded, size: 20),
      suffixIcon: IconButton(
        onPressed: () => setState(() => _hidden = !_hidden),
        tooltip: _hidden ? 'Tampilkan kata sandi' : 'Sembunyikan kata sandi',
        icon: Icon(
          _hidden ? Icons.visibility_rounded : Icons.visibility_off_rounded,
        ),
      ),
    ),
  );
}

final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

String? validateEmail(String? value) =>
    _email.hasMatch(value?.trim() ?? '') ? null : 'Tulis email yang lengkap.';
