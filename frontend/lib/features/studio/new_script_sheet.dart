import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/busy_button.dart';
import '../discover/data/program.dart';

class NewScriptSheet extends StatefulWidget {
  const NewScriptSheet({required this.program, super.key});

  final Program program;

  @override
  State<NewScriptSheet> createState() => _NewScriptSheetState();
}

class _NewScriptSheetState extends State<NewScriptSheet> {
  double _seconds = 30;

  Future<void> _start() async {
    final router = GoRouter.of(context);
    final navigator = Navigator.of(context);
    final run = await AppScope.of(context).runs
        .draftScript(widget.program.id, _seconds.round());
    navigator.pop();
    router.push('/tugas/${run.id}');
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        'Naskah untuk ${widget.program.name}',
        style: context.text.titleLarge,
      ),
      const SizedBox(height: 4),
      Text(
        'Agent menulis per adegan, lalu memeriksa kalimat yang berisiko melanggar aturan.',
        style: context.text.bodyMedium,
      ),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(child: Text('Lama video', style: context.text.titleSmall)),
          Text(
            '${_seconds.round()} detik',
            style: context.text.titleLarge!.copyWith(
              color: context.colors.primary,
            ),
          ),
        ],
      ),
      Slider(
        value: _seconds,
        min: 15,
        max: 90,
        divisions: 15,
        label: '${_seconds.round()} detik',
        semanticFormatterCallback: (value) => '${value.round()} detik',
        onChanged: (value) => setState(() => _seconds = value),
      ),
      const SizedBox(height: 12),
      BusyButton(label: 'Tulis naskah', onPressed: _start),
    ],
  );
}
