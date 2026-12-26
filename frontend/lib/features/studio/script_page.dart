import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_scope.dart';
import '../../core/launch.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/appear.dart';
import '../../core/widgets/busy_button.dart';
import '../../core/widgets/live_query.dart';
import '../../core/widgets/motion.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/pieces.dart';
import 'data/script.dart';
import 'studio_page.dart';

class ScriptPage extends StatefulWidget {
  const ScriptPage({required this.id, super.key});

  final String id;

  @override
  State<ScriptPage> createState() => _ScriptPageState();
}

class _ScriptPageState extends State<ScriptPage> {
  String get id => widget.id;
  bool _checking = false;

  Future<void> _copy(BuildContext context, Script script) async {
    await Clipboard.setData(ClipboardData(text: script.plainText));
    if (context.mounted) showMessage(context, 'Naskah disalin.');
  }

  Future<void> _check(BuildContext context) async {
    final Script script;
    setState(() => _checking = true);
    try {
      script = await AppScope.of(context).scripts.check(id);
    } finally {
      if (mounted) setState(() => _checking = false);
    }
    if (!context.mounted) return;
    showMessage(
      context,
      script.findings.isEmpty
          ? 'Selesai diperiksa. Tidak ada temuan.'
          : '${script.findings.length} temuan perlu dilihat.',
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Naskah')),
    body: LiveQuery<Script>(
      placeholder: const Skeleton.detail(),
      load: (services) => services.scripts.get(id),
      builder: (context, script, _) => Column(
        children: [
          Expanded(
            child: ScanSweep(
              active: _checking,
              child: _scenes(context, script),
            ),
          ),
          BottomActions(
            children: [
              Row(
                spacing: 10,
                children: [
                  Expanded(
                    child: BusyButton(
                      label: script.isChecked ? 'Periksa lagi' : 'Periksa',
                      icon: Icons.fact_check_rounded,
                      look: ButtonLook.outlined,
                      onPressed: () => _check(context),
                    ),
                  ),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => context.push('/naskah/$id/baca'),
                      icon: const Icon(Icons.videocam_rounded, size: 20),
                      label: const Text('Mode baca'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              BusyButton(
                label: 'Render video',
                icon: Icons.movie_creation_rounded,
                look: ButtonLook.soft,
                onPressed: () async {
                  final video = await AppScope.of(context).videos.render(id);
                  if (context.mounted) context.push('/video/${video.id}');
                },
              ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _scenes(BuildContext context, Script script) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
    children: [
      Row(
        children: [
          Expanded(
            child: Text(script.programName, style: context.text.headlineMedium),
          ),
          IconButton(
            onPressed: () => _copy(context, script),
            tooltip: 'Salin naskah',
            icon: const Icon(Icons.content_copy_rounded, size: 22),
          ),
        ],
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 6,
        children: [CheckTag(script), Tag('${script.durationSeconds} detik')],
      ),
      if (!script.isChecked)
        const Padding(
          padding: EdgeInsets.only(top: 12),
          child: Note(
            'Naskah ini belum diperiksa sejak terakhir diubah. Periksa sebelum merekam.',
            tone: TagTone.good,
          ),
        ),
      const SizedBox(height: 14),
      for (final (index, scene) in script.scenes.indexed)
        Padding(
          // Kartunya tetap sama walau catatan di atasnya hilang.
          key: ValueKey(scene.id),
          padding: const EdgeInsets.only(bottom: 12),
          child: Appear(
            index: index,
            child: _SceneCard(number: index + 1, script: script, scene: scene),
          ),
        ),
    ],
  );
}

class _SceneCard extends StatelessWidget {
  const _SceneCard({
    required this.number,
    required this.script,
    required this.scene,
  });

  final int number;
  final Script script;
  final Scene scene;

  void _edit(BuildContext context, [Finding? finding]) => showSheet<void>(
    context,
    (_) => _SceneEditor(script: script, scene: scene, finding: finding),
  );

  /// Menandai kutipan yang ditemukan di dalam ucapan.
  TextSpan _narration(BuildContext context, List<Finding> findings) {
    final c = context.colors;
    final text = scene.narration;
    final ranges = [
      for (final finding in findings)
        if (text.indexOf(finding.quote) case final start when start >= 0)
          (start, start + finding.quote.length),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    final spans = <TextSpan>[];
    var cursor = 0;
    for (final (start, end) in ranges) {
      if (start < cursor) continue;
      spans
        ..add(TextSpan(text: text.substring(cursor, start)))
        ..add(
          TextSpan(
            text: text.substring(start, end),
            style: TextStyle(
              backgroundColor: c.dangerSoft,
              color: c.danger,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      cursor = end;
    }
    spans.add(TextSpan(text: text.substring(cursor)));
    return TextSpan(children: spans);
  }

  @override
  Widget build(BuildContext context) {
    final findings = script.findings
        .where((finding) => finding.sceneId == scene.id)
        .toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '$number. ${scene.role.label}',
                    style: context.text.titleLarge,
                  ),
                ),
                IconButton(
                  onPressed: () => _edit(context),
                  tooltip: 'Ubah adegan $number',
                  color: context.colors.muted,
                  icon: const Icon(Icons.edit_rounded, size: 20),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(scene.visual, style: context.text.bodyMedium),
                  const SizedBox(height: 6),
                  Text.rich(
                    _narration(context, findings),
                    style: context.text.bodyLarge,
                  ),
                  _Findings([
                    for (final finding in findings)
                      Appear(
                        index: 1,
                        child: _FindingBox(
                          finding,
                          onEdit: () => _edit(context, finding),
                        ),
                      ),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kotak temuan yang membuka tempatnya sendiri di dalam kartu.
class _Findings extends StatelessWidget {
  const _Findings(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
    // AnimatedSize tidak menerima durasi nol.
    if (context.stillMotion) return column;
    return AnimatedSize(
      duration: Motion.standard,
      curve: Motion.curve,
      alignment: Alignment.topCenter,
      child: column,
    );
  }
}

class _FindingBox extends StatelessWidget {
  const _FindingBox(this.finding, {required this.onEdit});

  final Finding finding;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final style = context.text.bodyMedium!.copyWith(color: c.ink);
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      decoration: BoxDecoration(
        color: c.dangerSoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.gavel_rounded, size: 18, color: c.danger),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${finding.riskLabel}: ${finding.ruleTitle}',
                  style: context.text.titleSmall!.copyWith(color: c.danger),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(finding.reason, style: style),
          const SizedBox(height: 4),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: 'Saran: ', style: context.text.titleSmall),
                TextSpan(text: finding.suggestion),
              ],
            ),
            style: style,
          ),
          Wrap(
            children: [
              TextButton(onPressed: onEdit, child: const Text('Ubah kalimat')),
              if (finding.ruleUrl case final url?)
                TextButton(
                  onPressed: () => openLink(
                    context,
                    Uri.parse(url),
                    'Aturannya tidak bisa dibuka.',
                  ),
                  child: const Text('Baca aturannya'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SceneEditor extends StatefulWidget {
  const _SceneEditor({
    required this.script,
    required this.scene,
    required this.finding,
  });

  final Script script;
  final Scene scene;
  final Finding? finding;

  @override
  State<_SceneEditor> createState() => _SceneEditorState();
}

class _SceneEditorState extends State<_SceneEditor> {
  late final _visual = TextEditingController(text: widget.scene.visual);
  late final _narration = TextEditingController(text: widget.scene.narration);

  @override
  void dispose() {
    _visual.dispose();
    _narration.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final navigator = Navigator.of(context);
    await AppScope.of(context).scripts.saveScene(
      widget.script,
      widget.scene.copyWith(
        visual: _visual.text.trim(),
        narration: _narration.text.trim(),
      ),
    );
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        'Ubah adegan ${widget.scene.role.label}',
        style: context.text.titleLarge,
      ),
      const SizedBox(height: 12),
      if (widget.finding case final finding?) ...[
        Note(
          finding.suggestion,
          tone: TagTone.good,
          icon: Icons.edit_note_rounded,
        ),
        const SizedBox(height: 12),
      ],
      LabeledField(
        label: 'Ucapan',
        child: TextField(
          controller: _narration,
          minLines: 3,
          maxLines: 7,
          maxLength: 1000,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(counterText: ''),
        ),
      ),
      const SizedBox(height: 14),
      LabeledField(
        label: 'Gambar',
        child: TextField(
          controller: _visual,
          minLines: 2,
          maxLines: 4,
          maxLength: 500,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(counterText: ''),
        ),
      ),
      const SizedBox(height: 16),
      BusyButton(label: 'Simpan adegan', onPressed: _save),
    ],
  );
}
