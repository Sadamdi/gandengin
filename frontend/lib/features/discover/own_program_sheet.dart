import 'package:flutter/material.dart';

import '../../core/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/art.dart';
import '../../core/widgets/busy_button.dart';
import '../../core/widgets/pieces.dart';
import '../runs/start_run.dart';
import 'data/program.dart';

/// Menambah atau mengubah produk dari etalase pengguna sendiri. Mengembalikan
/// true kalau produknya dihapus.
class OwnProgramSheet extends StatefulWidget {
  const OwnProgramSheet({this.program, super.key});

  final Program? program;

  @override
  State<OwnProgramSheet> createState() => _OwnProgramSheetState();
}

class _OwnProgramSheetState extends State<OwnProgramSheet> {
  late final _name = TextEditingController(text: widget.program?.name);
  late final _category = TextEditingController(text: widget.program?.category);
  late final _percent = TextEditingController(
    text: widget.program?.percent == null
        ? null
        : widget.program!.commissionLabel.replaceAll('%', ''),
  );
  late final _rules = TextEditingController(
    text: widget.program?.restrictions.join('\n'),
  );
  late final _url = TextEditingController(text: widget.program?.signupUrl);
  Map<String, String> _problems = const {};

  @override
  void dispose() {
    for (final controller in [_name, _category, _percent, _rules, _url]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim(), category = _category.text.trim();
    final percentText = _percent.text.trim().replaceAll(',', '.');
    final percent = double.tryParse(percentText);
    final rules = [
      for (final line in _rules.text.split('\n'))
        if (line.trim().length >= 3) line.trim(),
    ];
    var link = _url.text.trim();
    if (link.isNotEmpty && !link.contains('://')) link = 'https://$link';
    final uri = Uri.tryParse(link);
    final problems = {
      if (name.length < 2) 'nama': 'Tulis nama produknya.',
      if (category.length < 2) 'jenis': 'Pilih atau tulis jenisnya.',
      if (percentText.isNotEmpty &&
          (percent == null || percent < 0 || percent > 100))
        'komisi': 'Isi angka 0 sampai 100.',
      if (rules.length > 10) 'aturan': 'Paling banyak 10 aturan.',
      if (link.isNotEmpty &&
          (uri == null || !uri.host.contains('.') || !uri.isScheme('https')) &&
          !(uri?.isScheme('http') ?? false))
        'tautan': 'Tautannya belum lengkap.',
    };
    setState(() => _problems = problems);
    if (problems.isNotEmpty) return;
    final navigator = Navigator.of(context);
    await AppScope.of(context).programs.saveOwn({
      'name': name,
      'category': category,
      'summary': widget.program?.summary ?? '',
      'commissionPercent': percent,
      'restrictions': rules,
      'productUrl': link.isEmpty ? null : link,
    }, id: widget.program?.id);
    navigator.pop(false);
  }

  Future<void> _remove() async {
    final navigator = Navigator.of(context);
    await AppScope.of(context).programs.removeOwn(widget.program!.id);
    navigator.pop(true);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.program == null ? 'Tambah produkmu' : 'Ubah produkmu',
                  style: context.text.titleLarge,
                ),
                Text(
                  'Dari etalase yang sudah kamu punya. Hanya kamu yang bisa melihatnya.',
                  style: context.text.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Gambarnya mengikuti jenis yang ditulis.
          ListenableBuilder(
            listenable: Listenable.merge([_name, _category]),
            builder: (context, _) => ProductStage(
              Art.forProduct(_category.text, _name.text),
              size: 76,
            ),
          ),
        ],
      ),
      const SizedBox(height: 16),
      LabeledField(
        label: 'Nama produk',
        child: TextField(
          controller: _name,
          maxLength: 120,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            hintText: 'Contoh: sepatu lari ringan',
            counterText: '',
            errorText: _problems['nama'],
          ),
        ),
      ),
      const SizedBox(height: 14),
      LabeledField(
        label: 'Jenis',
        child: TextField(
          controller: _category,
          maxLength: 80,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: 'Contoh: olahraga',
            counterText: '',
            errorText: _problems['jenis'],
          ),
        ),
      ),
      const SizedBox(height: 6),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          spacing: 8,
          children: [
            for (final category in suggestedNiches.keys)
              ActionChip(
                label: Text(category),
                onPressed: () => _category.text = category,
              ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      LabeledField(
        label: 'Komisi dalam persen, kosongkan kalau tidak tahu',
        child: TextField(
          controller: _percent,
          maxLength: 5,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            hintText: 'Contoh: 7,5',
            counterText: '',
            suffixText: '%',
            errorText: _problems['komisi'],
          ),
        ),
      ),
      const SizedBox(height: 14),
      LabeledField(
        label: 'Aturan dari penjual, satu per baris',
        child: TextField(
          controller: _rules,
          minLines: 2,
          maxLines: 6,
          maxLength: 1500,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: 'Dilarang menjanjikan gratis ongkir',
            counterText: '',
            errorText: _problems['aturan'],
          ),
        ),
      ),
      const SizedBox(height: 14),
      LabeledField(
        label: 'Tautan produk, boleh dikosongkan',
        child: TextField(
          controller: _url,
          maxLength: 500,
          keyboardType: TextInputType.url,
          autocorrect: false,
          decoration: InputDecoration(
            hintText: 'https://',
            counterText: '',
            errorText: _problems['tautan'],
          ),
        ),
      ),
      const SizedBox(height: 18),
      BusyButton(label: 'Simpan produk', onPressed: _save),
      if (widget.program != null) ...[
        const SizedBox(height: 4),
        DangerTextButton(label: 'Hapus dari daftarku', onPressed: _remove),
      ],
    ],
  );
}
