import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_client.dart';
import '../../core/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/art.dart';
import '../../core/widgets/live_query.dart';
import '../../core/widgets/pressable.dart';

const suggestedNiches = {
  'Peralatan dapur': Art.dapur,
  'Perawatan kulit': Art.kulit,
  'Makanan': Art.makanan,
  'Fesyen': Art.fesyen,
  'Olahraga': Art.olahraga,
  'Elektronik': Art.elektronik,
  'Rumah': Art.rumah,
};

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
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              for (final MapEntry(key: niche, value: art)
                  in suggestedNiches.entries)
                _NicheTile(
                  niche: niche,
                  art: art,
                  onTap: _busy ? null : () => _start(niche.toLowerCase()),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Jenis produk yang bisa langsung dicari, dengan gambar barangnya.
class _NicheTile extends StatelessWidget {
  const _NicheTile({
    required this.niche,
    required this.art,
    required this.onTap,
  });

  final String niche;
  final Art art;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 100,
    child: Semantics(
      button: true,
      child: Pressable(
        onTap: onTap,
        color: Colors.transparent,
        radius: 18,
        child: Column(
          children: [
            Container(
              height: 84,
              padding: const EdgeInsets.all(6),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: context.colors.stage,
                borderRadius: BorderRadius.circular(18),
              ),
              child: ArtImage(art),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 8, 2, 6),
              child: Text(
                niche,
                textAlign: TextAlign.center,
                style: context.text.labelMedium,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
