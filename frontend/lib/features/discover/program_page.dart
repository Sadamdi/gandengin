import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/launch.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/art.dart';
import '../../core/widgets/live_query.dart';
import '../../core/widgets/pieces.dart';
import '../../core/widgets/skeleton.dart';
import '../proposals/new_proposal_sheet.dart';
import '../studio/new_script_sheet.dart';
import 'data/program.dart';
import 'earning_estimate.dart';
import 'own_program_sheet.dart';
import 'program_card.dart';

class ProgramPage extends StatelessWidget {
  const ProgramPage({required this.id, this.known, super.key});

  final String id;

  /// Diisi kalau dibuka dari kartu, jadi isinya langsung tampil.
  final Program? known;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: LiveQuery<Program>(
      initial: known,
      placeholder: const SafeArea(child: Skeleton.detail()),
      load: (services) => services.programs.get(id),
      builder: (context, program, _) => Column(
        children: [
          Expanded(child: _Details(program)),
          BottomActions(
            children: [
              FilledButton(
                onPressed: () => showSheet<void>(
                  context,
                  (_) => NewScriptSheet(program: program),
                ),
                child: const Text('Buat naskah video'),
              ),
              OutlinedButton(
                onPressed: () => showSheet<void>(
                  context,
                  (_) => NewProposalSheet(program: program),
                ),
                child: const Text('Buat proposal'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _Details extends StatelessWidget {
  const _Details(this.program);

  final Program program;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      _StageBar(program),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        sliver: SliverList.list(children: _body(context)),
      ),
    ],
  );

  List<Widget> _body(BuildContext context) {
    final c = context.colors;
    final text = context.text;
    return [
      Text(program.name, style: text.headlineMedium),
      const SizedBox(height: 4),
      Text(
        program.summary.isEmpty ? program.category : program.summary,
        style: text.bodyLarge!.copyWith(color: c.muted),
      ),
      const SizedBox(height: 18),
      _Facts(program),
      if (program.percent case final percent? when percent > 0) ...[
        const SizedBox(height: 28),
        EarningEstimate(percent: percent, label: program.commissionLabel),
      ],
      const SizedBox(height: 28),
      Text('Aturan yang harus dijaga', style: text.titleLarge),
      const SizedBox(height: 4),
      if (program.restrictions.isEmpty)
        Text(
          'Syarat tidak tercatat. Bukan berarti bebas, jadi cek di halaman resminya.',
          style: text.bodyLarge,
        )
      else
        for (final rule in program.restrictions)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(Icons.gavel_rounded, size: 20, color: c.primary),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(rule, style: text.bodyLarge)),
              ],
            ),
          ),
      const SizedBox(height: 16),
      Note(switch (program) {
        Program(isOwn: true) => 'Kamu yang menulis produk ini. Naskah dan captionnya diperiksa memakai aturan di atas.',
        Program(isSample: true) => 'Program ini fiktif. Pakai untuk mencoba alurnya dari awal sampai akhir.',
        Program(verified: true) => 'Sudah diverifikasi oleh registri program.',
        _ => 'Belum diverifikasi. Cek lagi syaratnya di halaman resmi sebelum mendaftar.',
      }, icon: program.verified ? Icons.verified_rounded : null),
      if (program.signupUrl case final url?) ...[
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => openLink(
              context,
              Uri.parse(url),
              'Halamannya tidak bisa dibuka.',
            ),
            icon: const Icon(Icons.open_in_new_rounded, size: 20),
            label: Text(
              program.isOwn
                  ? 'Buka halaman produk'
                  : 'Buka halaman pendaftaran',
            ),
          ),
        ),
      ],
    ];
  }
}

/// Barangnya di atas panggung. Panggungnya mengecil saat isinya digulir.
class _StageBar extends StatelessWidget {
  const _StageBar(this.program);

  final Program program;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tall = MediaQuery.sizeOf(context).height;
    return SliverAppBar(
      pinned: true,
      expandedHeight: (tall * 0.3).clamp(150, 270),
      backgroundColor: c.stage,
      actions: [
        if (program.isOwn)
          IconButton(
            tooltip: 'Ubah produk',
            icon: const Icon(Icons.edit_rounded),
            onPressed: () async {
              final removed = await showSheet<bool>(
                context,
                (_) => OwnProgramSheet(program: program),
              );
              if (context.mounted && (removed ?? false)) context.pop();
            },
          ),
        const SizedBox(width: 8),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 26),
            child: Hero(
              tag: programHero(program),
              child: ArtImage(program.art),
            ),
          ),
        ),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(28),
        child: Container(
          height: 28,
          decoration: BoxDecoration(
            color: c.background,
            // Menutup celah tipis di sambungan dengan isi halaman.
            boxShadow: [
              BoxShadow(color: c.background, offset: const Offset(0, 1.5)),
            ],
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
        ),
      ),
    );
  }
}

class _Facts extends StatelessWidget {
  const _Facts(this.program);

  final Program program;

  @override
  Widget build(BuildContext context) {
    final c = context.colors, text = context.text;
    final short = program.commissionLabel.length <= 6;
    // Produk sendiri tidak punya masa cookie.
    final cookie = !program.isOwn;
    return IntrinsicHeight(
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  program.commissionLabel,
                  style: (short ? text.displaySmall : text.titleLarge)!
                      .copyWith(color: c.primary),
                ),
                Text('komisi', style: text.bodyMedium),
              ],
            ),
          ),
          if (cookie) VerticalDivider(color: c.line, width: 33, thickness: 1.5),
          if (cookie)
            Expanded(
              flex: 2,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    program.cookieDays == null
                        ? 'Tidak tercatat'
                        : '${program.cookieDays} hari',
                    style: program.cookieDays == null
                        ? text.titleSmall
                        : text.titleLarge!.copyWith(fontSize: 24),
                  ),
                  Text('masa cookie', style: text.bodyMedium),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
