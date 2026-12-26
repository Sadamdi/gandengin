import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_client.dart';
import '../../core/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/live_query.dart';

const suggestedNiches = ['Peralatan dapur', 'Perawatan kulit', 'Olahraga'];

/// Isian tugas pencarian. Dipakai di Beranda dan Cari.
class SearchTask extends StatefulWidget {
  const SearchTask({super.key});

  @override
  State<SearchTask> createState() => _SearchTaskState();
}

class _SearchTaskState extends State<SearchTask> {
  final _niche = TextEditingController();
  bool _busy = false;
  String? _problem;

  @override
  void dispose() {
    _niche.dispose();
    super.dispose();
  }

  Future<void> _start([String? preset]) async {
    if (_busy) return;
    final niche = (preset ?? _niche.text).trim();
    if (niche.length < 2) {
      setState(() => _problem = 'Tulis produk atau topiknya dulu.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      final run = await AppScope.of(context).runs.findPrograms(niche);
      if (!mounted) return;
      _niche.clear();
      context.push('/tugas/${run.id}');
    } on ApiException catch (error) {
      if (mounted) showMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          container: true,
          child: TextField(
            controller: _niche,
            enabled: !_busy,
            maxLength: 80,
            textInputAction: TextInputAction.search,
            onChanged: (_) {
              if (_problem != null) setState(() => _problem = null);
            },
            onSubmitted: (_) => _start(),
            decoration: InputDecoration(
              hintText: 'Contoh: alat masak kos',
              errorText: _problem,
              counterText: '',
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 17,
              ),
              suffixIcon: Padding(
                padding: const EdgeInsets.all(5),
                child: IconButton.filled(
                  onPressed: _busy ? null : _start,
                  tooltip: 'Suruh agent mencari',
                  style: IconButton.styleFrom(
                    // Isian mewarnai ikonnya sendiri, jadi warnanya ditulis di sini.
                    foregroundColor: c.onPrimary,
                    minimumSize: const Size(48, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: _busy
                      ? SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            color: c.muted,
                          ),
                        )
                      : const Icon(Icons.search_rounded),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            spacing: 8,
            children: [
              for (final niche in suggestedNiches)
                ActionChip(
                  label: Text(niche),
                  onPressed: _busy ? null : () => _start(niche.toLowerCase()),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
