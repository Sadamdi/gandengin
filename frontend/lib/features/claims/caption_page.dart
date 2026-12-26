import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/appear.dart';
import '../../core/widgets/art.dart';
import '../../core/widgets/busy_button.dart';
import '../../core/widgets/live_query.dart';
import '../../core/widgets/mascot.dart';
import '../../core/widgets/motion.dart';
import '../../core/widgets/pieces.dart';
import '../discover/data/program.dart';
import '../studio/data/script.dart';
import 'finding_view.dart';

/// Memeriksa caption atau kalimat apa pun, tanpa membuat naskah dulu.
class CaptionPage extends StatefulWidget {
  const CaptionPage({this.initialText, super.key});

  /// Teks yang dibagikan aplikasi lain.
  final String? initialText;

  @override
  State<CaptionPage> createState() => _CaptionPageState();
}

class _CaptionPageState extends State<CaptionPage> {
  static const _maxLength = 2000;

  late final _text = TextEditingController(
    text: widget.initialText?.characters.take(_maxLength).toString(),
  );
  final _field = FocusNode();
  final _scroll = ScrollController();
  Program? _program;
  bool _checking = false;
  String? _problem;

  /// Hasil terakhir beserta teks yang diperiksa. Null berarti belum diperiksa.
  ({String text, List<Finding> findings})? _result;

  @override
  void dispose() {
    _text.dispose();
    _field.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    final text = _text.text.trim();
    if (text.length < 3) {
      setState(() => _problem = 'Tulis atau tempel captionnya dulu.');
      return;
    }
    _field.unfocus();
    setState(() => _checking = true);
    try {
      final findings = await AppScope.of(context).claims
          .check(text, programId: _program?.id);
      if (!mounted) return;
      setState(() => _result = (text: text, findings: findings));
      if (_scroll.hasClients) {
        await _scroll.animateTo(
          0,
          duration: context.stillMotion
              ? const Duration(milliseconds: 1)
              : Motion.slow,
          curve: Motion.curve,
        );
      }
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim() ?? '';
    if (!mounted) return;
    if (text.isEmpty) return showMessage(context, 'Papan klip kosong.');
    setState(() {
      _text.text = text.characters.take(_maxLength).toString();
      _problem = null;
    });
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _text.text.trim()));
    if (mounted) showMessage(context, 'Caption disalin.');
  }

  Future<void> _pickProgram() async {
    final picked = await showSheet<(Program?,)>(
      context,
      (_) => const _ProgramPicker(),
    );
    if (picked != null && mounted) setState(() => _program = picked.$1);
  }

  void _edit() => setState(() {
    _result = null;
    _field.requestFocus();
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Cek caption')),
    body: Column(
      children: [
        Expanded(
          child: ScanSweep(
            active: _checking,
            child: ListView(
              controller: _scroll,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: switch (_result) {
                final result? => _results(result.text, result.findings),
                null => _form(),
              },
            ),
          ),
        ),
        BottomActions(
          children: [
            if (_result case final result?)
              Row(
                spacing: 10,
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _edit,
                      child: const Text('Ubah teks'),
                    ),
                  ),
                  if (result.findings.isEmpty)
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _copy,
                        icon: const Icon(Icons.content_copy_rounded, size: 20),
                        label: const Text('Salin'),
                      ),
                    ),
                ],
              )
            else
              BusyButton(
                label: _checking ? 'Sedang diperiksa' : 'Periksa caption',
                icon: Icons.fact_check_rounded,
                onPressed: _check,
              ),
          ],
        ),
      ],
    ),
  );

  List<Widget> _form() => [
    Row(
      children: [
        Expanded(
          child: Text(
            'Cari janji dan klaim yang bisa bikin kontenmu ditegur.',
            style: context.text.titleLarge,
          ),
        ),
        const SizedBox(width: 8),
        const ArtImage(Art.caption, width: 116, height: 116),
      ],
    ),
    const SizedBox(height: 12),
    Semantics(
      label: 'Caption',
      child: TextField(
        controller: _text,
        focusNode: _field,
        minLines: 7,
        maxLines: 14,
        maxLength: _maxLength,
        textCapitalization: TextCapitalization.sentences,
        onChanged: (_) {
          if (_problem != null) setState(() => _problem = null);
        },
        decoration: InputDecoration(
          hintText: 'Tulis atau tempel caption di sini',
          errorText: _problem,
        ),
      ),
    ),
    Row(
      children: [
        TextButton.icon(
          onPressed: _paste,
          icon: const Icon(Icons.content_paste_rounded, size: 20),
          label: const Text('Tempel'),
        ),
      ],
    ),
    const SizedBox(height: 8),
    Text('Produknya', style: context.text.titleSmall),
    const SizedBox(height: 6),
    _ProgramField(
      program: _program,
      onTap: _pickProgram,
      onClear: () => setState(() => _program = null),
    ),
    const SizedBox(height: 16),
    const Note(
      'Teksnya tidak disimpan. Dari aplikasi lain, blok kalimatnya lalu pilih Cek klaim.',
    ),
  ];

  List<Widget> _results(String text, List<Finding> findings) => [
    Row(
      children: [
        Mascot(
          mood: findings.isEmpty ? Mood.done : Mood.confused,
          size: 96,
          playful: true,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  findings.isEmpty
                      ? 'Tidak ada temuan'
                      : '${findings.length} kalimat perlu dilihat',
                  style: context.text.titleLarge,
                ),
                const SizedBox(height: 2),
                Text(
                  findings.isEmpty
                      ? 'Bukan jaminan lolos. Tetap cocokkan dengan aturan platformnya.'
                      : 'Ganti dengan kalimatmu sendiri, lalu periksa lagi.',
                  style: context.text.bodyMedium,
                ),
              ],
            ),
          ),
        ),
      ],
    ),
    const SizedBox(height: 14),
    Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text.rich(
          markFindings(context, text, findings),
          style: context.text.bodyLarge,
        ),
      ),
    ),
    for (final (index, finding) in findings.indexed)
      Appear(index: index, child: FindingBox(finding)),
  ];
}

class _ProgramField extends StatelessWidget {
  const _ProgramField({
    required this.program,
    required this.onTap,
    required this.onClear,
  });

  final Program? program;
  final VoidCallback onTap, onClear;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final program = this.program;
    return Material(
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: c.line, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 4, 8),
          child: Row(
            children: [
              ProductStage(program?.art ?? Art.umum, size: 44, radius: 10),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  program == null
                      ? 'Pilih produk, supaya aturannya ikut dicek'
                      : program.name,
                  style: program == null
                      ? context.text.bodyMedium
                      : context.text.titleMedium,
                ),
              ),
              if (program == null)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Icon(Icons.expand_more_rounded, color: c.muted),
                )
              else
                IconButton(
                  onPressed: onClear,
                  tooltip: 'Tanpa produk',
                  icon: const Icon(Icons.close_rounded),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgramPicker extends StatelessWidget {
  const _ProgramPicker();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Caption ini untuk produk apa?', style: context.text.titleLarge),
      const SizedBox(height: 8),
      SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.5,
        child: Theme(
          data: Theme.of(context)
              .copyWith(scaffoldBackgroundColor: context.colors.surface),
          child: LiveQuery<List<Program>>(
            load: (services) async {
              final (own, all) = await (
                services.programs.own(),
                services.programs.search(''),
              ).wait;
              return [...own, ...all];
            },
            builder: (context, programs, _) => ListView(
              children: [
                for (final program in programs)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: ProductStage(program.art, size: 44, radius: 10),
                    title: Text(program.name, style: context.text.titleMedium),
                    subtitle: Text(program.restrictionLabel),
                    onTap: () => Navigator.pop(context, (program as Program?,)),
                  ),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}
