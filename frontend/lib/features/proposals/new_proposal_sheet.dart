import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/busy_button.dart';
import '../../core/widgets/pieces.dart';
import '../discover/data/program.dart';

class NewProposalSheet extends StatefulWidget {
  const NewProposalSheet({required this.program, super.key});

  final Program program;

  @override
  State<NewProposalSheet> createState() => _NewProposalSheetState();
}

class _NewProposalSheetState extends State<NewProposalSheet> {
  /// Profil terakhir disimpan di HP supaya tidak perlu diketik ulang.
  static const _key = 'creator_profile';

  final _profile = TextEditingController();
  String? _problem;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((saved) {
      if (mounted && _profile.text.isEmpty) {
        _profile.text = saved.getString(_key) ?? '';
      }
    });
  }

  @override
  void dispose() {
    _profile.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final profile = _profile.text.trim();
    if (profile.length < 10) {
      setState(() => _problem = 'Ceritakan sedikit lagi, minimal 10 huruf.');
      return;
    }
    final router = GoRouter.of(context);
    final navigator = Navigator.of(context);
    final run = await AppScope.of(context).runs
        .draftProposal(widget.program.id, profile);
    await (await SharedPreferences.getInstance()).setString(_key, profile);
    navigator.pop();
    router.push('/tugas/${run.id}');
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Ceritakan dirimu ke brand', style: context.text.titleLarge),
      const SizedBox(height: 4),
      Text(
        'Agent hanya memakai yang kamu tulis di sini. Angka yang tidak ada tidak akan ditambahkan.',
        style: context.text.bodyMedium,
      ),
      const SizedBox(height: 14),
      LabeledField(
        label: 'Kontenmu tentang apa, dan siapa penontonnya?',
        child: TextField(
          controller: _profile,
          minLines: 4,
          maxLines: 7,
          maxLength: 1000,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) {
            if (_problem != null) setState(() => _problem = null);
          },
          decoration: InputDecoration(
            hintText: 'Contoh: aku membuat video resep murah untuk anak kos, dua kali seminggu.',
            errorText: _problem,
          ),
        ),
      ),
      const SizedBox(height: 12),
      BusyButton(label: 'Tulis draf proposal', onPressed: _start),
    ],
  );
}
