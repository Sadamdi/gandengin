import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_scope.dart';
import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/busy_button.dart';
import '../../core/widgets/live_query.dart';
import '../../core/widgets/pieces.dart';
import '../../core/widgets/skeleton.dart';
import '../studio/data/script.dart';
import 'data/commission.dart';

/// Menyusun surat banding untuk satu komisi yang ditahan.
class AppealPage extends StatelessWidget {
  const AppealPage({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Surat banding')),
    body: LiveQuery<(Commission, List<Script>)>(
      placeholder: const Skeleton.detail(),
      load: (services) async =>
          (await services.commissions.get(id), await services.scripts.list()),
      builder: (_, data, _) => _AppealView(entry: data.$1, scripts: data.$2),
    ),
  );
}

class _AppealView extends StatefulWidget {
  const _AppealView({required this.entry, required this.scripts});

  final Commission entry;
  final List<Script> scripts;

  @override
  State<_AppealView> createState() => _AppealViewState();
}

class _AppealViewState extends State<_AppealView> {
  final _notice = TextEditingController();
  final _explanation = TextEditingController();
  late final _letter = TextEditingController(text: widget.entry.appeal?.body);
  late bool _editing = widget.entry.appeal == null;
  bool _writing = false;
  String? _scriptId;
  Map<String, String> _problems = const {};

  @override
  void dispose() {
    _notice.dispose();
    _explanation.dispose();
    _letter.dispose();
    super.dispose();
  }

  Future<void> _write() async {
    final notice = _notice.text.trim();
    final explanation = _explanation.text.trim();
    final problems = {
      if (notice.length < 10) 'alasan': 'Salin alasan yang ditulis platform.',
      if (explanation.length < 10) 'cerita': 'Ceritakan sedikit lebih lengkap.',
    };
    setState(() => _problems = problems);
    if (problems.isNotEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() => _writing = true);
    try {
      final saved = await AppScope.of(context).commissions.writeAppeal(
        widget.entry.id,
        notice: notice,
        explanation: explanation,
        scriptId: _scriptId,
      );
      if (!mounted) return;
      setState(() {
        _letter.text = saved.appeal!.body;
        _editing = false;
      });
    } finally {
      if (mounted) setState(() => _writing = false);
    }
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _letter.text.trim()));
    if (mounted) showMessage(context, 'Surat disalin.');
  }

  @override
  Widget build(BuildContext context) {
    final appeal = _editing ? null : widget.entry.appeal;
    return Column(
      children: [
        Expanded(
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              Text(
                widget.entry.programName,
                style: context.text.headlineMedium,
              ),
              Text(
                '${formatRupiah(widget.entry.net)}, ${formatDay(widget.entry.earnedOn)}',
                style: context.text.bodyMedium,
              ),
              const SizedBox(height: 18),
              if (appeal == null) ..._form() else ..._result(appeal),
            ],
          ),
        ),
        BottomActions(
          children: [
            if (appeal == null)
              BusyButton(
                label: _writing ? 'Sedang disusun' : 'Susun surat',
                icon: Icons.edit_note_rounded,
                onPressed: _write,
              )
            else
              Row(
                spacing: 10,
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => setState(() => _editing = true),
                      child: const Text('Susun ulang'),
                    ),
                  ),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _copy,
                      icon: const Icon(Icons.content_copy_rounded, size: 20),
                      label: const Text('Salin'),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }

  Widget _field(
    TextEditingController controller,
    String label,
    String hint, {
    int maxLength = 1000,
    String? problem,
  }) => LabeledField(
    label: label,
    child: TextField(
      controller: controller,
      minLines: 3,
      maxLines: 8,
      maxLength: maxLength,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        hintText: hint,
        counterText: '',
        errorText: problem,
      ),
    ),
  );

  List<Widget> _form() => [
    _field(
      _notice,
      'Alasan dari platform',
      'Tempel isi pemberitahuannya',
      maxLength: 2000,
      problem: _problems['alasan'],
    ),
    const SizedBox(height: 14),
    _field(
      _explanation,
      'Kejadian sebenarnya',
      'Contoh: videonya kurekam sendiri di dapur',
      problem: _problems['cerita'],
    ),
    if (widget.scripts.isNotEmpty) ...[
      const SizedBox(height: 14),
      LabeledField(
        label: 'Naskah kontennya, boleh dikosongkan',
        child: DropdownButtonFormField<String?>(
          initialValue: _scriptId,
          isExpanded: true,
          items: [
            const DropdownMenuItem(child: Text('Tanpa naskah')),
            for (final script in widget.scripts)
              DropdownMenuItem(
                value: script.id,
                child: Text(
                  '${script.programName}, ${script.durationSeconds} detik',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (id) => setState(() => _scriptId = id),
        ),
      ),
    ],
    const SizedBox(height: 16),
    const Note(
      'Tulis yang benar-benar terjadi. Surat ini tidak dikirim otomatis, kamu yang menyalinnya ke platform.',
    ),
  ];

  List<Widget> _result(Appeal appeal) => [
    if (appeal.weakness case final weakness?) ...[
      Note(weakness, tone: TagTone.bad, icon: Icons.warning_rounded),
      const SizedBox(height: 14),
    ],
    LabeledField(
      label: 'Suratnya, masih bisa diubah',
      child: TextField(controller: _letter, minLines: 8, maxLines: null),
    ),
    const SizedBox(height: 18),
    Text('Siapkan buktinya', style: context.text.titleLarge),
    const SizedBox(height: 6),
    for (final item in appeal.evidence)
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Note(item, icon: Icons.attach_file_rounded),
      ),
    const SizedBox(height: 8),
    const Note(
      'Baca ulang sebelum dikirim. Keputusannya tetap di tangan platform.',
    ),
  ];
}
