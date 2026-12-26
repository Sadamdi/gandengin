import 'package:flutter/material.dart';

import '../../core/launch.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/live_query.dart';
import '../../core/widgets/pieces.dart';
import '../../core/widgets/skeleton.dart';
import '../proposals/new_proposal_sheet.dart';
import '../studio/new_script_sheet.dart';
import 'data/program.dart';
import 'program_card.dart';

class ProgramPage extends StatelessWidget {
  const ProgramPage({required this.id, this.known, super.key});

  final String id;

  /// Diisi kalau dibuka dari kartu, jadi isinya langsung tampil.
  final Program? known;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Detail program')),
    body: LiveQuery<Program>(
      initial: known,
      placeholder: const Skeleton.detail(),
      load: (services) => services.programs.get(id),
      builder: (context, program, _) => Column(
        children: [
          Expanded(child: _Details(program)),
          BottomActions(
            children: [
              FilledButton(
                onPressed: () => showSheet<void>(
                  context,
                  (_) => NewProposalSheet(program: program),
                ),
                child: const Text('Buat proposal'),
              ),
              OutlinedButton(
                onPressed: () => showSheet<void>(
                  context,
                  (_) => NewScriptSheet(program: program),
                ),
                child: const Text('Buat naskah video'),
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
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = context.text;
    final shortCommission = program.commissionLabel.length <= 6;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        if (program.isSample)
          const Align(
            alignment: Alignment.centerLeft,
            child: Tag('Contoh, bukan brand asli'),
          ),
        const SizedBox(height: 10),
        Text(program.name, style: text.headlineMedium),
        const SizedBox(height: 4),
        Text(program.summary, style: text.bodyLarge!.copyWith(color: c.muted)),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CommissionHero(
                          program,
                          style:
                              (shortCommission
                                      ? text.displaySmall
                                      : text.titleLarge)!
                                  .copyWith(color: c.primary),
                        ),
                        Text('komisi', style: text.bodyMedium),
                      ],
                    ),
                  ),
                  VerticalDivider(color: c.line, width: 33, thickness: 1.5),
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
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text('Aturan program', style: text.titleLarge),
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
                    child: Icon(
                      Icons.gavel_rounded,
                      size: 20,
                      color: c.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(rule, style: text.bodyLarge)),
                ],
              ),
            ),
        const SizedBox(height: 16),
        Note(switch (program) {
          Program(isSample: true) => 'Program ini fiktif. Pakai untuk mencoba alurnya dari awal sampai akhir.',
          Program(verified: true) =>
            'Sudah diverifikasi oleh registri program.',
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
                'Halaman pendaftaran tidak bisa dibuka.',
              ),
              icon: const Icon(Icons.open_in_new_rounded, size: 20),
              label: const Text('Buka halaman pendaftaran'),
            ),
          ),
        ],
      ],
    );
  }
}
